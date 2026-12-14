import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/supabase_providers.dart';
import '../data/super_admin_repository.dart';
import '../domain/super_admin_models.dart';

final superAdminRepositoryProvider = Provider<SuperAdminRepository>(
  (ref) => SuperAdminRepository(ref.watch(supabaseClientProvider)),
);

final institutionProvider = FutureProvider<InstitutionModel>(
  (ref) => ref.watch(superAdminRepositoryProvider).fetchInstitution(),
);

final institutionSettingsProvider = FutureProvider<InstitutionSettingsModel>(
  (ref) => ref.watch(superAdminRepositoryProvider).fetchInstitutionSettings(),
);

final platformMetricsProvider = FutureProvider<PlatformMetrics>(
  (ref) => ref.watch(superAdminRepositoryProvider).fetchMetrics(),
);

final platformAnalyticsProvider = FutureProvider<PlatformAnalytics>(
  (ref) => ref.watch(superAdminRepositoryProvider).fetchPlatformAnalytics(),
);

final schoolsListProvider =
    FutureProvider.family<List<SchoolModel>, bool>((ref, includeDeleted) {
  return ref
      .watch(superAdminRepositoryProvider)
      .fetchSchools(includeDeleted: includeDeleted);
});

class ImpersonationNotifier extends Notifier<ImpersonationState?> {
  @override
  ImpersonationState? build() => null;

  Future<void> start(String schoolId, {String reason = 'Support review'}) async {
    final result = await ref
        .read(superAdminRepositoryProvider)
        .startImpersonation(schoolId: schoolId, reason: reason);
    state = result;
  }

  Future<void> stop() async {
    final current = state;
    if (current != null) {
      await ref
          .read(superAdminRepositoryProvider)
          .stopImpersonation(current.schoolId);
    }
    state = null;
  }
}

final impersonationProvider =
    NotifierProvider<ImpersonationNotifier, ImpersonationState?>(
  ImpersonationNotifier.new,
);

/// Holds the active school selected by Principal / Super Admin for direct
/// school-wise workspace operations across all modules.
class SelectedPrincipalSchoolNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void selectSchool(String? schoolId) {
    state = (schoolId == null || schoolId.trim().isEmpty) ? null : schoolId;
  }
}

final selectedPrincipalSchoolIdProvider =
    NotifierProvider<SelectedPrincipalSchoolNotifier, String?>(
  SelectedPrincipalSchoolNotifier.new,
);
