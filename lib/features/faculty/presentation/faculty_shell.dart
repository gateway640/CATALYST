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

class FacultyShell extends ConsumerWidget {
  const FacultyShell({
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
        label: l10n.todayNav,
        icon: LucideIcons.calendarCheck,
        route: '/faculty',
        group: 'Daily Teaching',
        accentColor: ShadcnColors.blue,
      ),
      CatalystNavDestination(
        label: 'Mark Attendance',
        icon: LucideIcons.userCheck,
        route: '/faculty/attendance',
        group: 'Daily Teaching',
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Attendance History',
        icon: LucideIcons.history,
        route: '/faculty/attendance-history',
        group: 'Daily Teaching',
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Timetable & Sections',
        icon: LucideIcons.calendarClock,
        route: '/faculty/teaching',
        group: 'Daily Teaching',
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Assignments',
        icon: LucideIcons.fileCheck2,
        route: '/faculty/assignments',
        group: 'LMS & Mentoring',
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Study Materials',
        icon: LucideIcons.folderOpen,
        route: '/faculty/materials',
        group: 'LMS & Mentoring',
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Syllabus Tracker',
        icon: LucideIcons.listChecks,
        route: '/faculty/syllabus',
        group: 'LMS & Mentoring',
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Course Registrations',
        icon: LucideIcons.bookMarked,
        route: '/faculty/courses',
        group: 'LMS & Mentoring',
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Mentor Groups',
        icon: LucideIcons.heartHandshake,
        route: '/faculty/mentees',
        group: 'LMS & Mentoring',
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Marks Entry',
        icon: LucideIcons.clipboardCheck,
        route: '/faculty/exams',
        group: 'Exams, OMR & Quizzes',
        accentColor: ShadcnColors.indigo,
      ),
      if (boot?.omrEnabled ?? true)
        const CatalystNavDestination(
          label: 'OMR Scanner',
          icon: LucideIcons.scanLine,
          route: '/faculty/omr',
          group: 'Exams, OMR & Quizzes',
          accentColor: ShadcnColors.violet,
        ),
      const CatalystNavDestination(
        label: 'Question Bank & Papers',
        icon: LucideIcons.fileSpreadsheet,
        route: '/faculty/question-bank',
        group: 'Exams, OMR & Quizzes',
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Model Papers',
        icon: LucideIcons.files,
        route: '/faculty/model-papers',
        group: 'Exams, OMR & Quizzes',
        accentColor: ShadcnColors.teal,
      ),
      if (boot?.quizzesEnabled ?? true)
        const CatalystNavDestination(
          label: 'Quizzes',
          icon: LucideIcons.zap,
          route: '/faculty/quizzes',
          group: 'Exams, OMR & Quizzes',
          accentColor: ShadcnColors.orange,
        ),
      const CatalystNavDestination(
        label: 'Announcements',
        icon: LucideIcons.megaphone,
        route: '/faculty/notices',
        group: 'Campus & Support',
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'Leave & Approvals',
        icon: LucideIcons.calendarOff,
        route: '/faculty/leaves',
        group: 'Campus & Support',
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Feedback Surveys',
        icon: LucideIcons.messageSquareHeart,
        route: '/faculty/surveys',
        group: 'Campus & Support',
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Grievance Helpdesk',
        icon: LucideIcons.lifeBuoy,
        route: '/faculty/helpdesk',
        group: 'Campus & Support',
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'Seating & Invigilation',
        icon: LucideIcons.grid2x2,
        route: '/faculty/services',
        group: 'Campus & Support',
        accentColor: ShadcnColors.violet,
      ),
      if (boot?.hostelEnabled ?? true)
        const CatalystNavDestination(
          label: 'Hostel & Gate Passes',
          icon: LucideIcons.bedDouble,
          route: '/faculty/campus',
          group: 'Campus & Support',
          accentColor: ShadcnColors.amber,
        ),
      if (boot?.transportEnabled ?? true)
        const CatalystNavDestination(
          label: 'Live Bus Routes',
          icon: LucideIcons.bus,
          route: '/faculty/transport',
          group: 'Campus & Support',
          accentColor: ShadcnColors.cyan,
        ),
      if (boot?.libraryEnabled ?? true)
        const CatalystNavDestination(
          label: 'Library Catalog',
          icon: LucideIcons.library,
          route: '/faculty/library',
          group: 'Campus & Support',
          accentColor: ShadcnColors.indigo,
        ),
      const CatalystNavDestination(
        label: 'Clubs & Events',
        icon: LucideIcons.sparkles,
        route: '/faculty/clubs',
        group: 'Campus & Support',
        accentColor: ShadcnColors.violet,
      ),
      CatalystNavDestination(
        label: l10n.settingsNav,
        icon: LucideIcons.settings,
        route: '/faculty/settings',
        group: 'Campus & Support',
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
      userName: boot?.fullName ?? 'Faculty Member',
      userRoleLabel: 'faculty',
      isOffline: pendingSync > 0,
      onSignOut: () => ref.read(bootControllerProvider.notifier).signOut(),
      unreadNotificationCount: unread,
      onOpenNotifications: () => context.push('/notifications'),
      pendingSyncCount: pendingSync,
      onSyncOffline: () async {
        final synced = await ref
            .read(attendanceRepositoryProvider)
            .processOfflineSyncQueue();
        ref.invalidate(pendingOfflineCountProvider);
        if (context.mounted) {
          CatalystToast.show(
            context,
            synced > 0
                ? 'Synced $synced offline attendance record(s).'
                : 'No pending offline records synced.',
            tone: synced > 0
                ? CatalystToastTone.success
                : CatalystToastTone.info,
          );
        }
      },
      body: child,
    );
  }
}

