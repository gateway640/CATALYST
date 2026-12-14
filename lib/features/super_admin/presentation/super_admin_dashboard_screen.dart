import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/super_admin_models.dart';
import '../domain/visibility_catalog.dart';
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

  Future<void> _impersonateSchool(SchoolModel school) async {
    try {
      await ref
          .read(impersonationProvider.notifier)
          .start(school.id, reason: 'Chairperson overview inspection');
      if (mounted) {
        context.go('/school-admin');
      }
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, e.toString(), tone: CatalystToastTone.danger);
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
                      'Whole-college maintenance mode is active. School Admins, Faculty & Students are blocked.',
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
                _buildQuickStatsStrip(context, a),
                const SizedBox(height: 16),
                _buildGovernanceStrip(context, a),
                const SizedBox(height: 16),
                _buildAnalyticsGrid(context, a),
                const SizedBox(height: 16),
                _buildSchoolsComparisonCard(context, a),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatsStrip(BuildContext context, PlatformAnalytics a) {
    final m = a.metrics;
    final pendingApprovals = a.pendingCrossSchoolRequests + a.pendingExamApprovals;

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
        label: 'Active Schools',
        value: '${m.activeSchools}',
        subtitle: '${m.totalSchools} in college',
        positive: m.activeSchools > 0,
        icon: LucideIcons.building2,
        iconTint: const Color(0xFF059669),
        iconBg: const Color(0xFFDCFCE7),
        onTap: () => context.go('/super-admin/schools'),
      ),
      _QuickStatItem(
        label: 'Pending Approvals',
        value: '$pendingApprovals',
        subtitle:
            '${a.pendingCrossSchoolRequests} cross-school • ${a.pendingExamApprovals} results',
        positive: pendingApprovals == 0,
        icon: LucideIcons.gitCompareArrows,
        iconTint: const Color(0xFF2563EB),
        iconBg: const Color(0xFFDBEAFE),
        onTap: () => context.go('/super-admin/approvals'),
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
    ];

    return LayoutBuilder(
      builder: (_, constraints) {
        final w = constraints.maxWidth;
        final cols = w >= 1000 ? 5 : (w >= 620 ? 3 : 2);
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

  Widget _buildGovernanceStrip(BuildContext context, PlatformAnalytics a) {
    final boot = ref.watch(bootControllerProvider).value;
    final visMods = boot?.visibilityControls?['modules'];
    var hiddenMods = 0;
    if (visMods is Map) {
      hiddenMods = visMods.values.where((v) => v == false).length;
    }
    final totalMods = catalystVisibilityModules.length;
    final visibleMods = (totalMods - hiddenMods).clamp(0, totalMods);

    return CleanCard(
      accentColor: const Color(0xFF2563EB),
      leadingIcon: LucideIcons.landmark,
      padding: const EdgeInsets.all(16),
      title: 'Principal Governance & Live Controls',
      subtitle:
          'Manage college-wide visibility, official broadcasts, academic calendar & school-level operations',
      trailing: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          CleanButton(
            label: 'Show / Hide ($visibleMods/$totalMods)',
            icon: LucideIcons.slidersHorizontal,
            variant: CleanButtonVariant.outline,
            size: CleanButtonSize.compact,
            onPressed: () => context.go('/super-admin/visibility'),
          ),
          CleanButton(
            label: 'Broadcasts & Calendar',
            icon: LucideIcons.landmark,
            size: CleanButtonSize.compact,
            onPressed: () => context.go('/super-admin/governance'),
          ),
        ],
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          _GovernancePillLink(
            icon: LucideIcons.building2,
            label: 'Departments',
            value: '${a.totalDepartments}',
            tone: CleanStatusTone.blue,
            onTap: () => context.go('/super-admin/schools'),
          ),
          _GovernancePillLink(
            icon: LucideIcons.fileCheck2,
            label: 'Exam Cycles',
            value: '${a.totalExams}',
            tone: CleanStatusTone.neutral,
            onTap: () => context.go('/super-admin/approvals'),
          ),
          _GovernancePillLink(
            icon: LucideIcons.megaphone,
            label: 'College Broadcasts',
            value: '${a.collegeBroadcasts}',
            tone: CleanStatusTone.success,
            onTap: () => context.go('/super-admin/governance'),
          ),
          _GovernancePillLink(
            icon: hiddenMods > 0 ? LucideIcons.eyeOff : LucideIcons.eye,
            label: 'Hidden Modules',
            value: '$hiddenMods',
            tone: hiddenMods > 0
                ? CleanStatusTone.warning
                : CleanStatusTone.success,
            onTap: () => context.go('/super-admin/visibility'),
          ),
          if (a.pendingExamApprovals + a.pendingCrossSchoolRequests > 0)
            _GovernancePillLink(
              icon: LucideIcons.gitPullRequest,
              label: 'Needs Sign-off',
              value: '${a.pendingExamApprovals + a.pendingCrossSchoolRequests}',
              tone: CleanStatusTone.warning,
              onTap: () => context.go('/super-admin/approvals'),
            ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsGrid(BuildContext context, PlatformAnalytics a) {
    final m = a.metrics;
    final totalAuditsWindow =
        a.dailyActivity.fold<int>(0, (sum, d) => sum + d.auditActions);
    final totalOutbox = a.outboxProcessed + a.outboxFailed;
    final outboxRatio = totalOutbox > 0 ? a.outboxProcessed / totalOutbox : 1.0;

    final sortedSchools = [...a.schools]
      ..sort((x, y) => y.totalUsers.compareTo(x.totalUsers));
    const barPalette = [
      Color(0xFF8B5CF6),
      Color(0xFF6366F1),
      Color(0xFF3B82F6),
      Color(0xFF10B981),
      Color(0xFFF59E0B),
    ];
    final schoolBars = [
      for (var i = 0; i < sortedSchools.length && i < 5; i++)
        CleanChartSlice(
          label: sortedSchools[i].school.code.toUpperCase(),
          value: sortedSchools[i].totalUsers.toDouble(),
          color: barPalette[i % barPalette.length],
        ),
    ];

    final modulePieSlices = [
      CleanChartSlice(
        label: 'Quizzes',
        value: a.quizzesEnabledSchools.toDouble(),
        color: const Color(0xFFF472B6),
      ),
      CleanChartSlice(
        label: 'Fees',
        value: a.feesEnabledSchools.toDouble(),
        color: const Color(0xFFF59E0B),
      ),
      CleanChartSlice(
        label: 'Certs',
        value: a.certificatesEnabledSchools.toDouble(),
        color: const Color(0xFF10B981),
      ),
      CleanChartSlice(
        label: 'OMR',
        value: a.omrEnabledSchools.toDouble(),
        color: const Color(0xFF6366F1),
      ),
      CleanChartSlice(
        label: 'AI',
        value: a.aiEnabledSchools.toDouble(),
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
            subtitle: 'College-wide role breakdown',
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
                  value: (m.schoolAdmins + m.superAdmins).toDouble(),
                  color: const Color(0xFFEC4899),
                ),
              ],
            ),
          ),
          _AnalyticsPanelCard(
            width: cardWidth,
            height: topRowHeight,
            title: 'Onboardings',
            subtitle: 'Activation & password status',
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
            subtitle: 'Active vs suspended accounts',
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
            title: 'Modules Enabled',
            subtitle: 'Active features across schools',
            onMenuTap: () => context.go('/super-admin/schools'),
            child: CleanPieChart(slices: modulePieSlices),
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
            subtitle: 'Notification & event queue health',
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
            title: 'Signup Growth',
            subtitle: 'Last 7 days new onboarding accounts',
            onMenuTap: () => context.go('/super-admin/users'),
            child: CleanAreaTrendChart(
              height: 132,
              lineColor: const Color(0xFF10B981),
              values: [
                for (final d in a.dailyActivity) d.newUsers.toDouble(),
              ],
              labels: [for (final d in a.dailyActivity) d.label],
            ),
          ),
          _AnalyticsPanelCard(
            width: cardWidth,
            height: bottomRowHeight,
            title: 'Schools Headcount',
            subtitle: 'Users per school inside college',
            onMenuTap: () => context.go('/super-admin/schools'),
            child: CleanHorizontalRankBars(
              items: schoolBars,
              emptyLabel: 'No schools created yet',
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

  Widget _buildSchoolsComparisonCard(
    BuildContext context,
    PlatformAnalytics a,
  ) {
    final c = context.clean;
    return CleanCard(
      accentColor: const Color(0xFF4F46E5),
      leadingIcon: LucideIcons.building2,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      title: 'All Schools Side-by-Side Comparison',
      subtitle:
          'Compare enrollments, faculty coverage, average attendance, exams, and pending leave workload',
      trailing: CleanButton(
        label: 'Manage Schools',
        icon: LucideIcons.arrowRight,
        variant: CleanButtonVariant.outline,
        size: CleanButtonSize.compact,
        onPressed: () => context.go('/super-admin/schools'),
      ),
      child: CatalystDataTable<SchoolUsageSummary>(
        items: a.schools,
        embedded: true,
        pageSize: 8,
        emptyTitle: 'No schools created yet',
        emptyMessage:
            'Create your first school under Schools to begin organizing departments and programs.',
        columns: [
          CatalystColumn(
            label: 'School',
            sortValue: (s) => s.school.name.toLowerCase(),
            cellBuilder: (_, s) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    s.school.name,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: c.surfaceMuted,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    s.school.code.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: c.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          CatalystColumn(
            label: 'Status',
            sortValue: (s) => s.status,
            cellBuilder: (_, s) => CleanStatusBadge(
              label: s.school.maintenanceEnabled
                  ? 'Maintenance'
                  : (s.status == 'active' ? 'Active' : 'Suspended'),
              tone: s.school.maintenanceEnabled
                  ? CleanStatusTone.warning
                  : (s.status == 'active'
                      ? CleanStatusTone.success
                      : CleanStatusTone.danger),
            ),
          ),
          CatalystColumn(
            label: 'Students',
            numeric: true,
            sortValue: (s) => s.studentCount,
            cellBuilder: (_, s) => Text(
              s.school.maxStudents != null
                  ? '${s.studentCount} / ${s.school.maxStudents}'
                  : '${s.studentCount}',
              style: TextStyle(
                fontSize: 13,
                color: c.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          CatalystColumn(
            label: 'Faculty',
            numeric: true,
            sortValue: (s) => s.facultyCount,
            cellBuilder: (_, s) => Text(
              s.school.maxFaculty != null
                  ? '${s.facultyCount} / ${s.school.maxFaculty}'
                  : '${s.facultyCount}',
              style: TextStyle(
                fontSize: 13,
                color: c.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          CatalystColumn(
            label: 'Depts',
            numeric: true,
            sortValue: (s) => s.departmentCount,
            cellBuilder: (_, s) => Text(
              '${s.departmentCount}',
              style: TextStyle(
                fontSize: 13,
                color: c.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          CatalystColumn(
            label: 'Avg Attendance',
            numeric: true,
            sortValue: (s) => s.avgAttendancePct,
            cellBuilder: (_, s) => CleanStatusBadge(
              label: '${s.avgAttendancePct.toStringAsFixed(1)}%',
              tone: s.avgAttendancePct >= s.school.attendanceThresholdPct
                  ? CleanStatusTone.success
                  : CleanStatusTone.warning,
            ),
          ),
          CatalystColumn(
            label: 'Exams / Leaves',
            numeric: true,
            sortValue: (s) => s.publishedExams,
            cellBuilder: (_, s) => Text(
              '${s.publishedExams} pub • ${s.pendingLeaves} req',
              style: TextStyle(
                fontSize: 12.5,
                color: c.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          CatalystColumn(
            label: 'Workspace & View',
            numeric: true,
            cellBuilder: (_, s) => Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                CleanButton(
                  label: 'Open',
                  variant: CleanButtonVariant.secondary,
                  size: CleanButtonSize.compact,
                  icon: LucideIcons.layoutDashboard,
                  onPressed: () {
                    ref
                        .read(selectedPrincipalSchoolIdProvider.notifier)
                        .selectSchool(s.school.id);
                    context.go('/super-admin/school/overview');
                  },
                ),
                CleanButton(
                  label: 'View as Dean',
                  variant: CleanButtonVariant.outline,
                  size: CleanButtonSize.compact,
                  icon: LucideIcons.eye,
                  onPressed: () => _impersonateSchool(s.school),
                ),
              ],
            ),
          ),
        ],
        mobileCardBuilder: (_, s) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${s.school.name} (${s.school.code.toUpperCase()})',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                CleanStatusBadge(
                  label: '${s.avgAttendancePct.toStringAsFixed(1)}%',
                  tone: CleanStatusTone.blue,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${s.studentCount} students • ${s.facultyCount} faculty • ${s.departmentCount} depts',
              style: TextStyle(fontSize: 12.5, color: c.textSecondary),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                CleanButton(
                  label: 'Open Workspace',
                  variant: CleanButtonVariant.secondary,
                  size: CleanButtonSize.compact,
                  icon: LucideIcons.layoutDashboard,
                  onPressed: () {
                    ref
                        .read(selectedPrincipalSchoolIdProvider.notifier)
                        .selectSchool(s.school.id);
                    context.go('/super-admin/school/overview');
                  },
                ),
                CleanButton(
                  label: 'View as Dean',
                  variant: CleanButtonVariant.outline,
                  size: CleanButtonSize.compact,
                  icon: LucideIcons.eye,
                  onPressed: () => _impersonateSchool(s.school),
                ),
              ],
            ),
          ],
        ),
      ),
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
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: width,
        maxWidth: width,
        minHeight: height ?? 0,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.surfaceWhite,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(color: c.borderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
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
            Center(child: child),
          ],
        ),
      ),
    );
  }
}

class _GovernancePillLink extends StatelessWidget {
  const _GovernancePillLink({
    required this.icon,
    required this.label,
    required this.value,
    required this.tone,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final CleanStatusTone tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Material(
      color: c.canvasBackground,
      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            border: Border.all(color: c.borderLight),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: c.primary),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  color: c.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              CleanStatusBadge(label: value, tone: tone),
            ],
          ),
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
        final statCols = w >= 1000 ? 5 : (w >= 620 ? 3 : 2);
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
                for (var i = 0; i < 5; i++)
                  SizedBox(width: statW, child: const ShadSkeleton(height: 114)),
              ],
            ),
            const SizedBox(height: 16),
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
          ],
        );
      },
    );
  }
}
