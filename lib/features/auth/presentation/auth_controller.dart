import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/supabase_providers.dart';
import '../data/auth_repository.dart';
import '../domain/auth_models.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(supabaseClientProvider)),
);

final appVersionProvider = FutureProvider<String>((ref) async {
  try {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  } catch (_) {
    return '1.0.0';
  }
});

class BootController extends AsyncNotifier<BootStatus> {
  RealtimeChannel? _institutionChannel;
  RealtimeChannel? _schoolChannel;
  StreamSubscription<AuthState>? _authSub;
  String? _subscribedSchoolId;

  @override
  Future<BootStatus> build() async {
    final client = ref.watch(supabaseClientProvider);
    _authSub?.cancel();
    _authSub = client.auth.onAuthStateChange.listen((_) {
      refresh();
    });

    _subscribeInstitutionRealtime(client);

    ref.onDispose(() {
      _authSub?.cancel();
      _institutionChannel?.unsubscribe();
      _schoolChannel?.unsubscribe();
    });

    return _loadBootStatus();
  }

  Future<BootStatus> _loadBootStatus() async {
    final repo = ref.read(authRepositoryProvider);
    final status = await repo.fetchBootStatus();
    _syncSchoolRealtime(status.schoolId);
    return status;
  }

  Future<void> refresh() async {
    try {
      final status = await _loadBootStatus();
      state = AsyncData(status);
    } catch (e, st) {
      if (!state.hasValue) {
        state = AsyncError(e, st);
      }
    }
  }

  void _subscribeInstitutionRealtime(SupabaseClient client) {
    _institutionChannel?.unsubscribe();
    _institutionChannel = client
        .channel('public:institution_settings')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'institution_settings',
          callback: (_) => refresh(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'institution',
          callback: (_) => refresh(),
        )
        .subscribe();
  }

  void _syncSchoolRealtime(String? schoolId) {
    if (schoolId == _subscribedSchoolId) return;
    _schoolChannel?.unsubscribe();
    _schoolChannel = null;
    _subscribedSchoolId = schoolId;

    if (schoolId == null || schoolId.isEmpty) return;
    final client = ref.read(supabaseClientProvider);
    _schoolChannel = client
        .channel('public:schools:$schoolId')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'schools',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'id',
            value: schoolId,
          ),
          callback: (_) => refresh(),
        )
        .subscribe();
  }

  Future<void> signInStaff({
    required String email,
    required String password,
  }) async {
    await ref.read(authRepositoryProvider).signInStaff(
          email: email,
          password: password,
        );
    await refresh();
  }

  Future<void> signInStudentPin({
    required String pin,
    required String password,
  }) async {
    await ref.read(authRepositoryProvider).signInStudentPin(
          pin: pin,
          password: password,
        );
    await refresh();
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
    await ref.read(authRepositoryProvider).bootstrapSuperAdmin(
          institutionName: institutionName,
          shortCode: shortCode,
          pinLength: pinLength,
          adminName: adminName,
          adminEmail: adminEmail,
          password: password,
          contactEmail: contactEmail,
        );
    await refresh();
  }

  Future<void> completeForcedPasswordChange(String newPassword) async {
    await ref
        .read(authRepositoryProvider)
        .completeForcedPasswordChange(newPassword);
    await refresh();
  }

  Future<void> acceptConsent() async {
    await ref.read(authRepositoryProvider).acceptConsent();
    await refresh();
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    _syncSchoolRealtime(null);
    await refresh();
  }
}

final bootControllerProvider = AsyncNotifierProvider<BootController, BootStatus>(
  BootController.new,
);

class RouterRefreshNotifier extends ChangeNotifier {
  RouterRefreshNotifier(Ref ref) {
    ref.listen<AsyncValue<BootStatus>>(
      bootControllerProvider,
      (_, _) => notifyListeners(),
    );
    ref.listen<AsyncValue<String>>(
      appVersionProvider,
      (_, _) => notifyListeners(),
    );
  }
}

final routerRefreshProvider = Provider<RouterRefreshNotifier>(
  (ref) => RouterRefreshNotifier(ref),
);
