import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/super_admin_models.dart';
import 'super_admin_controller.dart';

class SuperAdminDashboardScreen extends ConsumerStatefulWidget {
  const SuperAdminDashboardScreen({super.key});

  @override
  ConsumerState<SuperAdminDashboardScreen> createState() =>
      _SuperAdminDashboardScreenState();
}

class _SuperAdminDashboardScreenState
    extends ConsumerState<SuperAdminDashboardScreen> {
  void _refreshAll() {
    ref.invalidate(platformAnalyticsProvider);
    ref.invalidate(platformMetricsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final analyticsAsync = ref.watch(platformAnalyticsProvider);
    final boot = ref.watch(bootControllerProvider).value;

    return RefreshIndicator(
      onRefresh: () async => _refreshAll(),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (boot?.globalMaintenance == true) ...[
            CleanCard(
              padding: const EdgeInsets.all(14),
              accentBorderColor: c.warningBorder,
              child: Row(
                children: [
                  Icon(LucideIcons.triangleAlert, size: 16, color: c.warning),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Global maintenance mode is active. Non-super-admin users are currently blocked.',
                      style: TextStyle(fontSize: 13.5),
                    ),
                  ),
                  CleanButton(
                    label: 'Manage',
                    variant: CleanButtonVariant.outline,
                    size: CleanButtonSize.compact,
                    onPressed: () => context.go('/super-admin/maintenance'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          analyticsAsync.when(
            loading: () => const _DashboardSkeleton(),
            error: (e, _) => CatalystErrorState(
              message: e.toString(),
              onRetry: _refreshAll,
            ),
            data: (a) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildKpiRow(context, a),
                const SizedBox(height: 16),
                _buildTenantsDirectoryCard(context, a),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiRow(BuildContext context, PlatformAnalytics a) {
    final m = a.metrics;
    final engagementPct = m.totalUsers > 0
        ? ((a.activeUsers7d / m.totalUsers) * 100).round()
        : 0;
    final alertCount = a.outboxFailed + m.suspendedOrExpiredColleges;

    return LayoutBuilder(
      builder: (ctx, constraints) {
        final cols = constraints.maxWidth >= 900
            ? 4
            : (constraints.maxWidth >= 520 ? 2 : 1);
        final cardWidth = (constraints.maxWidth - 16 * (cols - 1)) / cols;

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(
              width: cardWidth,
              child: KpiMetricCard(
                icon: LucideIcons.building2,
                value: '${m.totalColleges}',
                label: 'Total Colleges',
                trendText: '${m.activeColleges} active',
                trendPositive: true,
                comparisonText: '${a.trialColleges} trial',
                onTap: () => context.go('/super-admin/colleges'),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: KpiMetricCard(
                icon: LucideIcons.users,
                value: '${m.totalUsers}',
                label: 'Platform Users',
                trendText: '+${a.newUsers7d}',
                trendPositive: a.newUsers7d >= a.newUsersPrev7d,
                comparisonText: 'vs last 7 days',
                onTap: () => context.go('/super-admin/users'),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: KpiMetricCard(
                icon: LucideIcons.activity,
                value: '${a.activeUsers7d}',
                label: 'Active Users (7d)',
                trendText: '$engagementPct%',
                trendPositive: engagementPct >= 30 || a.activeUsers7d > 0,
                comparisonText: '${a.activeUsers24h} active today',
                onTap: () => context.go('/super-admin/users'),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: KpiMetricCard(
                icon: LucideIcons.shieldAlert,
                value: '$alertCount',
                label: 'Tenant & Queue Alerts',
                trendText: alertCount == 0 ? '0 issues' : '$alertCount alerts',
                trendPositive: alertCount == 0,
                comparisonText: '${a.outboxPending} pending jobs',
                onTap: () => context.go('/super-admin/maintenance'),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTenantsDirectoryCard(
    BuildContext context,
    PlatformAnalytics a,
  ) {
    final c = context.clean;

    return CleanCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      title: 'Tenant Colleges Overview',
      subtitle: 'Latest onboarded campuses and active seat utilization',
      trailing: CleanButton(
        label: 'View All',
        variant: CleanButtonVariant.outline,
        size: CleanButtonSize.compact,
        onPressed: () => context.go('/super-admin/colleges'),
      ),
      child: CatalystDataTable<TenantUsageSummary>(
        items: a.tenants,
        pageSize: 6,
        embedded: true,
        emptyTitle: 'No colleges provisioned yet',
        emptyMessage:
            'Create your first institution under Platform -> Colleges to begin onboarding.',
        columns: [
          CatalystColumn(
            label: 'College',
            sortValue: (t) => t.college.name,
            cellBuilder: (_, t) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  t.college.name,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  t.college.code.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    color: c.textMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          CatalystColumn(
            label: 'Plan',
            sortValue: (t) => t.plan,
            cellBuilder: (_, t) => Text(
              _capitalize(t.plan),
              style: TextStyle(
                fontSize: 12.5,
                color: c.textSecondary,
              ),
            ),
          ),
          CatalystColumn(
            label: 'Students',
            sortValue: (t) => t.studentCount,
            cellBuilder: (_, t) => Text(
              '${t.studentCount} / ${t.maxStudents}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          CatalystColumn(
            label: 'Faculty',
            sortValue: (t) => t.facultyCount,
            cellBuilder: (_, t) => Text(
              '${t.facultyCount} / ${t.maxFaculty}',
              style: TextStyle(
                fontSize: 12.5,
                color: c.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          CatalystColumn(
            label: 'Status',
            sortValue: (t) => t.status,
            cellBuilder: (_, t) => CleanStatusBadge(
              label: _capitalize(t.status),
              tone: _statusTone(t.status),
            ),
          ),
          CatalystColumn(
            label: 'Created',
            numeric: true,
            sortValue: (t) => t.college.createdAt ?? DateTime(2000),
            cellBuilder: (_, t) => Text(
              t.college.createdAt != null
                  ? t.college.createdAt!.toLocal().toString().substring(0, 10)
                  : '-',
              style: TextStyle(
                fontSize: 12.5,
                color: c.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
        mobileCardBuilder: (_, t) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${t.college.name} (${t.college.code.toUpperCase()})',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                CleanStatusBadge(
                  label: _capitalize(t.status),
                  tone: _statusTone(t.status),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${_capitalize(t.plan)} • Students: ${t.studentCount}/${t.maxStudents} • Faculty: ${t.facultyCount}/${t.maxFaculty}',
              style: TextStyle(
                fontSize: 12.5,
                color: c.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  CleanStatusTone _statusTone(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return CleanStatusTone.success;
      case 'trial':
      case 'pending':
        return CleanStatusTone.warning;
      default:
        return CleanStatusTone.danger;
    }
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 900
            ? 4
            : (constraints.maxWidth >= 520 ? 2 : 1);
        final cardWidth = (constraints.maxWidth - 14 * (cols - 1)) / cols;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (var i = 0; i < 4; i++)
                  SizedBox(
                    width: cardWidth,
                    child: const ShadSkeleton(height: 112),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            const ShadSkeleton(height: 280),
          ],
        );
      },
    );
  }
}
