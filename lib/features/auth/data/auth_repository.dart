import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/app_failure.dart';
import '../domain/auth_models.dart';

class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  Future<BootStatus> fetchBootStatus() async {
    try {
      final res = await _client.functions.invoke('boot-status');
      if (res.status >= 400) {
        throw AppFailure('Boot check failed (${res.status})');
      }
      final data = Map<String, dynamic>.from(res.data as Map);
      var status = BootStatus.fromServerPayload(data);
      if (status.authenticated &&
          status.visibilityControls == null &&
          _client.auth.currentSession != null) {
        try {
          final visRow = await _client
              .from('institution_settings')
              .select('visibility_controls_json')
              .eq('id', 1)
              .maybeSingle();
          final visRaw = visRow?['visibility_controls_json'];
          if (visRaw is Map) {
            status = status.copyWith(
              visibilityControls: Map<String, dynamic>.from(visRaw),
            );
          }
        } catch (_) {
          // Keep boot status if settings fallback query fails transiently
        }
      }
      return status;
    } on FunctionException catch (e) {
      throw AppFailure(e.details?.toString() ?? 'Unable to reach server');
    } catch (e) {
      if (e is AppFailure) rethrow;
      throw AppFailure('Connection error: $e');
    }
  }

  Future<void> signInStaff({
    required String email,
    required String password,
  }) async {
    await _invokeAuthLogin({
      'login_type': 'email',
      'email': email.trim().toLowerCase(),
      'password': password,
    });
  }

  Future<void> signInStudentPin({
    required String pin,
    required String password,
  }) async {
    await _invokeAuthLogin({
      'login_type': 'pin',
      'pin': pin.trim().toUpperCase(),
      'password': password,
    });
  }

  Future<void> bootstrapSuperAdmin({
    required String institutionName,
    required String shortCode,
    required int pinLength,
    required String adminName,
    required String adminEmail,
    required String password,
    String? contactEmail,
  }) async {
    try {
      final res = await _client.functions.invoke(
        'bootstrap-super-admin',
        body: {
          'institution_name': institutionName.trim(),
          'short_code': shortCode.trim().toUpperCase(),
          'pin_length': pinLength,
          'full_name': adminName.trim(),
          'email': adminEmail.trim().toLowerCase(),
          'password': password,
          if (contactEmail != null && contactEmail.trim().isNotEmpty)
            'contact_email': contactEmail.trim().toLowerCase(),
        },
      );
      final data = res.data is Map
          ? Map<String, dynamic>.from(res.data as Map)
          : <String, dynamic>{};
      if (res.status >= 400 || data['error'] != null) {
        throw AppFailure(
          data['error']?.toString() ?? 'Bootstrap failed',
          code: data['code']?.toString(),
        );
      }
      await signInStaff(email: adminEmail, password: password);
    } on FunctionException catch (e) {
      final details = e.details;
      final msg = details is Map && details['error'] != null
          ? details['error'].toString()
          : 'Bootstrap failed';
      throw AppFailure(msg);
    }
  }

  Future<void> _invokeAuthLogin(Map<String, dynamic> payload) async {
    try {
      final res = await _client.functions.invoke('auth-login', body: payload);
      final data = res.data is Map
          ? Map<String, dynamic>.from(res.data as Map)
          : <String, dynamic>{};
      if (res.status >= 400 || data['error'] != null) {
        throw AppFailure(
          data['error']?.toString() ?? 'Sign in failed',
          code: data['code']?.toString(),
        );
      }
      final refreshToken = data['refresh_token']?.toString();
      if (refreshToken == null || refreshToken.isEmpty) {
        throw const AppFailure('Invalid session returned from server');
      }
      await _client.auth.setSession(refreshToken);
    } on FunctionException catch (e) {
      final details = e.details;
      final msg = details is Map && details['error'] != null
          ? details['error'].toString()
          : 'Invalid credentials';
      throw AppFailure(msg);
    }
  }

  Future<void> sendStaffPasswordReset(String email) async {
    await _client.auth.resetPasswordForEmail(email.trim().toLowerCase());
  }

  Future<void> completeForcedPasswordChange(String newPassword) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw const AppFailure('Not authenticated');
    await _client.auth.updateUser(UserAttributes(password: newPassword));
    await _client.rpc('complete_forced_password_change');
  }

  Future<void> updateOwnPassword(String newPassword) async {
    await _client.auth.updateUser(UserAttributes(password: newPassword));
  }

  Future<void> acceptConsent() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw const AppFailure('Not authenticated');
    await _client.rpc('accept_consent');
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}
