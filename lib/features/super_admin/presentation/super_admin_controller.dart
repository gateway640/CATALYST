import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/supabase_providers.dart';
import '../data/super_admin_repository.dart';
import '../domain/super_admin_models.dart';

final superAdminRepositoryProvider = Provider<SuperAdminRepository>(
  (ref) => SuperAdminRepository(ref.watch(supabaseClientProvider)),
);

final platformSettingsProvider = FutureProvider<PlatformSettingsModel>(
  (ref) => ref.watch(superAdminRepositoryProvider).fetchPlatformSettings(),
);

final platformMetricsProvider = FutureProvider<PlatformMetrics>(
  (ref) => ref.watch(superAdminRepositoryProvider).fetchMetrics(),
);

final platformAnalyticsProvider = FutureProvider<PlatformAnalytics>(
  (ref) => ref.watch(superAdminRepositoryProvider).fetchPlatformAnalytics(),
);

final collegesListProvider =
    FutureProvider.family<List<CollegeModel>, bool>((ref, includeDeleted) {
  return ref
      .watch(superAdminRepositoryProvider)
      .fetchColleges(includeDeleted: includeDeleted);
});

class ImpersonationNotifier extends Notifier<ImpersonationState?> {
  @override
  ImpersonationState? build() => null;

  Future<void> start(String collegeId, {String reason = 'Support review'}) async {
    final result = await ref
        .read(superAdminRepositoryProvider)
        .startImpersonation(collegeId: collegeId, reason: reason);
    state = result;
  }

  Future<void> stop() async {
    final current = state;
    if (current != null) {
      await ref
          .read(superAdminRepositoryProvider)
          .stopImpersonation(current.collegeId);
    }
    state = null;
  }
}

final impersonationProvider =
    NotifierProvider<ImpersonationNotifier, ImpersonationState?>(
  ImpersonationNotifier.new,
);