class FacultyDashboardScreen extends ConsumerStatefulWidget {
  const FacultyDashboardScreen({super.key});

  @override
  ConsumerState<FacultyDashboardScreen> createState() =>
      _FacultyDashboardScreenState();
}

class _FacultyDashboardScreenState
    extends ConsumerState<FacultyDashboardScreen> {
  List<Map<String, dynamic>> _todaySlots = [];
  bool _loadingSlots = true;

  @override
  void initState() {
    super.initState();
    _loadTodaySchedule();
  }

  Future<void> _loadTodaySchedule() async {
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) {
      if (mounted) setState(() => _loadingSlots = false);
      return;
    }
    try {
      final attRepo = ref.read(attendanceRepositoryProvider);
      final facId = await attRepo.fetchFacultyIdForCurrentUser();
      final all = await attRepo.fetchTimetables(collegeId);
      final dow = DateTime.now().weekday;
      final mine = all
          .where((row) =>
              (facId == null || row['faculty_id'] == facId) &&
              row['day_of_week'] == dow)
          .toList();
      if (mounted) setState(() => _todaySlots = mine);
    } catch (_) {}
    if (mounted) setState(() => _loadingSlots = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final pendingSync = ref.watch(pendingOfflineCountProvider).value ?? 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: CatalystSpacing.s12,
            runSpacing: CatalystSpacing.s12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Faculty Today Desk',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text(
                    'Today\'s periods, rapid attendance capture, marks & OMR scanning.',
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
                  _loadTodaySchedule();
                },
              ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s20),
          summaryAsync.when(
            loading: () =>
                const CatalystLoadingState(message: 'Loading summary...'),
            error: (e, _) => CatalystErrorState(
              message: e.toString(),
              onRetry: () => ref.invalidate(dashboardSummaryProvider),
            ),
            data: (stats) => Wrap(
              spacing: CatalystSpacing.s16,
              runSpacing: CatalystSpacing.s16,
              children: [
                SizedBox(
                  width: 240,
                  child: CatalystStatMetric(
                    label: 'Today\'s Periods',
                    value: '${stats['today_periods'] ?? _todaySlots.length}',
                    comparison:
                        'Taken today: ${stats['sessions_taken_today'] ?? 0}',
                    icon: LucideIcons.calendarCheck,
                    accentColor: ShadcnColors.blue,
                  ),
                ),
                SizedBox(
                  width: 240,
                  child: CatalystStatMetric(
                    label: 'Assigned Subjects',
                    value: '${stats['assigned_subjects'] ?? 0}',
                    comparison:
                        'Pending leaves: ${stats['pending_student_leaves'] ?? 0}',
                    icon: LucideIcons.bookOpen,
                    accentColor: ShadcnColors.indigo,
                  ),
                ),
                SizedBox(
                  width: 240,
                  child: CatalystStatMetric(
                    label: 'Draft Marks Papers',
                    value: '${stats['draft_marks'] ?? 0}',
                    comparison: 'Awaiting submission',
                    icon: LucideIcons.clipboardCheck,
                    accentColor: ShadcnColors.violet,
                  ),
                ),
                SizedBox(
                  width: 240,
                  child: CatalystStatMetric(
                    label: 'Offline Sync Queue',
                    value: '$pendingSync',
                    comparison:
                        pendingSync == 0 ? 'All synced' : 'Pending upload',
                    comparisonColor: pendingSync > 0 ? c.warning : c.success,
                    icon: LucideIcons.cloudUpload,
                    accentColor:
                        pendingSync > 0 ? ShadcnColors.amber : ShadcnColors.emerald,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: CatalystSpacing.s24),
          CatalystCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Today\'s Classes',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: CatalystSpacing.s12),
                if (_loadingSlots)
                  const CatalystLoadingState(message: 'Checking timetable...')
                else if (_todaySlots.isEmpty)
                  const CatalystEmptyState(
                    icon: LucideIcons.calendarCheck,
                    title: 'No timetable periods today',
                    message:
                        'You can still mark ad-hoc attendance for any assigned section.',
                  )
                else
                  ..._todaySlots.map((slot) {
                    final period =
                        slot['timetable_slots'] as Map<String, dynamic>?;
                    final sub = slot['subjects'] as Map<String, dynamic>?;
                    final sec = slot['sections'] as Map<String, dynamic>?;
                    final secId = slot['section_id']?.toString() ?? '';
                    final subId = slot['subject_id']?.toString() ?? '';
                    return Padding(
                      padding:
                          const EdgeInsets.only(bottom: CatalystSpacing.s8),
                      child: CatalystCard(
                        padding: const EdgeInsets.all(CatalystSpacing.s12),
                        child: Wrap(
                          spacing: CatalystSpacing.s12,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${period?['name'] ?? 'Period'} (${period?['start_time'] ?? ''}-${period?['end_time'] ?? ''})',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                Text(
                                  '${sub?['code'] ?? ''} ${sub?['name'] ?? ''}  |  Section ${sec?['name'] ?? ''}  |  Room ${slot['rooms']?['name'] ?? '-'}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                            CatalystButton(
                              label: 'Take Attendance',
                              size: CatalystButtonSize.compact,
                              onPressed: () => context.go(
                                '/faculty/attendance?sectionId=$secId&subjectId=$subId',
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: CatalystSpacing.s16),
                Wrap(
                  spacing: CatalystSpacing.s12,
                  runSpacing: CatalystSpacing.s8,
                  children: [
                    CatalystButton(
                      label: 'Take Attendance',
                      icon: LucideIcons.userCheck,
                      onPressed: () => context.go('/faculty/attendance'),
                    ),
                    CatalystButton(
                      label: 'Marks & OMR Scanner',
                      variant: CatalystButtonVariant.secondary,
                      icon: LucideIcons.scanLine,
                      onPressed: () => context.go('/faculty/exams'),
                    ),
                    CatalystButton(
                      label: 'Question Bank & Quizzes',
                      variant: CatalystButtonVariant.secondary,
                      icon: LucideIcons.bookOpenCheck,
                      onPressed: () => context.go('/faculty/teaching'),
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
