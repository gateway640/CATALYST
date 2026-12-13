import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/offline/local_database.dart';
import '../../../core/ui/catalyst_ui.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../attendance/data/attendance_repository.dart';
import '../../auth/presentation/auth_controller.dart';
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
        icon: LucideIcons.house,
        route: '/student',
        group: 'Home & Schedule',
        accentColor: ShadcnColors.blue,
      ),
      CatalystNavDestination(
        label: 'Attendance & What-If',
        icon: LucideIcons.calendarCheck,
        route: '/student/attendance',
        group: 'Home & Schedule',
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Weekly Timetable',
        icon: LucideIcons.calendarClock,
        route: '/student/timetable',
        group: 'Home & Schedule',
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Results & Report Cards',
        icon: LucideIcons.award,
        route: '/student/academics',
        group: 'Exams & AI Prep',
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Schedule & Hall Ticket',
        icon: LucideIcons.ticket,
        route: '/student/hall-ticket',
        group: 'Exams & AI Prep',
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Model Papers',
        icon: LucideIcons.fileText,
        route: '/student/model-papers',
        group: 'Exams & AI Prep',
        accentColor: ShadcnColors.cyan,
      ),
      if (boot?.quizzesEnabled ?? true)
        const CatalystNavDestination(
          label: 'Quizzes',
          icon: LucideIcons.zap,
          route: '/student/quizzes',
          group: 'Exams & AI Prep',
          accentColor: ShadcnColors.orange,
        ),
      if (boot?.aiEnabled ?? true)
        CatalystNavDestination(
          label: l10n.aiPrepNav,
          icon: LucideIcons.sparkles,
          route: '/student/ai-prep',
          group: 'Exams & AI Prep',
          accentColor: ShadcnColors.violet,
        ),
      const CatalystNavDestination(
        label: 'Assignments',
        icon: LucideIcons.fileCheck2,
        route: '/student/lms',
        group: 'LMS & Academics',
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Study Materials',
        icon: LucideIcons.folderOpen,
        route: '/student/materials',
        group: 'LMS & Academics',
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Syllabus Tracker',
        icon: LucideIcons.listChecks,
        route: '/student/syllabus',
        group: 'LMS & Academics',
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Course Registration',
        icon: LucideIcons.bookMarked,
        route: '/student/courses',
        group: 'LMS & Academics',
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'My Mentor',
        icon: LucideIcons.heartHandshake,
        route: '/student/mentor',
        group: 'LMS & Academics',
        accentColor: ShadcnColors.rose,
      ),
      if (boot?.hostelEnabled ?? true) ...[
        const CatalystNavDestination(
          label: 'Hostel & Mess Menu',
          icon: LucideIcons.bedDouble,
          route: '/student/hostel',
          group: 'Hostel, Bus & Campus',
          accentColor: ShadcnColors.amber,
        ),
        const CatalystNavDestination(
          label: 'Hostel Gate Pass',
          icon: LucideIcons.qrCode,
          route: '/student/gate-pass',
          group: 'Hostel, Bus & Campus',
          accentColor: ShadcnColors.orange,
        ),
        const CatalystNavDestination(
          label: 'Hostel Feedback',
          icon: LucideIcons.messageSquare,
          route: '/student/hostel-feedback',
          group: 'Hostel, Bus & Campus',
          accentColor: ShadcnColors.rose,
        ),
      ],
      if (boot?.transportEnabled ?? true)
        const CatalystNavDestination(
          label: 'Live Bus Tracking',
          icon: LucideIcons.bus,
          route: '/student/transport',
          group: 'Hostel, Bus & Campus',
          accentColor: ShadcnColors.cyan,
        ),
      if (boot?.libraryEnabled ?? true)
        const CatalystNavDestination(
          label: 'Library & Borrowed',
          icon: LucideIcons.library,
          route: '/student/library',
          group: 'Hostel, Bus & Campus',
          accentColor: ShadcnColors.indigo,
        ),
      const CatalystNavDestination(
        label: 'Clubs & Events',
        icon: LucideIcons.sparkles,
        route: '/student/clubs',
        group: 'Hostel, Bus & Campus',
        accentColor: ShadcnColors.violet,
      ),
      if (boot?.placementsEnabled ?? true)
        const CatalystNavDestination(
          label: 'Placement Drives',
          icon: LucideIcons.briefcase,
          route: '/student/campus-life',
          group: 'Hostel, Bus & Campus',
          accentColor: ShadcnColors.emerald,
        ),
      const CatalystNavDestination(
        label: 'Scholarships',
        icon: LucideIcons.badgeDollarSign,
        route: '/student/scholarships',
        group: 'Hostel, Bus & Campus',
        accentColor: ShadcnColors.emerald,
      ),
      if (boot?.feesEnabled ?? true)
        const CatalystNavDestination(
          label: 'Fees & Online Pay',
          icon: LucideIcons.indianRupee,
          route: '/student/operations',
          group: 'Fees, Certs & Services',
          accentColor: ShadcnColors.teal,
        ),
      if (boot?.certificatesEnabled ?? true)
        const CatalystNavDestination(
          label: 'Certificates',
          icon: LucideIcons.shieldCheck,
          route: '/student/certificates',
          group: 'Fees, Certs & Services',
          accentColor: ShadcnColors.amber,
        ),
      const CatalystNavDestination(
        label: 'Document Requests',
        icon: LucideIcons.fileBadge,
        route: '/student/documents-req',
        group: 'Fees, Certs & Services',
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Surveys & Feedback',
        icon: LucideIcons.messageSquareHeart,
        route: '/student/surveys',
        group: 'Fees, Certs & Services',
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Grievance Helpdesk',
        icon: LucideIcons.lifeBuoy,
        route: '/student/helpdesk',
        group: 'Fees, Certs & Services',
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'Seating & Backlogs',
        icon: LucideIcons.grid2x2,
        route: '/student/seating',
        group: 'Fees, Certs & Services',
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Leave Requests',
        icon: LucideIcons.calendarOff,
        route: '/student/leave',
        group: 'Fees, Certs & Services',
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Announcements',
        icon: LucideIcons.megaphone,
        route: '/student/more',
        group: 'Fees, Certs & Services',
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'My Profile & Docs',
        icon: LucideIcons.user,
        route: '/student/profile',
        group: 'Profile',
        accentColor: ShadcnColors.blue,
      ),
      CatalystNavDestination(
        label: l10n.settingsNav,
        icon: LucideIcons.settings,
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
  List<Map<String, dynamic>> _todayClasses = [];

  @override
  void initState() {
    super.initState();
    _loadToday();
  }

  Future<void> _loadToday() async {
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;
    try {
      final rows =
          await ref.read(attendanceRepositoryProvider).fetchTimetables(collegeId);
      final dow = DateTime.now().weekday;
      if (mounted) {
        setState(() {
          _todayClasses =
              rows.where((r) => r['day_of_week'] == dow).take(6).toList();
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final boot = ref.watch(bootControllerProvider).value;
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final profile = ref.watch(collegeProfileProvider).value;
    final threshold =
        (profile?['attendance_threshold_pct'] as num?)?.toDouble() ?? 75.0;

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
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text(
                    '${profile?['name'] ?? 'Campus Portal'}  |  Academic & Assessment Hub',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              CatalystButton(
                label: 'Refresh',
                variant: CatalystButtonVariant.ghost,
                icon: LucideIcons.refreshCw,
                onPressed: () {
                  ref.invalidate(dashboardSummaryProvider);
                  _loadToday();
                },
              ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s20),
          summaryAsync.when(
            loading: () =>
                const CatalystLoadingState(message: 'Loading your summary...'),
            error: (e, _) => CatalystErrorState(
              message: e.toString(),
              onRetry: () => ref.invalidate(dashboardSummaryProvider),
            ),
            data: (stats) {
              final attPct =
                  (stats['attendance_pct'] as num?)?.toDouble() ?? 100.0;
              final shortageCount =
                  (stats['shortage_subjects'] as num?)?.toInt() ?? 0;
              final pendingFees =
                  (stats['pending_fee_amount'] as num?)?.toDouble() ?? 0.0;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (shortageCount > 0 || attPct < threshold) ...[
                    CatalystCard(
                      padding: const EdgeInsets.all(CatalystSpacing.s16),
                      child: Row(
                        children: [
                          Icon(LucideIcons.triangleAlert,
                              size: 20, color: c.danger),
                          const SizedBox(width: CatalystSpacing.s12),
                          Expanded(
                            child: Text(
                              'Attendance Shortage Warning: $shortageCount subject(s) below ${threshold.toStringAsFixed(0)}% threshold (overall ${attPct.toStringAsFixed(1)}%). Open Attendance & What-If to plan recovery.',
                              style: TextStyle(
                                  color: c.danger,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                          const SizedBox(width: CatalystSpacing.s8),
                          CatalystButton(
                            label: 'Check What-If',
                            variant: CatalystButtonVariant.secondary,
                            size: CatalystButtonSize.compact,
                            onPressed: () => context.go('/student/attendance'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: CatalystSpacing.s16),
                  ],
                  Wrap(
                    spacing: CatalystSpacing.s16,
                    runSpacing: CatalystSpacing.s16,
                    children: [
                      SizedBox(
                        width: 240,
                        child: CatalystStatMetric(
                          label: 'Overall Attendance',
                          value: '${attPct.toStringAsFixed(1)}%',
                          comparison: attPct < threshold
                              ? 'Below ${threshold.toStringAsFixed(0)}% threshold'
                              : 'Meets ${threshold.toStringAsFixed(0)}% requirement',
                          comparisonColor:
                              attPct < threshold ? c.danger : c.success,
                          icon: LucideIcons.calendarCheck,
                          accentColor: attPct < threshold
                              ? ShadcnColors.rose
                              : ShadcnColors.emerald,
                        ),
                      ),
                      SizedBox(
                        width: 240,
                        child: CatalystStatMetric(
                          label: 'Published Results',
                          value: '${stats['published_results'] ?? 0}',
                          comparison:
                              'Latest SGPA: ${stats['latest_sgpa'] ?? '-'}',
                          icon: LucideIcons.award,
                          accentColor: ShadcnColors.indigo,
                        ),
                      ),
                      SizedBox(
                        width: 240,
                        child: CatalystStatMetric(
                          label: 'Fee Balance Due',
                          value: pendingFees.toStringAsFixed(0),
                          comparison:
                              pendingFees > 0 ? 'Payment due' : 'No dues',
                          comparisonColor:
                              pendingFees > 0 ? c.warning : c.success,
                          icon: LucideIcons.indianRupee,
                          accentColor: pendingFees > 0
                              ? ShadcnColors.amber
                              : ShadcnColors.teal,
                        ),
                      ),
                      SizedBox(
                        width: 240,
                        child: CatalystStatMetric(
                          label: 'Announcements',
                          value: '${stats['unread_notifications'] ?? 0}',
                          comparison: 'Unread alerts',
                          icon: LucideIcons.megaphone,
                          accentColor: ShadcnColors.orange,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: CatalystSpacing.s24),
          CatalystCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Today\'s Timetable',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: CatalystSpacing.s12),
                if (_todayClasses.isEmpty)
                  const Text('No scheduled classes recorded for today.')
                else
                  ..._todayClasses.map((row) {
                    final slot =
                        row['timetable_slots'] as Map<String, dynamic>?;
                    final sub = row['subjects'] as Map<String, dynamic>?;
                    return Padding(
                      padding:
                          const EdgeInsets.only(bottom: CatalystSpacing.s8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${slot?['start_time'] ?? ''}  —  ${sub?['code'] ?? ''} ${sub?['name'] ?? ''}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          CatalystBadge(
                              label: 'Room ${row['rooms']?['name'] ?? '-'}'),
                        ],
                      ),
                    );
                  }),
                const SizedBox(height: CatalystSpacing.s16),
                Wrap(
                  spacing: CatalystSpacing.s12,
                  runSpacing: CatalystSpacing.s8,
                  children: [
                    CatalystButton(
                      label: 'Attendance & What-If',
                      icon: LucideIcons.calendarCheck,
                      onPressed: () => context.go('/student/attendance'),
                    ),
                    CatalystButton(
                      label: 'Results, Quizzes & Papers',
                      variant: CatalystButtonVariant.secondary,
                      icon: LucideIcons.graduationCap,
                      onPressed: () => context.go('/student/academics'),
                    ),
                    CatalystButton(
                      label: 'AI Exam Prep',
                      variant: CatalystButtonVariant.secondary,
                      icon: LucideIcons.sparkles,
                      onPressed: () => context.go('/student/ai-prep'),
                    ),
                    CatalystButton(
                      label: 'Pay Fees & Certs',
                      variant: CatalystButtonVariant.secondary,
                      icon: LucideIcons.creditCard,
                      onPressed: () => context.go('/student/operations'),
                    ),
                    CatalystButton(
                      label: 'Live Bus Tracking',
                      variant: CatalystButtonVariant.secondary,
                      icon: LucideIcons.bus,
                      onPressed: () => context.go('/student/transport'),
                    ),
                    CatalystButton(
                      label: 'Hostel & Gate Pass',
                      variant: CatalystButtonVariant.secondary,
                      icon: LucideIcons.bedDouble,
                      onPressed: () => context.go('/student/hostel'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
