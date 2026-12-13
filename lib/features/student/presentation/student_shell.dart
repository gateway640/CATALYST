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
    final collegeProfile = ref.watch(collegeProfileProvider).value;
    final pendingSync = ref.watch(pendingOfflineCountProvider).value ?? 0;

    final destinations = [
      CatalystNavDestination(
        label: l10n.homeNav,
        icon: LucideIcons.home,
        route: '/student',
        group: 'Dashboard',
        groupIcon: LucideIcons.layoutDashboard,
        accentColor: ShadcnColors.blue,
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
      ),
      const CatalystNavDestination(
        label: 'Weekly Timetable',
        icon: LucideIcons.calendarDays,
        route: '/student/timetable',
        group: 'Attendance & Timetable',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.indigo,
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

    final pathOnly = Uri.tryParse(location)?.path ?? location;
    var safeIdx = destinations.indexWhere((d) => d.route == pathOnly);
    if (safeIdx < 0) safeIdx = 0;

    return CatalystAdaptiveShell(
      title: destinations[safeIdx].label,
      subtitle:
          '${destinations[safeIdx].group ?? 'Academics'} • ${collegeProfile?['name'] ?? 'Student Portal'}',
      brandTitle: CatalystAdaptiveShell.formatBrandTitle(collegeProfile),
      brandTooltip: collegeProfile?['name']?.toString(),
      destinations: destinations,
      selectedIndex: safeIdx,
      onSelectIndex: (index) => context.go(destinations[index].route),
      userName: boot?.fullName ?? 'Student',
      userRoleLabel: collegeProfile?['code'] != null
          ? '${collegeProfile!['code'].toString().toUpperCase()} • Student'
          : 'Student',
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
      body: child,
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
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null || collegeId.isEmpty) {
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

      final allTimetables = await attRepo.fetchTimetables(collegeId);
      final myTimetables = activeSectionId != null
          ? allTimetables
              .where((r) => r['section_id']?.toString() == activeSectionId)
              .toList()
          : <Map<String, dynamic>>[];

      final allAssign = await ecoRepo.fetchAssignments(collegeId);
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

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final boot = ref.watch(bootControllerProvider).value;
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final profile = ref.watch(collegeProfileProvider).value;
    final threshold =
        (profile?['attendance_threshold_pct'] as num?)?.toDouble() ?? 75.0;
    final stats = summaryAsync.value ?? <String, dynamic>{};
    final gradients = [
      ShadcnColors.purpleGradient,
      ShadcnColors.blueGradient,
      ShadcnColors.amberGradient,
      ShadcnColors.pinkGradient,
      ShadcnColors.emeraldGradient,
      ShadcnColors.cyanGradient,
    ];

    final attPct = (stats['attendance_pct'] as num?)?.toDouble() ?? 100.0;
    final shortageCount = (stats['shortage_subjects'] as num?)?.toInt() ?? 0;
    final pendingFees = (stats['pending_fee_amount'] as num?)?.toDouble() ?? 0.0;
    final pubResults = (stats['published_results'] as num?)?.toInt() ?? 0;
    final aiUsed = (stats['ai_used_today'] as num?)?.toInt() ?? 0;
    final certsCount = (stats['certificates_count'] as num?)?.toInt() ?? 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, ${boot?.fullName ?? 'Student'}',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${profile?['name'] ?? 'Campus Portal'}  •  Classes, Attendance, Exams & Services',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  CleanButton(
                    label: 'My Timetable',
                    variant: CleanButtonVariant.outline,
                    size: CleanButtonSize.compact,
                    icon: Iconsax.calendar_2_copy,
                    onPressed: () => context.go('/student/timetable'),
                  ),
                  CleanButton(
                    label: 'AI Exam Prep',
                    size: CleanButtonSize.compact,
                    icon: Iconsax.magic_star_copy,
                    onPressed: () => context.go('/student/ai-prep'),
                  ),
                  CleanButton(
                    label: 'Refresh',
                    variant: CleanButtonVariant.ghost,
                    size: CleanButtonSize.compact,
                    icon: Iconsax.global_refresh_copy,
                    onPressed: () {
                      ref.invalidate(dashboardSummaryProvider);
                      _loadStudentDashboard();
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (summaryAsync.hasError || _loadError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: CatalystErrorState(
                message: _loadError ?? summaryAsync.error.toString(),
                onRetry: () {
                  ref.invalidate(dashboardSummaryProvider);
                  _loadStudentDashboard();
                },
              ),
            ),
          if (shortageCount > 0 || attPct < threshold) ...[
            CleanCard(
              padding: const EdgeInsets.all(14),
              accentBorderColor: c.destructiveBorder,
              child: Row(
                children: [
                  Icon(Iconsax.info_circle_copy, size: 18, color: c.destructive),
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
                    variant: CleanButtonVariant.outline,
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
                      icon: Iconsax.calendar_tick_copy,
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
                      icon: Iconsax.award_copy,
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
                      icon: Iconsax.wallet_money_copy,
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
                      icon: Iconsax.magic_star_copy,
                      value: '$aiUsed',
                      label: 'AI Prep & Certs',
                      trendText: '$certsCount certs',
                      comparisonText: '• AI prompts today',
                      onTap: () => context.go('/student/ai-prep'),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (ctx, constraints) {
              final cols = constraints.maxWidth >= 1000
                  ? 4
                  : (constraints.maxWidth >= 600 ? 2 : 1);
              final cardWidth =
                  (constraints.maxWidth - CatalystSpacing.s16 * (cols - 1)) /
                      cols;
              return Wrap(
                spacing: CatalystSpacing.s16,
                runSpacing: CatalystSpacing.s16,
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: CatalystPipelineCard(
                      title: 'Subject Attendance',
                      accentColor: ShadcnColors.emerald,
                      footerLabel:
                          '${_subjectSummaries.length} subjects tracked',
                      actionLabel: 'Details',
                      onAction: () => context.go('/student/attendance'),
                      items: [
                        for (var i = 0;
                            i < _subjectSummaries.take(3).length;
                            i++)
                          _subjectSummaryItem(
                            _subjectSummaries[i],
                            gradients[i % 4].last,
                            threshold,
                          ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: CatalystPipelineCard(
                      title: 'Assignments & LMS',
                      accentColor: ShadcnColors.blue,
                      footerLabel: '${_assignments.length} assignments in section',
                      actionLabel: 'Open',
                      onAction: () => context.go('/student/lms'),
                      items: _assignments.isNotEmpty
                          ? [
                              for (var i = 0;
                                  i < _assignments.take(3).length;
                                  i++)
                                CatalystPipelineItem(
                                  badgeCode: 'AS',
                                  badgeColor: ShadcnColors.blue,
                                  title: _assignments[i]['title']?.toString() ??
                                      'Assignment',
                                  trailingText: 'Due',
                                  onTap: () => context.go('/student/lms'),
                                ),
                            ]
                          : [
                              CatalystPipelineItem(
                                badgeCode: 'SM',
                                badgeColor: ShadcnColors.cyan,
                                title: 'Study Materials & Notes',
                                completed: true,
                                onTap: () => context.go('/student/materials'),
                              ),
                              CatalystPipelineItem(
                                badgeCode: 'SY',
                                badgeColor: ShadcnColors.teal,
                                title: 'Syllabus Coverage',
                                completed: true,
                                onTap: () => context.go('/student/syllabus'),
                              ),
                              CatalystPipelineItem(
                                badgeCode: 'CR',
                                badgeColor: ShadcnColors.indigo,
                                title: 'Course Registration',
                                completed: true,
                                onTap: () => context.go('/student/courses'),
                              ),
                            ],
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: CatalystPipelineCard(
                      title: 'Assessments & AI',
                      accentColor: ShadcnColors.violet,
                      footerLabel: 'Quizzes, model papers & hall tickets',
                      actionLabel: 'Explore',
                      onAction: () => context.go('/student/hall-ticket'),
                      items: [
                        CatalystPipelineItem(
                          badgeCode: 'HT',
                          badgeColor: ShadcnColors.indigo,
                          title: 'Exam Schedule & Hall Ticket',
                          completed: true,
                          onTap: () => context.go('/student/hall-ticket'),
                        ),
                        CatalystPipelineItem(
                          badgeCode: 'QZ',
                          badgeColor: ShadcnColors.orange,
                          title: 'Online Quizzes',
                          completed: true,
                          onTap: () => context.go('/student/quizzes'),
                        ),
                        CatalystPipelineItem(
                          badgeCode: 'MP',
                          badgeColor: ShadcnColors.cyan,
                          title: 'Previous Model Papers',
                          completed: true,
                          onTap: () => context.go('/student/model-papers'),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: CatalystPipelineCard(
                      title: 'Campus, Bus & Hostel',
                      accentColor: ShadcnColors.amber,
                      footerLabel: 'Gate pass, live bus & scholarships',
                      actionLabel: 'Open',
                      onAction: () => context.go('/student/transport'),
                      items: [
                        CatalystPipelineItem(
                          badgeCode: 'BS',
                          badgeColor: ShadcnColors.cyan,
                          title: 'Live Bus Tracking',
                          completed: true,
                          onTap: () => context.go('/student/transport'),
                        ),
                        CatalystPipelineItem(
                          badgeCode: 'GP',
                          badgeColor: ShadcnColors.orange,
                          title: 'Hostel & QR Gate Pass',
                          completed: true,
                          onTap: () => context.go('/student/gate-pass'),
                        ),
                        CatalystPipelineItem(
                          badgeCode: 'CT',
                          badgeColor: ShadcnColors.emerald,
                          title: 'Digital Certificates ($certsCount)',
                          completed: certsCount > 0,
                          onTap: () => context.go('/student/certificates'),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: CatalystSpacing.s20),
          if (_loading)
            const CatalystLoadingState(message: 'Loading your weekly schedule...')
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
                    gradients[idx % gradients.length],
                  ),
              ],
            ),
        ],
      ),
    );
  }

  CatalystPipelineItem _subjectSummaryItem(
    Map<String, dynamic> s,
    Color color,
    double threshold,
  ) {
    final sub = s['subjects'] as Map<String, dynamic>?;
    final pct = (s['percentage'] as num?)?.toDouble() ?? 0.0;
    final ok = pct >= threshold;
    return CatalystPipelineItem(
      badgeCode: (sub?['code']?.toString() ?? 'SB')
          .padRight(2)
          .substring(0, 2)
          .toUpperCase(),
      badgeColor: ok ? color : ShadcnColors.rose,
      title: sub?['name']?.toString() ?? 'Subject',
      trailingText: '${pct.toStringAsFixed(0)}%',
      onTap: () => context.go('/student/attendance'),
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
