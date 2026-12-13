import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/offline/local_database.dart';
import '../../../core/ui/catalyst_ui.dart';
import '../../academic/data/academic_repository.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../attendance/data/attendance_repository.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../ecosystem/data/ecosystem_repository.dart';
import '../../shared/data/shared_repository.dart';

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
    final pendingSync = ref.watch(pendingOfflineCountProvider).value ?? 0;

    final destinations = [
      CatalystNavDestination(
        label: l10n.homeNav,
        icon: Iconsax.home_2_copy,
        route: '/student',
        group: 'Home & Schedule',
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Attendance & What-If',
        icon: Iconsax.calendar_tick_copy,
        route: '/student/attendance',
        group: 'Home & Schedule',
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Weekly Timetable',
        icon: Iconsax.calendar_2_copy,
        route: '/student/timetable',
        group: 'Home & Schedule',
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Results & Report Cards',
        icon: Iconsax.award_copy,
        route: '/student/academics',
        group: 'Exams & AI Prep',
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Schedule & Hall Ticket',
        icon: Iconsax.ticket_copy,
        route: '/student/hall-ticket',
        group: 'Exams & AI Prep',
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Model Papers',
        icon: Iconsax.document_text_copy,
        route: '/student/model-papers',
        group: 'Exams & AI Prep',
        accentColor: ShadcnColors.cyan,
      ),
      if (boot?.quizzesEnabled ?? true)
        const CatalystNavDestination(
          label: 'Quizzes',
          icon: Iconsax.flash_1_copy,
          route: '/student/quizzes',
          group: 'Exams & AI Prep',
          accentColor: ShadcnColors.orange,
        ),
      if (boot?.aiEnabled ?? true)
        CatalystNavDestination(
          label: l10n.aiPrepNav,
          icon: Iconsax.magic_star_copy,
          route: '/student/ai-prep',
          group: 'Exams & AI Prep',
          accentColor: ShadcnColors.violet,
        ),
      const CatalystNavDestination(
        label: 'Assignments',
        icon: Iconsax.task_square_copy,
        route: '/student/lms',
        group: 'LMS & Academics',
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Study Materials',
        icon: Iconsax.folder_open_copy,
        route: '/student/materials',
        group: 'LMS & Academics',
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Syllabus Tracker',
        icon: Iconsax.book_saved_copy,
        route: '/student/syllabus',
        group: 'LMS & Academics',
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Course Registration',
        icon: Iconsax.book_copy,
        route: '/student/courses',
        group: 'LMS & Academics',
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'My Mentor',
        icon: Iconsax.heart_tick_copy,
        route: '/student/mentor',
        group: 'LMS & Academics',
        accentColor: ShadcnColors.rose,
      ),
      if (boot?.hostelEnabled ?? true) ...[
        const CatalystNavDestination(
          label: 'Hostel & Mess Menu',
          icon: Iconsax.house_2_copy,
          route: '/student/hostel',
          group: 'Hostel, Bus & Campus',
          accentColor: ShadcnColors.amber,
        ),
        const CatalystNavDestination(
          label: 'Hostel Gate Pass',
          icon: Iconsax.scan_copy,
          route: '/student/gate-pass',
          group: 'Hostel, Bus & Campus',
          accentColor: ShadcnColors.orange,
        ),
        const CatalystNavDestination(
          label: 'Hostel Feedback',
          icon: Iconsax.star_1_copy,
          route: '/student/hostel-feedback',
          group: 'Hostel, Bus & Campus',
          accentColor: ShadcnColors.rose,
        ),
      ],
      if (boot?.transportEnabled ?? true)
        const CatalystNavDestination(
          label: 'Live Bus Tracking',
          icon: Iconsax.bus_copy,
          route: '/student/transport',
          group: 'Hostel, Bus & Campus',
          accentColor: ShadcnColors.cyan,
        ),
      if (boot?.libraryEnabled ?? true)
        const CatalystNavDestination(
          label: 'Library & Borrowed',
          icon: Iconsax.archive_book_copy,
          route: '/student/library',
          group: 'Hostel, Bus & Campus',
          accentColor: ShadcnColors.indigo,
        ),
      const CatalystNavDestination(
        label: 'Clubs & Events',
        icon: Iconsax.cup_copy,
        route: '/student/clubs',
        group: 'Hostel, Bus & Campus',
        accentColor: ShadcnColors.violet,
      ),
      if (boot?.placementsEnabled ?? true)
        const CatalystNavDestination(
          label: 'Placement Drives',
          icon: Iconsax.briefcase_copy,
          route: '/student/campus-life',
          group: 'Hostel, Bus & Campus',
          accentColor: ShadcnColors.emerald,
        ),
      const CatalystNavDestination(
        label: 'Scholarships',
        icon: Iconsax.medal_star_copy,
        route: '/student/scholarships',
        group: 'Hostel, Bus & Campus',
        accentColor: ShadcnColors.emerald,
      ),
      if (boot?.feesEnabled ?? true)
        const CatalystNavDestination(
          label: 'Fees & Online Pay',
          icon: Iconsax.wallet_money_copy,
          route: '/student/operations',
          group: 'Fees, Certs & Services',
          accentColor: ShadcnColors.teal,
        ),
      if (boot?.certificatesEnabled ?? true)
        const CatalystNavDestination(
          label: 'Certificates',
          icon: Iconsax.shield_tick_copy,
          route: '/student/certificates',
          group: 'Fees, Certs & Services',
          accentColor: ShadcnColors.amber,
        ),
      const CatalystNavDestination(
        label: 'Document Requests',
        icon: Iconsax.note_2_copy,
        route: '/student/documents-req',
        group: 'Fees, Certs & Services',
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Surveys & Feedback',
        icon: Iconsax.message_favorite_copy,
        route: '/student/surveys',
        group: 'Fees, Certs & Services',
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Grievance Helpdesk',
        icon: Iconsax.message_question_copy,
        route: '/student/helpdesk',
        group: 'Fees, Certs & Services',
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'Seating & Backlogs',
        icon: Iconsax.category_2_copy,
        route: '/student/seating',
        group: 'Fees, Certs & Services',
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Leave Requests',
        icon: Iconsax.calendar_remove_copy,
        route: '/student/leave',
        group: 'Fees, Certs & Services',
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Announcements',
        icon: Iconsax.sms_notification_copy,
        route: '/student/more',
        group: 'Fees, Certs & Services',
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'My Profile & Docs',
        icon: Iconsax.user_copy,
        route: '/student/profile',
        group: 'Profile',
        accentColor: ShadcnColors.blue,
      ),
      CatalystNavDestination(
        label: l10n.settingsNav,
        icon: Iconsax.setting_2_copy,
        route: '/student/settings',
        group: 'Profile',
        accentColor: ShadcnColors.slate,
      ),
    ];

    final pathOnly = Uri.tryParse(location)?.path ?? location;
    var safeIdx = destinations.indexWhere((d) => d.route == pathOnly);
    if (safeIdx < 0) safeIdx = 0;

    return CatalystAdaptiveShell(
      title: destinations[safeIdx].label,
      destinations: destinations,
      selectedIndex: safeIdx,
      onSelectIndex: (index) => context.go(destinations[index].route),
      userName: boot?.fullName ?? 'Student',
      userRoleLabel: 'student',
      isOffline: pendingSync > 0,
      onSignOut: () => ref.read(bootControllerProvider.notifier).signOut(),
      pendingSyncCount: pendingSync,
      unreadNotificationCount: unread,
      onOpenNotifications: () => context.push('/notifications'),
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
    final c = context.colors;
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
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: CatalystSpacing.s12,
            runSpacing: CatalystSpacing.s8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, ${boot?.fullName ?? 'Student'}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text(
                    '${profile?['name'] ?? 'Campus Portal'}  |  Classes, Attendance, Exams & Services',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              Wrap(
                spacing: CatalystSpacing.s8,
                children: [
                  CatalystButton(
                    label: 'AI Exam Prep',
                    icon: Iconsax.magic_star_copy,
                    onPressed: () => context.go('/student/ai-prep'),
                  ),
                  CatalystButton(
                    label: 'Refresh',
                    variant: CatalystButtonVariant.ghost,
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
          const SizedBox(height: CatalystSpacing.s20),
          if (summaryAsync.hasError || _loadError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: CatalystSpacing.s16),
              child: CatalystErrorState(
                message: _loadError ?? summaryAsync.error.toString(),
                onRetry: () {
                  ref.invalidate(dashboardSummaryProvider);
                  _loadStudentDashboard();
                },
              ),
            ),
          if (shortageCount > 0 || attPct < threshold) ...[
            CatalystCard(
              accentStripColor: ShadcnColors.rose,
              padding: const EdgeInsets.all(CatalystSpacing.s16),
              child: Row(
                children: [
                  const Icon(
                    Iconsax.info_circle_copy,
                    size: 20,
                    color: ShadcnColors.rose,
                  ),
                  const SizedBox(width: CatalystSpacing.s12),
                  Expanded(
                    child: Text(
                      'Attendance Shortage Warning: $shortageCount subject(s) below ${threshold.toStringAsFixed(0)}% threshold (overall ${attPct.toStringAsFixed(1)}%). Open Attendance & What-If to plan recovery.',
                      style: TextStyle(
                        color: c.danger,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: CatalystSpacing.s8),
                  CatalystButton(
                    label: 'What-If Tool',
                    variant: CatalystButtonVariant.secondary,
                    size: CatalystButtonSize.compact,
                    onPressed: () => context.go('/student/attendance'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: CatalystSpacing.s16),
          ],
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
                    child: CatalystGradientTrackerCard(
                      title: 'Overall Attendance',
                      value: '${attPct.toStringAsFixed(1)}%',
                      subtitle: attPct < threshold
                          ? 'Below ${threshold.toStringAsFixed(0)}% threshold ($shortageCount alerts)'
                          : 'On track above ${threshold.toStringAsFixed(0)}%',
                      chipLabel: 'Attendance',
                      gradient: attPct < threshold
                          ? ShadcnColors.pinkGradient
                          : ShadcnColors.emeraldGradient,
                      icon: Iconsax.calendar_tick_copy,
                      progress: (attPct / 100.0).clamp(0.1, 1.0),
                      onTap: () => context.go('/student/attendance'),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: CatalystGradientTrackerCard(
                      title: 'Exams & Results',
                      value: '$pubResults',
                      subtitle:
                          'Latest SGPA: ${stats['latest_sgpa'] ?? 'Pending'}',
                      chipLabel: 'Performance',
                      gradient: ShadcnColors.purpleGradient,
                      icon: Iconsax.award_copy,
                      progress: pubResults > 0 ? 0.85 : 0.35,
                      onTap: () => context.go('/student/academics'),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: CatalystGradientTrackerCard(
                      title: 'Fee Balance Due',
                      value: 'INR ${pendingFees.toStringAsFixed(0)}',
                      subtitle: pendingFees > 0
                          ? 'Tap to pay online & get receipt'
                          : 'All tuition dues settled',
                      chipLabel: 'Fees',
                      gradient: ShadcnColors.amberGradient,
                      icon: Iconsax.wallet_money_copy,
                      progress: pendingFees > 0 ? 0.55 : 1.0,
                      onTap: () => context.go('/student/operations'),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: CatalystGradientTrackerCard(
                      title: 'AI Prep & Certs',
                      value: '$aiUsed',
                      subtitle:
                          'AI prompts today • $certsCount digital certs',
                      chipLabel: 'Study Hub',
                      gradient: ShadcnColors.blueGradient,
                      icon: Iconsax.magic_star_copy,
                      progress: 0.72,
                      onTap: () => context.go('/student/ai-prep'),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: CatalystSpacing.s20),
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
