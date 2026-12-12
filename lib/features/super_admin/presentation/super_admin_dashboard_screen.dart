import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/super_admin_models.dart';
import 'super_admin_controller.dart';

class SuperAdminDashboardScreen extends ConsumerWidget {
  const SuperAdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(platformMetricsProvider);
    final auditAsync = ref.watch(
      _recentAuditsProvider,
    );
    final boot = ref.watch(bootControllerProvider).value;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(platformMetricsProvider);
        ref.invalidate(_recentAuditsProvider);
      },
      child: ListView(
        padding: const EdgeInsets.all(CatalystSpacing.s24),
        children: [
          if (boot?.globalMaintenance == true) ...[
            CatalystCard(
              padding: const EdgeInsets.all(CatalystSpacing.s16),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.triangleAlert,
                    size: 18,
                    color: context.colors.warning,
                  ),
                  const SizedBox(width: CatalystSpacing.s12),
                  const Expanded(
                    child: Text(
                      'Global maintenance mode is active. Non-super-admin users are blocked.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: CatalystSpacing.s20),
          ],
          metricsAsync.when(
            loading: () => const _MetricsSkeleton(),
            error: (e, _) => CatalystErrorState(
              message: e.toString(),
              onRetry: () => ref.invalidate(platformMetricsProvider),
            ),
            data: (m) => LayoutBuilder(
              builder: (ctx, constraints) {
                final cols = constraints.maxWidth >= 1000
                    ? 4
                    : (constraints.maxWidth >= 600 ? 2 : 1);
                final cardWidth = (constraints.maxWidth -
                        CatalystSpacing.s16 * (cols - 1)) /
                    cols;
                return Wrap(
                  spacing: CatalystSpacing.s16,
                  runSpacing: CatalystSpacing.s16,
                  children: [
                    SizedBox(
                      width: cardWidth,
                      child: CatalystStatMetric(
                        label: 'Total colleges',
                        value: '${m.totalColleges}',
                        comparison: '${m.activeColleges} active tenants',
                        comparisonColor: context.colors.success,
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: CatalystStatMetric(
                        label: 'Suspended / expired',
                        value: '${m.suspendedOrExpiredColleges}',
                        comparison: 'Tenant access restricted',
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: CatalystStatMetric(
                        label: 'Total users',
                        value: '${m.totalUsers}',
                        comparison:
                            '${m.collegeAdmins} admins • ${m.facultyCount} faculty',
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: CatalystStatMetric(
                        label: 'Enrolled students',
                        value: '${m.studentCount}',
                        comparison: 'Across all active colleges',
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: CatalystSpacing.s32),
          Text(
            'Recent platform audit events',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: CatalystSpacing.s12),
          auditAsync.when(
            loading: () => const CatalystSkeletonLoader(height: 180),
            error: (e, _) => CatalystErrorState(
              message: e.toString(),
              onRetry: () => ref.invalidate(_recentAuditsProvider),
            ),
            data: (logs) => CatalystDataTable<AuditLogModel>(
              items: logs,
              pageSize: 8,
              emptyTitle: 'No audit events yet',
              emptyMessage: 'Sensitive actions will appear here automatically.',
              columns: [
                CatalystColumn(
                  label: 'Action',
                  sortValue: (a) => a.action,
                  cellBuilder: (_, a) => CatalystBadge(label: a.action),
                ),
                CatalystColumn(
                  label: 'Entity',
                  sortValue: (a) => a.entity,
                  cellBuilder: (_, a) => Text(a.entity),
                ),
                CatalystColumn(
                  label: 'Actor role',
                  sortValue: (a) => a.actorRole ?? '',
                  cellBuilder: (_, a) => Text(a.actorRole ?? 'system'),
                ),
                CatalystColumn(
                  label: 'Timestamp',
                  sortValue: (a) => a.createdAt,
                  cellBuilder: (ctx, a) => Text(
                    a.createdAt.toLocal().toString().substring(0, 19),
                    style: catalystMonoStyle(ctx, fontSize: 12),
                  ),
                ),
              ],
              mobileCardBuilder: (ctx, a) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CatalystBadge(label: a.action),
                      Text(
                        a.createdAt.toLocal().toString().substring(0, 16),
                        style: catalystMonoStyle(ctx, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: CatalystSpacing.s8),
                  Text('${a.entity} • ${a.actorRole ?? 'system'}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final _recentAuditsProvider = FutureProvider<List<AuditLogModel>>(
  (ref) => ref.watch(superAdminRepositoryProvider).fetchAuditLogs(limit: 20),
);

class _MetricsSkeleton extends StatelessWidget {
  const _MetricsSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: CatalystSkeletonLoader(height: 112)),
        SizedBox(width: CatalystSpacing.s16),
        Expanded(child: CatalystSkeletonLoader(height: 112)),
      ],
    );
  }
}
