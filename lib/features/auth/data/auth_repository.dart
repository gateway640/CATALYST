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
      return BootStatus.fromJson(data);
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
      'mode': 'staff',
      'email': email.trim().toLowerCase(),
      'password': password,
    });
  }

  Future<void> signInStudentPin({
    required String collegeCode,
    required String pin,
    required String password,
  }) async {
    await _invokeAuthLogin({
      'mode': 'pin',
      'college_code': collegeCode.trim().toLowerCase(),
      'pin': pin.trim().toLowerCase(),
      'password': password,
    });
  }

  Future<void> _invokeAuthLogin(Map<String, dynamic> payload) async {
    try {
      final res = await _client.functions.invoke('auth-login', body: payload);
      final data = res.data is Map ? Map<String, dynamic>.from(res.data as Map) : <String, dynamic>{};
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
    await _client
        .from('profiles')
        .update({'must_change_password': false, 'status': 'active'})
        .eq('id', uid);
  }

  Future<void> acceptConsent() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw const AppFailure('Not authenticated');
    await _client
        .from('profiles')
        .update({'consent_accepted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', uid);
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}
