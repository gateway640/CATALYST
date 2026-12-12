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
  RealtimeChannel? _platformChannel;
  RealtimeChannel? _collegeChannel;
  StreamSubscription<AuthState>? _authSub;
  String? _subscribedCollegeId;

  @override
  Future<BootStatus> build() async {
    final client = ref.watch(supabaseClientProvider);
    _authSub?.cancel();
    _authSub = client.auth.onAuthStateChange.listen((_) {
      refresh();
    });

    _subscribePlatformRealtime(client);

    ref.onDispose(() {
      _authSub?.cancel();
      _platformChannel?.unsubscribe();
      _collegeChannel?.unsubscribe();
    });

    return _loadBootStatus();
  }

  Future<BootStatus> _loadBootStatus() async {
    final repo = ref.read(authRepositoryProvider);
    final status = await repo.fetchBootStatus();
    _syncCollegeRealtime(status.collegeId);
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

  void _subscribePlatformRealtime(SupabaseClient client) {
    _platformChannel?.unsubscribe();
    _platformChannel = client
        .channel('public:platform_settings')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'platform_settings',
          callback: (_) => refresh(),
        )
        .subscribe();
  }

  void _syncCollegeRealtime(String? collegeId) {
    if (collegeId == _subscribedCollegeId) return;
    _collegeChannel?.unsubscribe();
    _collegeChannel = null;
    _subscribedCollegeId = collegeId;

    if (collegeId == null || collegeId.isEmpty) return;
    final client = ref.read(supabaseClientProvider);
    _collegeChannel = client
        .channel('public:college_settings:$collegeId')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'college_settings',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'college_id',
            value: collegeId,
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
    required String collegeCode,
    required String pin,
    required String password,
  }) async {
    await ref.read(authRepositoryProvider).signInStudentPin(
          collegeCode: collegeCode,
          pin: pin,
          password: password,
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
    _syncCollegeRealtime(null);
    await refresh();
  }
}

final bootControllerProvider = AsyncNotifierProvider<BootController, BootStatus>(
  BootController.new,
);

/// Bridges Riverpod boot/version state into GoRouter's refreshListenable.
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
