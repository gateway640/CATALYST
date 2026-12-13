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
  bool _showPlansInPie = false;

  void _refreshAll() {
    ref.invalidate(platformAnalyticsProvider);
    ref.invalidate(platformMetricsProvider);
  }

  Future<void> _runOutboxWorker() async {
    try {
      final result =
          await ref.read(superAdminRepositoryProvider).runOutboxWorkerNow();
      _refreshAll();
      if (mounted) {
        final processed = result['processed'] ?? 0;
        CatalystToast.show(
          context,
          'Outbox worker completed ($processed events processed).',
          tone: CatalystToastTone.success,
        );
      }
    } catch (e) {
      if (mounted) {
        CatalystToast.show(
          context,
          e.toString(),
          tone: CatalystToastTone.danger,
        );
      }
    }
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
                _SectionHeader(
                  title: 'Quick Stats',
                  trailing: _MoreActionMenu(
                    items: [
                      _MenuAction(
                        label: 'Refresh metrics',
                        icon: LucideIcons.refreshCw,
                        onTap: _refreshAll,
                      ),
                      _MenuAction(
                        label: 'Manage colleges',
                        icon: LucideIcons.building2,
                        onTap: () => context.go('/super-admin/colleges'),
                      ),
                      _MenuAction(
                        label: 'Run outbox worker',
                        icon: LucideIcons.zap,
                        onTap: _runOutboxWorker,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                _buildQuickStatsStrip(context, a),
                const SizedBox(height: 22),
                _SectionHeader(
                  title: 'Platform Overview Analytics',
                  trailing: _MoreActionMenu(
                    items: [
                      _MenuAction(
                        label: _showPlansInPie
                            ? 'Show module adoption'
                            : 'Show subscription plans',
                        icon: LucideIcons.pieChart,
                        onTap: () => setState(
                            () => _showPlansInPie = !_showPlansInPie),
                      ),
                      _MenuAction(
                        label: 'View platform users',
                        icon: LucideIcons.users,
                        onTap: () => context.go('/super-admin/users'),
                      ),
                      _MenuAction(
                        label: 'View audit logs',
                        icon: LucideIcons.fileClock,
                        onTap: () => context.go('/super-admin/audit'),
                      ),
                      _MenuAction(
                        label: 'Open maintenance',
                        icon: LucideIcons.shieldAlert,
                        onTap: () => context.go('/super-admin/maintenance'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                _buildAnalyticsGrid(context, a),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatsStrip(BuildContext context, PlatformAnalytics a) {
    final m = a.metrics;
    final alertCount = a.outboxFailed + m.suspendedOrExpiredColleges;

    final tiles = [
      _QuickStatItem(
        label: 'Total Users',
        value: '${m.totalUsers}',
        subtitle: '+${a.newUsers7d} in 7d',
        positive: true,
        icon: LucideIcons.users,
        iconTint: const Color(0xFF7C3AED),
        iconBg: const Color(0xFFF3E8FF),
        onTap: () => context.go('/super-admin/users'),
      ),
      _QuickStatItem(
        label: 'Active Campuses',
        value: '${m.activeColleges}',
        subtitle: '${m.totalColleges} total',
        positive: m.activeColleges > 0,
        icon: LucideIcons.building2,
        iconTint: const Color(0xFF059669),
        iconBg: const Color(0xFFDCFCE7),
        onTap: () => context.go('/super-admin/colleges'),
      ),
      _QuickStatItem(
        label: 'New Signups (7d)',
        value: '${a.newUsers7d}',
        subtitle: 'vs ${a.newUsersPrev7d} prev 7d',
        positive: a.newUsers7d >= a.newUsersPrev7d,
        icon: LucideIcons.userPlus,
        iconTint: const Color(0xFF2563EB),
        iconBg: const Color(0xFFDBEAFE),
        onTap: () => context.go('/super-admin/users'),
      ),
      _QuickStatItem(
        label: 'Active Today',
        value: '${a.activeUsers24h}',
        subtitle: '${a.activeUsers7d} in 7 days',
        positive: a.activeUsers24h > 0,
        icon: LucideIcons.activity,
        iconTint: const Color(0xFF6366F1),
        iconBg: const Color(0xFFEEF2FF),
        onTap: () => context.go('/super-admin/audit'),
      ),
      _QuickStatItem(
        label: 'Pending Setup',
        value: '${a.invitedProfiles}',
        subtitle: 'awaiting first login',
        positive: a.invitedProfiles == 0,
        icon: LucideIcons.shieldCheck,
        iconTint: const Color(0xFFD97706),
        iconBg: const Color(0xFFFEF3C7),
        onTap: () => context.go('/super-admin/users'),
      ),
      _QuickStatItem(
        label: 'Active Warnings',
        value: '$alertCount',
        subtitle: '${a.outboxPending} queued jobs',
        positive: alertCount == 0,
        icon: LucideIcons.triangleAlert,
        iconTint: const Color(0xFFDC2626),
        iconBg: const Color(0xFFFEE2E2),
        onTap: () => context.go('/super-admin/maintenance'),
      ),
    ];

    return LayoutBuilder(
      builder: (_, constraints) {
        final w = constraints.maxWidth;
        final cols = w >= 1120 ? 6 : (w >= 640 ? 3 : 2);
        const gap = 12.0;
        final itemWidth = (w - gap * (cols - 1)) / cols;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final item in tiles)
              SizedBox(
                width: itemWidth,
                child: _QuickStatTile(item: item),
              ),
          ],
        );
      },
    );
  }

  Widget _buildAnalyticsGrid(BuildContext context, PlatformAnalytics a) {
    final m = a.metrics;
    final totalAuditsWindow =
        a.dailyActivity.fold<int>(0, (sum, d) => sum + d.auditActions);
    final totalOutbox = a.outboxProcessed + a.outboxFailed;
    final outboxRatio =
        totalOutbox > 0 ? a.outboxProcessed / totalOutbox : 1.0;

    final sortedTenants = [...a.tenants]
      ..sort((x, y) => y.totalUsers.compareTo(x.totalUsers));
    const barPalette = [
      Color(0xFF8B5CF6),
      Color(0xFF6366F1),
      Color(0xFF3B82F6),
      Color(0xFF10B981),
      Color(0xFFF59E0B),
    ];
    final campusBars = [
      for (var i = 0; i < sortedTenants.length && i < 5; i++)
        CleanChartSlice(
          label: sortedTenants[i].college.code.toUpperCase(),
          value: sortedTenants[i].totalUsers.toDouble(),
          color: barPalette[i % barPalette.length],
        ),
    ];

    final pieSlices = _showPlansInPie
        ? [
            CleanChartSlice(
              label: 'Trial',
              value: a.trialColleges.toDouble(),
              color: const Color(0xFFF472B6),
            ),
            CleanChartSlice(
              label: 'Starter',
              value: a.starterColleges.toDouble(),
              color: const Color(0xFFF59E0B),
            ),
            CleanChartSlice(
              label: 'Growth',
              value: a.growthColleges.toDouble(),
              color: const Color(0xFF10B981),
            ),
            CleanChartSlice(
              label: 'Enterprise',
              value: a.enterpriseColleges.toDouble(),
              color: const Color(0xFF6366F1),
            ),
          ]
        : [
            CleanChartSlice(
              label: 'Quizzes',
              value: a.quizzesEnabledColleges.toDouble(),
              color: const Color(0xFFF472B6),
            ),
            CleanChartSlice(
              label: 'Fees',
              value: a.feesEnabledColleges.toDouble(),
              color: const Color(0xFFF59E0B),
            ),
            CleanChartSlice(
              label: 'Certs',
              value: a.certificatesEnabledColleges.toDouble(),
              color: const Color(0xFF10B981),
            ),
            CleanChartSlice(
              label: 'OMR',
              value: a.omrEnabledColleges.toDouble(),
              color: const Color(0xFF6366F1),
            ),
            CleanChartSlice(
              label: 'AI',
              value: a.aiEnabledColleges.toDouble(),
              color: const Color(0xFF8B5CF6),
            ),
          ];

    return LayoutBuilder(
      builder: (_, constraints) {
        final w = constraints.maxWidth;
        final cols = w >= 1120 ? 4 : (w >= 640 ? 2 : 1);
        const gap = 14.0;
        final cardWidth = (w - gap * (cols - 1)) / cols;
        final double? topRowHeight = cols > 1 ? 286 : null;
        final double? bottomRowHeight = cols > 1 ? 236 : null;

        final topCards = [
          _AnalyticsPanelCard(
            width: cardWidth,
            height: topRowHeight,
            title: 'User Roles',
            subtitle: 'Distribution of user roles',
            onMenuTap: () => context.go('/super-admin/users'),
            child: CleanDonutChart(
              centerValue: '${m.totalUsers}',
              centerLabel: 'Users',
              slices: [
                CleanChartSlice(
                  label: 'Students',
                  value: m.studentCount.toDouble(),
                  color: const Color(0xFF6366F1),
                ),
                CleanChartSlice(
                  label: 'Faculty',
                  value: m.facultyCount.toDouble(),
                  color: const Color(0xFFA855F7),
                ),
                CleanChartSlice(
                  label: 'Admins',
                  value: (m.collegeAdmins + m.superAdmins).toDouble(),
                  color: const Color(0xFFEC4899),
                ),
              ],
            ),
          ),
          _AnalyticsPanelCard(
            width: cardWidth,
            height: topRowHeight,
            title: 'Onboardings',
            subtitle: 'User activation & password status',
            onMenuTap: () => context.go('/super-admin/users'),
            child: CleanStepBarChart(
              height: 174,
              slices: [
                CleanChartSlice(
                  label: 'Invited',
                  value: a.invitedProfiles.toDouble(),
                  color: const Color(0xFFA855F7),
                ),
                CleanChartSlice(
                  label: 'Inactive',
                  value: a.inactiveProfiles.toDouble(),
                  color: const Color(0xFFEC4899),
                ),
                CleanChartSlice(
                  label: 'Activated',
                  value: a.activatedProfiles.toDouble(),
                  color: const Color(0xFF10B981),
                ),
              ],
            ),
          ),
          _AnalyticsPanelCard(
            width: cardWidth,
            height: topRowHeight,
            title: 'Account Status',
            subtitle: 'Status of user accounts',
            onMenuTap: () => context.go('/super-admin/users'),
            child: CleanSemiGaugeChart(
              primaryLabel: 'Active',
              primaryCount: a.activeProfiles,
              secondaryLabel: 'Suspended / Deleted',
              secondaryCount: a.inactiveProfiles,
            ),
          ),
          _AnalyticsPanelCard(
            width: cardWidth,
            height: topRowHeight,
            title: _showPlansInPie ? 'College Plans' : 'Modules Enabled',
            subtitle: _showPlansInPie
                ? 'Tenants by subscription tier'
                : 'Active modules across campuses',
            onMenuTap: () => setState(() => _showPlansInPie = !_showPlansInPie),
            menuTooltip: 'Switch view',
            child: CleanPieChart(slices: pieSlices),
          ),
        ];

        final bottomCards = [
          _AnalyticsPanelCard(
            width: cardWidth,
            height: bottomRowHeight,
            title: 'Audit Activity',
            subtitle: 'Last 7 days breakdown',
            trailingMetricLabel: 'Total',
            trailingMetricValue: '$totalAuditsWindow',
            onMenuTap: () => context.go('/super-admin/audit'),
            child: CleanAreaTrendChart(
              height: 132,
              lineColor: const Color(0xFFF59E0B),
              values: [
                for (final d in a.dailyActivity) d.auditActions.toDouble(),
              ],
              labels: [for (final d in a.dailyActivity) d.label],
            ),
          ),
          _AnalyticsPanelCard(
            width: cardWidth,
            height: bottomRowHeight,
            title: 'Outbox Delivery',
            subtitle: 'Notification & webhook health',
            onMenuTap: _runOutboxWorker,
            menuTooltip: 'Run worker',
            child: CleanSegmentedRingChart(
              ratio: outboxRatio,
              statusLabel: a.outboxFailed == 0 ? 'Healthy' : 'Attention',
              activeColor: a.outboxFailed == 0
                  ? const Color(0xFFF59E0B)
                  : const Color(0xFFEF4444),
              caption:
                  '${a.outboxProcessed} processed • ${a.outboxPending} queued',
            ),
          ),
          _AnalyticsPanelCard(
            width: cardWidth,
            height: bottomRowHeight,
            title: 'Warnings & Locks',
            subtitle: 'Recent security & maintenance trend',
            onMenuTap: () => context.go('/super-admin/maintenance'),
            child: CleanAreaTrendChart(
              height: 132,
              lineColor: const Color(0xFFEF4444),
              values: [
                for (final d in a.dailyActivity) d.alertEvents.toDouble(),
              ],
              labels: [for (final d in a.dailyActivity) d.label],
            ),
          ),
          _AnalyticsPanelCard(
            width: cardWidth,
            height: bottomRowHeight,
            title: 'Campuses',
            subtitle: 'Top campuses by user accounts',
            onMenuTap: () => context.go('/super-admin/colleges'),
            child: CleanHorizontalRankBars(
              items: campusBars,
              emptyLabel: 'No campuses provisioned yet',
            ),
          ),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(spacing: gap, runSpacing: gap, children: topCards),
            const SizedBox(height: gap),
            Wrap(spacing: gap, runSpacing: gap, children: bottomCards),
          ],
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.trailing});

  final String title;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.2,
              color: c.textPrimary,
            ),
          ),
        ),
        trailing,
      ],
    );
  }
}

class _MenuAction {
  const _MenuAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

class _MoreActionMenu extends StatelessWidget {
  const _MoreActionMenu({required this.items});

  final List<_MenuAction> items;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return PopupMenuButton<int>(
      tooltip: 'More actions',
      color: c.surfaceWhite,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        side: BorderSide(color: c.borderLight),
      ),
      icon: Icon(LucideIcons.ellipsis, size: 16, color: c.textMuted),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
      onSelected: (idx) => items[idx].onTap(),
      itemBuilder: (_) => [
        for (var i = 0; i < items.length; i++)
          PopupMenuItem<int>(
            value: i,
            height: 36,
            child: Row(
              children: [
                Icon(items[i].icon, size: 14, color: c.textSecondary),
                const SizedBox(width: 8),
                Text(
                  items[i].label,
                  style: TextStyle(fontSize: 13, color: c.textPrimary),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _QuickStatItem {
  const _QuickStatItem({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.positive,
    required this.icon,
    required this.iconTint,
    required this.iconBg,
    required this.onTap,
  });

  final String label;
  final String value;
  final String subtitle;
  final bool positive;
  final IconData icon;
  final Color iconTint;
  final Color iconBg;
  final VoidCallback onTap;
}

class _QuickStatTile extends StatelessWidget {
  const _QuickStatTile({required this.item});

  final _QuickStatItem item;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Material(
      color: c.surfaceWhite,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: c.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: item.iconBg,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Icon(item.icon, size: 14.5, color: item.iconTint),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                item.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                  letterSpacing: -0.45,
                  color: c.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: item.positive ? c.successBg : c.destructiveBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      item.positive
                          ? LucideIcons.trendingUp
                          : LucideIcons.trendingDown,
                      size: 10,
                      color: item.positive ? c.success : c.destructive,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: c.textMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnalyticsPanelCard extends StatelessWidget {
  const _AnalyticsPanelCard({
    required this.width,
    required this.title,
    required this.subtitle,
    required this.child,
    this.height,
    this.trailingMetricLabel,
    this.trailingMetricValue,
    this.onMenuTap,
    this.menuTooltip = 'View section',
  });

  final double width;
  final double? height;
  final String title;
  final String subtitle;
  final Widget child;
  final String? trailingMetricLabel;
  final String? trailingMetricValue;
  final VoidCallback? onMenuTap;
  final String menuTooltip;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return SizedBox(
      width: width,
      height: height,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.surfaceWhite,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(color: c.borderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: height != null ? MainAxisSize.max : MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: c.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (trailingMetricValue != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (trailingMetricLabel != null)
                        Text(
                          trailingMetricLabel!,
                          style: TextStyle(fontSize: 10.5, color: c.textMuted),
                        ),
                      Text(
                        trailingMetricValue!,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: c.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  )
                else if (onMenuTap != null)
                  InkWell(
                    onTap: onMenuTap,
                    borderRadius: BorderRadius.circular(6),
                    child: Tooltip(
                      message: menuTooltip,
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Icon(
                          LucideIcons.ellipsisVertical,
                          size: 15,
                          color: c.textMuted,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (height != null)
              Expanded(child: Center(child: child))
            else
              Center(child: child),
          ],
        ),
      ),
    );
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) {
        final w = constraints.maxWidth;
        final statCols = w >= 1120 ? 6 : (w >= 640 ? 3 : 2);
        final chartCols = w >= 1120 ? 4 : (w >= 640 ? 2 : 1);
        final statW = (w - 12 * (statCols - 1)) / statCols;
        final chartW = (w - 14 * (chartCols - 1)) / chartCols;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (var i = 0; i < 6; i++)
                  SizedBox(width: statW, child: const ShadSkeleton(height: 114)),
              ],
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (var i = 0; i < 4; i++)
                  SizedBox(
                    width: chartW,
                    child: const ShadSkeleton(height: 280),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (var i = 0; i < 4; i++)
                  SizedBox(
                    width: chartW,
                    child: const ShadSkeleton(height: 230),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
