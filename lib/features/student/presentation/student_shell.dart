import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/offline/local_database.dart';
import '../../../core/ui/catalyst_ui.dart';
import '../../academic/data/academic_repository.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../attendance/data/attendance_repository.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../ecosystem/data/ecosystem_repository.dart';
import '../../shared/data/shared_repository.dart';
import '../../shared/presentation/notifications_screen.dart';
import '../../super_admin/domain/visibility_catalog.dart';

class StudentShell extends ConsumerWidget {
  const StudentShell({
    required this.location,
    required this.child,
    super.key,
  });

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final boot = ref.watch(bootControllerProvider).value;
    final unread = ref.watch(unreadNotificationCountProvider);
    final schoolProfile = ref.watch(schoolProfileProvider).value;
    final pendingSync = ref.watch(pendingOfflineCountProvider).value ?? 0;

    final allDestinations = [
      CatalystNavDestination(
        label: l10n.homeNav,
        icon: LucideIcons.home,
        route: '/student',
        group: 'Dashboard',
        groupIcon: LucideIcons.layoutDashboard,
        accentColor: ShadcnColors.blue,
        primaryMobile: true,
      ),
      const CatalystNavDestination(
        label: 'Announcements',
        icon: LucideIcons.megaphone,
        route: '/student/more',
        group: 'Dashboard',
        groupIcon: LucideIcons.layoutDashboard,
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'Attendance & What-If',
        icon: LucideIcons.calendarCheck,
        route: '/student/attendance',
        group: 'Attendance & Timetable',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.emerald,
        primaryMobile: true,
      ),
      const CatalystNavDestination(
        label: 'Weekly Timetable',
        icon: LucideIcons.calendarDays,
        route: '/student/timetable',
        group: 'Attendance & Timetable',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.indigo,
        primaryMobile: true,
      ),
      const CatalystNavDestination(
        label: 'Leave Requests',
        icon: LucideIcons.calendarOff,
        route: '/student/leave',
        group: 'Attendance & Timetable',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Assignments',
        icon: LucideIcons.clipboardList,
        route: '/student/lms',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Study Materials',
        icon: LucideIcons.folderOpen,
        route: '/student/materials',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Syllabus Tracker',
        icon: LucideIcons.bookOpenCheck,
        route: '/student/syllabus',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Course Registration',
        icon: LucideIcons.listChecks,
        route: '/student/courses',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'My Mentor',
        icon: LucideIcons.heartHandshake,
        route: '/student/mentor',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Results & Report Cards',
        icon: LucideIcons.barChart3,
        route: '/student/academics',
        group: 'Exams & Results',
        groupIcon: LucideIcons.award,
        accentColor: ShadcnColors.emerald,
        primaryMobile: true,
      ),
      const CatalystNavDestination(
        label: 'Schedule & Hall Ticket',
        icon: LucideIcons.ticket,
        route: '/student/hall-ticket',
        group: 'Exams & Results',
        groupIcon: LucideIcons.award,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Model Papers',
        icon: LucideIcons.fileText,
        route: '/student/model-papers',
        group: 'Exams & Results',
        groupIcon: LucideIcons.award,
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Seating & Backlogs',
        icon: LucideIcons.layoutGrid,
        route: '/student/seating',
        group: 'Exams & Results',
        groupIcon: LucideIcons.award,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Quizzes',
        icon: LucideIcons.zap,
        route: '/student/quizzes',
        group: 'Quizzes & AI Prep',
        groupIcon: LucideIcons.sparkles,
        accentColor: ShadcnColors.orange,
      ),
      CatalystNavDestination(
        label: l10n.aiPrepNav,
        icon: LucideIcons.bot,
        route: '/student/ai-prep',
        group: 'Quizzes & AI Prep',
        groupIcon: LucideIcons.sparkles,
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Hostel & Mess Menu',
        icon: LucideIcons.utensils,
        route: '/student/hostel',
        group: 'Hostel',
        groupIcon: LucideIcons.bedDouble,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Hostel Gate Pass',
        icon: LucideIcons.qrCode,
        route: '/student/gate-pass',
        group: 'Hostel',
        groupIcon: LucideIcons.bedDouble,
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'Hostel Feedback',
        icon: LucideIcons.messageSquare,
        route: '/student/hostel-feedback',
        group: 'Hostel',
        groupIcon: LucideIcons.bedDouble,
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Live Bus Tracking',
        icon: LucideIcons.busFront,
        route: '/student/transport',
        group: 'Transport & Campus',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Library & Borrowed',
        icon: LucideIcons.bookCopy,
        route: '/student/library',
        group: 'Transport & Campus',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Clubs & Events',
        icon: LucideIcons.calendarHeart,
        route: '/student/clubs',
        group: 'Transport & Campus',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Placement Drives',
        icon: LucideIcons.briefcase,
        route: '/student/campus-life',
        group: 'Transport & Campus',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Scholarships',
        icon: LucideIcons.graduationCap,
        route: '/student/scholarships',
        group: 'Transport & Campus',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Fees & Online Pay',
        icon: LucideIcons.receipt,
        route: '/student/operations',
        group: 'Fees & Certificates',
        groupIcon: LucideIcons.wallet,
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Certificates',
        icon: LucideIcons.badgeCheck,
        route: '/student/certificates',
        group: 'Fees & Certificates',
        groupIcon: LucideIcons.wallet,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Document Requests',
        icon: LucideIcons.filePlus2,
        route: '/student/documents-req',
        group: 'Services & Profile',
        groupIcon: LucideIcons.userCircle,
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Surveys & Feedback',
        icon: LucideIcons.clipboardType,
        route: '/student/surveys',
        group: 'Services & Profile',
        groupIcon: LucideIcons.userCircle,
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Grievance Helpdesk',
        icon: LucideIcons.headphones,
        route: '/student/helpdesk',
        group: 'Services & Profile',
        groupIcon: LucideIcons.userCircle,
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'My Profile & Docs',
        icon: LucideIcons.user,
        route: '/student/profile',
        group: 'Services & Profile',
        groupIcon: LucideIcons.userCircle,
        accentColor: ShadcnColors.blue,
      ),
      CatalystNavDestination(
        label: l10n.settingsNav,
        icon: LucideIcons.settings,
        route: '/student/settings',
        group: 'Services & Profile',
        groupIcon: LucideIcons.userCircle,
        accentColor: ShadcnColors.slate,
      ),
    ];

