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
import '../../shared/presentation/notifications_screen.dart';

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
    final collegeProfile = ref.watch(collegeProfileProvider).value;
    final pendingSync = ref.watch(pendingOfflineCountProvider).value ?? 0;

    final destinations = [
      CatalystNavDestination(
        label: l10n.todayNav,
        icon: LucideIcons.calendarCheck,
        route: '/faculty',
        group: 'Dashboard',
        groupIcon: LucideIcons.layoutDashboard,
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Announcements',
        icon: LucideIcons.megaphone,
        route: '/faculty/notices',
        group: 'Dashboard',
        groupIcon: LucideIcons.layoutDashboard,
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'Mark Attendance',
        icon: LucideIcons.userCheck,
        route: '/faculty/attendance',
        group: 'Attendance & Timetable',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Attendance History',
        icon: LucideIcons.history,
        route: '/faculty/attendance-history',
        group: 'Attendance & Timetable',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Timetable & Sections',
        icon: LucideIcons.calendarDays,
        route: '/faculty/teaching',
        group: 'Attendance & Timetable',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Leave & Approvals',
        icon: LucideIcons.calendarOff,
        route: '/faculty/leaves',
        group: 'Attendance & Timetable',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Assignments',
        icon: LucideIcons.clipboardList,
        route: '/faculty/assignments',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Study Materials',
        icon: LucideIcons.folderOpen,
        route: '/faculty/materials',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Syllabus Tracker',
        icon: LucideIcons.bookOpenCheck,
        route: '/faculty/syllabus',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Course Registrations',
        icon: LucideIcons.listChecks,
        route: '/faculty/courses',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Mentor Groups',
        icon: LucideIcons.heartHandshake,
        route: '/faculty/mentees',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Marks Entry',
        icon: LucideIcons.fileSpreadsheet,
        route: '/faculty/exams',
        group: 'Exams & Results',
        groupIcon: LucideIcons.clipboardCheck,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Question Bank & Papers',
        icon: LucideIcons.fileText,
        route: '/faculty/question-bank',
        group: 'Exams & Results',
        groupIcon: LucideIcons.clipboardCheck,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Model Papers',
        icon: LucideIcons.files,
        route: '/faculty/model-papers',
        group: 'Exams & Results',
        groupIcon: LucideIcons.clipboardCheck,
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Seating & Invigilation',
        icon: LucideIcons.layoutGrid,
        route: '/faculty/services',
        group: 'Exams & Results',
        groupIcon: LucideIcons.clipboardCheck,
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Quizzes',
        icon: LucideIcons.zap,
        route: '/faculty/quizzes',
        group: 'Quizzes & OMR',
        groupIcon: LucideIcons.scanLine,
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'OMR Scanner',
        icon: LucideIcons.scanBarcode,
        route: '/faculty/omr',
        group: 'Quizzes & OMR',
        groupIcon: LucideIcons.scanLine,
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Instant OMR Result',
        icon: LucideIcons.sparkles,
        route: '/faculty/omr/instant',
        group: 'Quizzes & OMR',
        groupIcon: LucideIcons.scanLine,
        accentColor: ShadcnColors.pink,
      ),
      const CatalystNavDestination(
        label: 'Hostel & Mess',
        icon: LucideIcons.utensils,
        route: '/faculty/hostel',
        group: 'Hostel',
        groupIcon: LucideIcons.bedDouble,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Hostel Gate Passes',
        icon: LucideIcons.qrCode,
        route: '/faculty/campus',
        group: 'Hostel',
        groupIcon: LucideIcons.bedDouble,
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'Hostel Feedback',
        icon: LucideIcons.messageSquare,
        route: '/faculty/hostel-feedback',
        group: 'Hostel',
        groupIcon: LucideIcons.bedDouble,
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Live Bus Routes',
        icon: LucideIcons.busFront,
        route: '/faculty/transport',
        group: 'Campus & Transport',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Library Catalog',
        icon: LucideIcons.bookCopy,
        route: '/faculty/library',
        group: 'Campus & Transport',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Clubs & Events',
        icon: LucideIcons.calendarHeart,
        route: '/faculty/clubs',
        group: 'Campus & Transport',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Feedback Surveys',
        icon: LucideIcons.clipboardType,
        route: '/faculty/surveys',
        group: 'Support & Settings',
        groupIcon: LucideIcons.lifeBuoy,
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Grievance Helpdesk',
        icon: LucideIcons.headphones,
        route: '/faculty/helpdesk',
        group: 'Support & Settings',
        groupIcon: LucideIcons.lifeBuoy,
        accentColor: ShadcnColors.orange,
      ),
      CatalystNavDestination(
        label: l10n.settingsNav,
        icon: LucideIcons.settings,
        route: '/faculty/settings',
        group: 'Support & Settings',
        groupIcon: LucideIcons.lifeBuoy,
        accentColor: ShadcnColors.slate,
      ),
    ];

    final pathOnly = Uri.tryParse(location)?.path ?? location;
    var safeIdx = destinations.indexWhere((d) => d.route == pathOnly);
    if (safeIdx < 0) safeIdx = 0;

    return CatalystAdaptiveShell(
      title: destinations[safeIdx].label,
      subtitle:
          '${destinations[safeIdx].group ?? 'Teaching'} • ${collegeProfile?['name'] ?? 'Faculty Portal'}',
      brandTitle: CatalystAdaptiveShell.formatBrandTitle(collegeProfile),
      brandTooltip: collegeProfile?['name']?.toString(),
      destinations: destinations,
      selectedIndex: safeIdx,
      onSelectIndex: (index) => context.go(destinations[index].route),
      userName: boot?.fullName ?? 'Faculty Member',
      userRoleLabel: collegeProfile?['code'] != null
          ? '${collegeProfile!['code'].toString().toUpperCase()} • Faculty'
          : 'Faculty Member',
      isOffline: pendingSync > 0,
      onSignOut: () => ref.read(bootControllerProvider.notifier).signOut(),
      unreadNotificationCount: unread,
      onOpenNotifications: () => openNotificationsSidePanel(
        context,
        ref,
        onOpenFullInbox: () => context.push('/notifications'),
      ),
      onOpenSettings: () => context.go('/faculty/settings'),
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
  List<Map<String, dynamic>> _weekSlots = [];
  List<Map<String, dynamic>> _todaySlots = [];
  bool _loadingSlots = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadTodaySchedule();
  }

  Future<void> _loadTodaySchedule() async {
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null || collegeId.isEmpty) {
      if (mounted) setState(() => _loadingSlots = false);
      return;
    }
    setState(() {
      _loadingSlots = true;
      _loadError = null;
    });
    try {
      final attRepo = ref.read(attendanceRepositoryProvider);
      final facId = await attRepo.fetchFacultyIdForCurrentUser();
      final all = await attRepo.fetchTimetables(collegeId);
      final dow = DateTime.now().weekday;
      final mine = facId == null
          ? <Map<String, dynamic>>[]
          : all.where((row) => row['faculty_id'] == facId).toList();
      final todayMine = mine.where((row) => row['day_of_week'] == dow).toList();
      if (mounted) {
        setState(() {
          _weekSlots = mine;
          _todaySlots = todayMine;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loadError = '$e');
    }
    if (mounted) setState(() => _loadingSlots = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final boot = ref.watch(bootControllerProvider).value;
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final pendingSync = ref.watch(pendingOfflineCountProvider).value ?? 0;
    final stats = summaryAsync.value ?? <String, dynamic>{};
    final gradients = [
      ShadcnColors.purpleGradient,
      ShadcnColors.blueGradient,
      ShadcnColors.amberGradient,
      ShadcnColors.pinkGradient,
      ShadcnColors.emeraldGradient,
      ShadcnColors.cyanGradient,
    ];

    final todayCount =
        (stats['today_periods'] as num?)?.toInt() ?? _todaySlots.length;
    final takenToday = (stats['sessions_taken_today'] as num?)?.toInt() ?? 0;
    final assignedSubjects =
        (stats['assigned_subjects'] as num?)?.toInt() ?? 0;
    final pendingLeaves =
        (stats['pending_student_leaves'] as num?)?.toInt() ?? 0;
    final draftMarks = (stats['draft_marks'] as num?)?.toInt() ?? 0;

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
                    'Welcome, ${boot?.fullName ?? 'Faculty'}',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Today\'s classes, attendance capture, LMS & OMR grading desk',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  CleanButton(
                    label: 'Instant OMR Result',
                    variant: CleanButtonVariant.outline,
                    size: CleanButtonSize.compact,
                    icon: Iconsax.flash_1_copy,
                    onPressed: () => context.go('/faculty/omr/instant'),
                  ),
                  CleanButton(
                    label: 'Take Attendance',
                    size: CleanButtonSize.compact,
                    icon: Iconsax.user_tick_copy,
                    onPressed: () => context.go('/faculty/attendance'),
                  ),
                  CleanButton(
                    label: 'Refresh',
                    variant: CleanButtonVariant.ghost,
                    size: CleanButtonSize.compact,
                    icon: Iconsax.global_refresh_copy,
                    onPressed: () {
                      ref.invalidate(dashboardSummaryProvider);
                      _loadTodaySchedule();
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
                  _loadTodaySchedule();
                },
              ),
            ),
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
                      value: '$todayCount',
                      label: 'Today\'s Periods',
                      trendText: '$takenToday marked',
                      trendPositive: takenToday > 0,
                      comparisonText: 'scheduled today',
                      onTap: () => context.go('/faculty/attendance'),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: KpiMetricCard(
                      icon: Iconsax.book_1_copy,
                      value: '$assignedSubjects',
                      label: 'Assigned Subjects',
                      trendText: '${_weekSlots.length} weekly',
                      comparisonText: 'active slots',
                      onTap: () => context.go('/faculty/teaching'),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: KpiMetricCard(
                      icon: Iconsax.clipboard_tick_copy,
                      value: '$draftMarks',
                      label: 'Marks & OMR Queue',
                      trendText: draftMarks > 0 ? '$draftMarks draft' : 'Up to date',
                      trendPositive: draftMarks == 0,
                      comparisonText: 'papers',
                      onTap: () => context.go('/faculty/exams'),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: KpiMetricCard(
                      icon: Iconsax.sms_notification_copy,
                      value: '$pendingLeaves',
                      label: 'Leaves & Sync',
                      trendText: pendingSync > 0 ? '$pendingSync queued' : 'Synced',
                      trendPositive: pendingSync == 0,
                      comparisonText: 'offline queue',
                      onTap: () => context.go('/faculty/leaves'),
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
                      title: 'Today Attendance Ready',
                      accentColor: ShadcnColors.emerald,
                      footerLabel:
                          '${_todaySlots.length} classes scheduled today',
                      actionLabel: 'Mark',
                      onAction: () => context.go('/faculty/attendance'),
                      items: [
                        for (var i = 0; i < _todaySlots.take(3).length; i++)
                          _attendanceItem(_todaySlots[i], gradients[i % 4].last),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: CatalystPipelineCard(
                      title: 'Assessment Tools',
                      accentColor: ShadcnColors.indigo,
                      footerLabel: 'Marks, OMR scanner & quizzes',
                      actionLabel: 'Open',
                      onAction: () => context.go('/faculty/exams'),
                      items: [
                        CatalystPipelineItem(
                          badgeCode: 'MK',
                          badgeColor: ShadcnColors.indigo,
                          title: 'Marks Entry & Submit',
                          trailingText: '$draftMarks draft',
                          onTap: () => context.go('/faculty/exams'),
                        ),
                        CatalystPipelineItem(
                          badgeCode: 'IN',
                          badgeColor: ShadcnColors.pink,
                          title: 'Instant OMR Result',
                          completed: true,
                          onTap: () => context.go('/faculty/omr/instant'),
                        ),
                        CatalystPipelineItem(
                          badgeCode: 'OM',
                          badgeColor: ShadcnColors.violet,
                          title: 'OMR Scanner & Review',
                          completed: true,
                          onTap: () => context.go('/faculty/omr'),
                        ),
                        CatalystPipelineItem(
                          badgeCode: 'QZ',
                          badgeColor: ShadcnColors.orange,
                          title: 'Live Quizzes & Bank',
                          completed: true,
                          onTap: () => context.go('/faculty/quizzes'),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: CatalystPipelineCard(
                      title: 'LMS & Teaching',
                      accentColor: ShadcnColors.blue,
                      footerLabel: 'Assignments, materials & syllabus',
                      actionLabel: 'Manage',
                      onAction: () => context.go('/faculty/assignments'),
                      items: [
                        CatalystPipelineItem(
                          badgeCode: 'AS',
                          badgeColor: ShadcnColors.blue,
                          title: 'Assignments & Grading',
                          completed: true,
                          onTap: () => context.go('/faculty/assignments'),
                        ),
                        CatalystPipelineItem(
                          badgeCode: 'SM',
                          badgeColor: ShadcnColors.cyan,
                          title: 'Study Materials Upload',
                          completed: true,
                          onTap: () => context.go('/faculty/materials'),
                        ),
                        CatalystPipelineItem(
                          badgeCode: 'SY',
                          badgeColor: ShadcnColors.emerald,
                          title: 'Syllabus Unit Progress',
                          completed: true,
                          onTap: () => context.go('/faculty/syllabus'),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: CatalystPipelineCard(
                      title: 'Student Care & Support',
                      accentColor: ShadcnColors.rose,
                      footerLabel: 'Mentoring, leaves & seating',
                      actionLabel: 'View',
                      onAction: () => context.go('/faculty/mentees'),
                      items: [
                        CatalystPipelineItem(
                          badgeCode: 'MN',
                          badgeColor: ShadcnColors.rose,
                          title: 'Mentor Groups & Notes',
                          completed: true,
                          onTap: () => context.go('/faculty/mentees'),
                        ),
                        CatalystPipelineItem(
                          badgeCode: 'LV',
                          badgeColor: ShadcnColors.amber,
                          title: 'Student Leave Requests',
                          trailingText: '$pendingLeaves',
                          onTap: () => context.go('/faculty/leaves'),
                        ),
                        CatalystPipelineItem(
                          badgeCode: 'IN',
                          badgeColor: ShadcnColors.violet,
                          title: 'Seating & Invigilation',
                          completed: true,
                          onTap: () => context.go('/faculty/services'),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: CatalystSpacing.s20),
          if (_loadingSlots)
            const CatalystLoadingState(message: 'Loading weekly teaching desk...')
          else
            CatalystWeeklySchedule(
              title: 'My Weekly Teaching Schedule',
              emptyTitle: 'No scheduled periods mapped yet',
              emptyMessage:
                  'Ask your College Admin to assign teaching slots, or take ad-hoc attendance directly.',
              emptyActionLabel: 'Take Ad-hoc Attendance',
              onEmptyAction: () => context.go('/faculty/attendance'),
              blocks: [
                for (var idx = 0; idx < _weekSlots.length; idx++)
                  _facultyBlock(
                    _weekSlots[idx],
                    gradients[idx % gradients.length],
                  ),
              ],
            ),
          const SizedBox(height: CatalystSpacing.s12),
          Text(
            'Tap any class block above to open Attendance Marking directly for that section and subject.',
            style: TextStyle(fontSize: 12, color: c.textMuted),
          ),
        ],
      ),
    );
  }

  CatalystPipelineItem _attendanceItem(Map<String, dynamic> slot, Color color) {
    final sub = slot['subjects'] as Map<String, dynamic>?;
    final sec = slot['sections'] as Map<String, dynamic>?;
    final secId = slot['section_id']?.toString() ?? '';
    final subId = slot['subject_id']?.toString() ?? '';
    return CatalystPipelineItem(
      badgeCode: (sub?['code']?.toString() ?? 'CL')
          .padRight(2)
          .substring(0, 2)
          .toUpperCase(),
      badgeColor: color,
      title: '${sub?['name'] ?? 'Class'} (Sec ${sec?['name'] ?? '-'})',
      trailingText: 'Take',
      onTap: () => context.go(
        '/faculty/attendance?sectionId=$secId&subjectId=$subId',
      ),
    );
  }

  CatalystScheduleBlock _facultyBlock(
    Map<String, dynamic> row,
    List<Color> gradient,
  ) {
    final period = row['timetable_slots'] as Map<String, dynamic>?;
    final sub = row['subjects'] as Map<String, dynamic>?;
    final sec = row['sections'] as Map<String, dynamic>?;
    final secId = row['section_id']?.toString() ?? '';
    final subId = row['subject_id']?.toString() ?? '';
    return CatalystScheduleBlock(
      title: '${sub?['code'] ?? ''} ${sub?['name'] ?? 'Period'}'.trim(),
      subtitle:
          'Sec ${sec?['name'] ?? '-'} • Rm ${row['rooms']?['name'] ?? '-'}',
      dayOfWeek: (row['day_of_week'] as num?)?.toInt() ?? 1,
      startTime: period?['start_time']?.toString() ?? '09:00',
      endTime: period?['end_time']?.toString() ?? '10:00',
      tag: (sub?['code']?.toString() ?? 'FA').toUpperCase(),
      gradient: gradient,
      badgeCount: sec?['name']?.toString(),
      onTap: () => context.go(
        '/faculty/attendance?sectionId=$secId&subjectId=$subId',
      ),
    );
  }
}