    final destinations = allDestinations
        .where((d) => isRouteVisibleForBoot(d.route, boot))
        .toList();

    final pathOnly = Uri.tryParse(location)?.path ?? location;
    final currentRouteVisible = isRouteVisibleForBoot(pathOnly, boot);
    var safeIdx = destinations.indexWhere((d) => d.route == pathOnly);
    if (safeIdx < 0) safeIdx = 0;

    final instCode = (boot?.institutionShortCode.isNotEmpty == true
            ? boot!.institutionShortCode
            : 'CATALYST')
        .toUpperCase();
    final schCode = (schoolProfile?['code'] ?? boot?.schoolCode ?? '')
        .toString()
        .trim()
        .toUpperCase();
    final brandTitle = schCode.isNotEmpty
        ? '$instCode · $schCode | Catalyst'
        : '$instCode | Catalyst';

    return CatalystAdaptiveShell(
      title: destinations[safeIdx].label,
      subtitle:
          '${destinations[safeIdx].group ?? 'Student Workspace'} • ${schoolProfile?['name'] ?? 'Student Portal'}',
      brandTitle: brandTitle,
      brandTooltip:
          '${boot?.institutionName ?? 'College'} • ${schoolProfile?['name'] ?? 'School'}',
      destinations: destinations,
      selectedIndex: safeIdx,
      onSelectIndex: (index) => context.go(destinations[index].route),
      userName: boot?.fullName ?? 'Student',
      userRoleLabel: schCode.isNotEmpty ? '$schCode • Student' : 'Student',
      isOffline: pendingSync > 0,
      onSignOut: () => ref.read(bootControllerProvider.notifier).signOut(),
      pendingSyncCount: pendingSync,
      unreadNotificationCount: unread,
      onOpenNotifications: () => openNotificationsSidePanel(
        context,
        ref,
        onOpenFullInbox: () => context.push('/notifications'),
      ),
      onOpenSettings: () => context.go('/student/settings'),
      body: currentRouteVisible
          ? child
          : ModuleHiddenGate(
              onGoHome: () => context.go('/student'),
            ),
    );
  }
}

class StudentDashboardScreen extends ConsumerStatefulWidget {
  const StudentDashboardScreen({super.key});

  @override
  ConsumerState<StudentDashboardScreen> createState() =>
      _StudentDashboardScreenState();
}

class _StudentDashboardScreenState
    extends ConsumerState<StudentDashboardScreen> {
  List<Map<String, dynamic>> _weekClasses = [];
  List<Map<String, dynamic>> _subjectSummaries = [];
  List<Map<String, dynamic>> _assignments = [];
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadStudentDashboard();
  }

  Future<void> _loadStudentDashboard() async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null || schoolId.isEmpty) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final acadRepo = ref.read(academicRepositoryProvider);
      final attRepo = ref.read(attendanceRepositoryProvider);
      final ecoRepo = ref.read(ecosystemRepositoryProvider);

      final stu = await acadRepo.fetchCurrentStudentRecord();
      String? activeSectionId;
      List<Map<String, dynamic>> attSummary = [];
      if (stu != null) {
        final enrollments = await acadRepo.fetchStudentEnrollments(stu.id);
        final activeEnr = enrollments.cast<Map<String, dynamic>?>().firstWhere(
              (e) => e?['status'] == 'active',
              orElse: () => enrollments.isNotEmpty ? enrollments.first : null,
            );
        activeSectionId = activeEnr?['section_id']?.toString();
        attSummary = await attRepo.fetchStudentAttendanceSummary(stu.id);
      }

      final allTimetables = await attRepo.fetchTimetables(schoolId);
      final myTimetables = activeSectionId != null
          ? allTimetables
              .where((r) => r['section_id']?.toString() == activeSectionId)
              .toList()
          : <Map<String, dynamic>>[];

      final allAssign = await ecoRepo.fetchAssignments(schoolId);
      final myAssign = activeSectionId != null
          ? allAssign
              .where((a) => a['section_id']?.toString() == activeSectionId)
              .toList()
          : allAssign;

      if (mounted) {
        setState(() {
          _weekClasses = myTimetables;
          _subjectSummaries = attSummary;
          _assignments = myAssign;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loadError = '$e');
    }
    if (mounted) setState(() => _loading = false);
  }

  void _refreshAll() {
    ref.invalidate(dashboardSummaryProvider);
    _loadStudentDashboard();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final profile = ref.watch(schoolProfileProvider).value;
    final threshold =
        (profile?['attendance_threshold_pct'] as num?)?.toDouble() ?? 75.0;
    final stats = summaryAsync.value ?? <String, dynamic>{};

    const schedulePalettes = [
      [Color(0xFF2563EB), Color(0xFF2563EB)],
      [Color(0xFF059669), Color(0xFF059669)],
      [Color(0xFF6366F1), Color(0xFF6366F1)],
      [Color(0xFFD97706), Color(0xFFD97706)],
      [Color(0xFF0891B2), Color(0xFF0891B2)],
      [Color(0xFF7C3AED), Color(0xFF7C3AED)],
    ];

    final attPct = (stats['attendance_pct'] as num?)?.toDouble() ?? 100.0;
    final shortageCount = (stats['shortage_subjects'] as num?)?.toInt() ?? 0;
    final pendingFees = (stats['pending_fee_amount'] as num?)?.toDouble() ?? 0.0;
    final pubResults = (stats['published_results'] as num?)?.toInt() ?? 0;
    final aiUsed = (stats['ai_used_today'] as num?)?.toInt() ?? 0;
    final certsCount = (stats['certificates_count'] as num?)?.toInt() ?? 0;

    var totalClasses = 0;
    var attendedClasses = 0;
    for (final s in _subjectSummaries) {
      totalClasses += (s['total_classes'] as num?)?.toInt() ?? 0;
      attendedClasses += (s['attended_classes'] as num?)?.toInt() ?? 0;
    }
    final missedClasses = (totalClasses - attendedClasses).clamp(0, totalClasses);

    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final daySlices = [
      for (var d = 1; d <= 6; d++)
        CleanChartSlice(
          label: weekdays[d - 1],
          value: _weekClasses
              .where((r) => (r['day_of_week'] as num?)?.toInt() == d)
              .length
              .toDouble(),
          color: d == DateTime.now().weekday
              ? const Color(0xFF2563EB)
              : const Color(0xFF6366F1),
        ),
    ];

    final subjectBars = [
      for (var i = 0; i < _subjectSummaries.take(5).length; i++)
        CleanChartSlice(
          label: (_subjectSummaries[i]['subjects']?['code'] ?? 'SUB')
              .toString(),
          value: ((_subjectSummaries[i]['percentage'] as num?)?.toDouble() ?? 0),
          color: ((_subjectSummaries[i]['percentage'] as num?)?.toDouble() ?? 0) >=
                  threshold
              ? const Color(0xFF059669)
              : const Color(0xFFDC2626),
        ),
    ];

    return RefreshIndicator(
      onRefresh: () async => _refreshAll(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      CleanStatusBadge(
                        label:
                            'Attendance Goal ${threshold.toStringAsFixed(0)}%',
                        tone: CleanStatusTone.blue,
                      ),
                      CleanStatusBadge(
                        label: pendingFees == 0
                            ? 'Dues: Clear'
                            : 'Dues: INR ${pendingFees.toStringAsFixed(0)}',
                        tone: pendingFees == 0
                            ? CleanStatusTone.success
                            : CleanStatusTone.warning,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    CleanButton(
                      label: 'My Timetable',
                      variant: CleanButtonVariant.outline,
                      size: CleanButtonSize.compact,
                      icon: LucideIcons.calendarDays,
                      onPressed: () => context.go('/student/timetable'),
                    ),
                    CleanButton(
                      label: 'AI Exam Prep',
                      size: CleanButtonSize.compact,
                      icon: LucideIcons.sparkles,
                      onPressed: () => context.go('/student/ai-prep'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (summaryAsync.hasError || _loadError != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: CatalystErrorState(
                  message: _loadError ?? summaryAsync.error.toString(),
                  onRetry: _refreshAll,
                ),
              ),
            if (shortageCount > 0 || attPct < threshold) ...[
              CleanCard(
                padding: const EdgeInsets.all(14),
                accentBorderColor: c.destructiveBorder,
                child: Row(
                  children: [
                    Icon(LucideIcons.triangleAlert,
                        size: 18, color: c.destructive),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Attendance Shortage Warning: $shortageCount subject(s) below ${threshold.toStringAsFixed(0)}% threshold (overall ${attPct.toStringAsFixed(1)}%).',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: c.destructive,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CleanButton(
                      label: 'What-If Tool',
                      variant: CleanButtonVariant.secondary,
                      size: CleanButtonSize.compact,
                      onPressed: () => context.go('/student/attendance'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            LayoutBuilder(
              builder: (ctx, constraints) {
                final cols = constraints.maxWidth >= 1000
                    ? 4
                    : (constraints.maxWidth >= 560 ? 2 : 1);
                final cardWidth =
                    (constraints.maxWidth - 16 * (cols - 1)) / cols;
                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    SizedBox(
                      width: cardWidth,
                      child: KpiMetricCard(
                        icon: LucideIcons.calendarCheck,
                        accentColor: const Color(0xFF2563EB),
                        value: '${attPct.toStringAsFixed(1)}%',
                        label: 'Overall Attendance',
                        trendText: attPct < threshold
                            ? '$shortageCount alerts'
                            : 'On track',
                        trendPositive: attPct >= threshold,
                        comparisonText: 'min ${threshold.toStringAsFixed(0)}%',
                        onTap: () => context.go('/student/attendance'),
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: KpiMetricCard(
                        icon: LucideIcons.award,
                        accentColor: const Color(0xFF059669),
                        value: '$pubResults',
                        label: 'Exams & Results',
                        trendText: 'SGPA ${stats['latest_sgpa'] ?? 'Pending'}',
                        trendPositive: pubResults > 0 ? true : null,
                        comparisonText: 'published',
                        onTap: () => context.go('/student/academics'),
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: KpiMetricCard(
                        icon: LucideIcons.wallet,
                        accentColor: const Color(0xFFD97706),
                        value: 'INR ${pendingFees.toStringAsFixed(0)}',
                        label: 'Fee Balance Due',
                        trendText: pendingFees == 0 ? 'Settled' : 'Due',
                        trendPositive: pendingFees == 0,
                        comparisonText: 'tuition & hostel',
                        onTap: () => context.go('/student/operations'),
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: KpiMetricCard(
                        icon: LucideIcons.sparkles,
                        accentColor: const Color(0xFF7C3AED),
                        value: '$aiUsed',
                        label: 'AI Prep & Certs',
                        trendText: '$certsCount certs',
                        comparisonText: 'AI prompts today',
                        onTap: () => context.go('/student/ai-prep'),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (_, constraints) {
                final w = constraints.maxWidth;
                final cols = w >= 1080 ? 3 : (w >= 640 ? 2 : 1);
                const gap = 16.0;
                final cardW = (w - gap * (cols - 1)) / cols;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    SizedBox(
                      width: cardW,
                      child: CleanCard(
                        padding: const EdgeInsets.all(18),
                        accentColor: const Color(0xFF2563EB),
                        leadingIcon: LucideIcons.gauge,
                        title: 'Attendance Standing',
                        subtitle:
                            'Present vs missed periods (${threshold.toStringAsFixed(0)}% goal)',
                        child: SizedBox(
                          height: 196,
                          child: totalClasses > 0
                              ? CleanSemiGaugeChart(
                                  primaryLabel: 'Present',
                                  primaryCount: attendedClasses,
                                  secondaryLabel: 'Absent',
                                  secondaryCount: missedClasses,
                                )
                              : CleanSegmentedRingChart(
                                  ratio: (attPct / 100).clamp(0.0, 1.0),
                                  statusLabel:
                                      '${attPct.toStringAsFixed(0)}% Standing',
                                  activeColor: attPct >= threshold
                                      ? c.success
                                      : c.destructive,
                                  caption: 'Overall percentage',
                                ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: cardW,
                      child: CleanCard(
                        padding: const EdgeInsets.all(18),
                        accentColor: const Color(0xFF059669),
                        leadingIcon: LucideIcons.barChart2,
                        title: 'Subject Attendance (%)',
                        subtitle: 'Percentage across enrolled subjects',
                        child: SizedBox(
                          height: 196,
                          child: CleanHorizontalRankBars(
                            items: subjectBars,
                            emptyLabel: 'No attendance marked yet',
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: cardW,
                      child: CleanCard(
                        padding: const EdgeInsets.all(18),
                        accentColor: const Color(0xFF7C3AED),
                        leadingIcon: LucideIcons.calendarDays,
                        title: 'Weekly Class Density',
                        subtitle: 'Scheduled sessions Monday – Saturday',
                        child: SizedBox(
                          height: 196,
                          child: CleanStepBarChart(
                            height: 170,
                            slices: daySlices,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (_, constraints) {
                final wide = constraints.maxWidth >= 960;
                final assignCard = CleanCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  title:
                      'Active Section Assignments (${_assignments.length})',
                  subtitle: 'Pending coursework and submission deadlines',
                  trailing: CleanButton(
                    label: 'Open LMS',
                    variant: CleanButtonVariant.outline,
                    size: CleanButtonSize.compact,
                    onPressed: () => context.go('/student/lms'),
                  ),
                  child: _loading
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: ShadSkeleton(height: 140),
                        )
                      : CatalystDataTable<Map<String, dynamic>>(
                          items: _assignments,
                          embedded: true,
                          pageSize: 6,
                          emptyTitle: 'No Assignments Pending',
                          emptyMessage:
                              'Faculty assignments for your class section appear here.',
                          columns: [
                            CatalystColumn<Map<String, dynamic>>(
                              label: 'Assignment',
                              cellBuilder: (_, a) => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    a['title']?.toString() ?? 'Assignment',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall,
                                  ),
                                  Text(
                                    a['subjects']?['code']?.toString() ?? '—',
                                    style:
                                        catalystMonoStyle(context, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            CatalystColumn<Map<String, dynamic>>(
                              label: 'Due Date',
                              cellBuilder: (_, a) => Text(
                                a['due_at']?.toString().split('T').first ?? '—',
                                style: const TextStyle(
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                            CatalystColumn<Map<String, dynamic>>(
                              label: 'Max Marks',
                              numeric: true,
                              cellBuilder: (_, a) => Text(
                                '${a['max_marks'] ?? '-'}',
                                style: const TextStyle(
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                            CatalystColumn<Map<String, dynamic>>(
                              label: 'Action',
                              cellBuilder: (_, _) => CleanButton(
                                label: 'Open',
                                variant: CleanButtonVariant.outline,
                                size: CleanButtonSize.compact,
                                onPressed: () => context.go('/student/lms'),
                              ),
                            ),
                          ],
                          mobileCardBuilder: (_, a) => Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        a['title']?.toString() ?? 'Assignment',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall,
                                      ),
                                      Text(
                                        '${a['subjects']?['code'] ?? ''} • Due ${a['due_at']?.toString().split('T').first ?? '-'}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                CleanButton(
                                  label: 'Submit',
                                  size: CleanButtonSize.compact,
                                  onPressed: () => context.go('/student/lms'),
                                ),
                              ],
                            ),
                          ),
                        ),
                );

                final campusCard = CleanCard(
                  padding: const EdgeInsets.all(16),
                  title: 'Campus & Exam Desk',
                  subtitle: 'Quick navigation across student services',
                  child: Column(
                    children: [
                      _StudentQuickRow(
                        icon: LucideIcons.ticket,
                        title: 'Exam Schedule & Hall Ticket',
                        subtitle: 'View dates & printable hall tickets',
                        onTap: () => context.go('/student/hall-ticket'),
                      ),
                      const ShadDivider(),
                      _StudentQuickRow(
                        icon: LucideIcons.zap,
                        title: 'Online Quizzes',
                        subtitle: 'Timed quizzes & auto-graded scores',
                        onTap: () => context.go('/student/quizzes'),
                      ),
                      const ShadDivider(),
                      _StudentQuickRow(
                        icon: LucideIcons.fileText,
                        title: 'Previous Model Papers',
                        subtitle: 'Question papers & study materials',
                        onTap: () => context.go('/student/model-papers'),
                      ),
                      const ShadDivider(),
                      _StudentQuickRow(
                        icon: LucideIcons.busFront,
                        title: 'Live Bus Tracking',
                        subtitle: 'Real-time stops, ETA & bus pass',
                        onTap: () => context.go('/student/transport'),
                      ),
                      const ShadDivider(),
                      _StudentQuickRow(
                        icon: LucideIcons.qrCode,
                        title: 'Hostel & QR Gate Pass',
                        subtitle: 'Outing passes & weekly mess menu',
                        onTap: () => context.go('/student/gate-pass'),
                      ),
                      const ShadDivider(),
                      _StudentQuickRow(
                        icon: LucideIcons.badgeCheck,
                        title: 'Digital Certificates ($certsCount)',
                        subtitle: 'Verified downloads & QR links',
                        onTap: () => context.go('/student/certificates'),
                      ),
                    ],
                  ),
                );

                if (!wide) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      assignCard,
                      const SizedBox(height: 16),
                      campusCard,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: assignCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 2, child: campusCard),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            if (_loading)
              const ShadSkeleton(height: 220)
            else
              CatalystWeeklySchedule(
                title: 'My Weekly Class Schedule',
                emptyTitle: 'No timetable mapped to your section yet',
                emptyMessage:
                    'Once you are enrolled into an active class section with timetable periods, your classes appear here.',
                emptyActionLabel: 'View Attendance Summary',
                onEmptyAction: () => context.go('/student/attendance'),
                blocks: [
                  for (var idx = 0; idx < _weekClasses.length; idx++)
                    _studentBlock(
                      _weekClasses[idx],
                      schedulePalettes[idx % schedulePalettes.length],
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  CatalystScheduleBlock _studentBlock(
    Map<String, dynamic> row,
    List<Color> gradient,
  ) {
    final slot = row['timetable_slots'] as Map<String, dynamic>?;
    final sub = row['subjects'] as Map<String, dynamic>?;
    final fac = row['faculty']?['profiles']?['full_name']?.toString();
    return CatalystScheduleBlock(
      title: '${sub?['code'] ?? ''} ${sub?['name'] ?? 'Class'}'.trim(),
      subtitle:
          'Rm ${row['rooms']?['name'] ?? '-'}${fac != null ? ' • $fac' : ''}',
      dayOfWeek: (row['day_of_week'] as num?)?.toInt() ?? 1,
      startTime: slot?['start_time']?.toString() ?? '09:00',
      endTime: slot?['end_time']?.toString() ?? '10:00',
      tag: (sub?['code']?.toString() ?? 'ST').toUpperCase(),
      gradient: gradient,
      onTap: () => context.go('/student/timetable'),
    );
  }
}

class _StudentQuickRow extends StatelessWidget {
  const _StudentQuickRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: c.surfaceMuted,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(color: c.borderLight),
              ),
              child: Icon(icon, size: 16, color: c.textPrimary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight, size: 16, color: c.textMuted),
          ],
        ),
      ),
    );
  }
}
