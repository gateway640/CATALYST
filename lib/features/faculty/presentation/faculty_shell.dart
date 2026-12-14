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
import '../../super_admin/domain/visibility_catalog.dart';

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
    final schoolProfile = ref.watch(schoolProfileProvider).value;
    final pendingSync = ref.watch(pendingOfflineCountProvider).value ?? 0;

    final allDestinations = [
      CatalystNavDestination(
        label: l10n.todayNav,
        icon: LucideIcons.calendarCheck,
        route: '/faculty',
        group: 'Dashboard',
        groupIcon: LucideIcons.layoutDashboard,
        accentColor: ShadcnColors.blue,
        primaryMobile: true,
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
        primaryMobile: true,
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
        primaryMobile: true,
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
        primaryMobile: true,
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
          '${destinations[safeIdx].group ?? 'Faculty Workspace'} • ${schoolProfile?['name'] ?? 'Faculty Portal'}',
      brandTitle: brandTitle,
      brandTooltip:
          '${boot?.institutionName ?? 'College'} • ${schoolProfile?['name'] ?? 'School'}',
      destinations: destinations,
      selectedIndex: safeIdx,
      onSelectIndex: (index) => context.go(destinations[index].route),
      userName: boot?.fullName ?? 'Faculty Member',
      userRoleLabel: schCode.isNotEmpty ? '$schCode • Faculty' : 'Faculty Member',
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
      body: currentRouteVisible
          ? child
          : ModuleHiddenGate(
              onGoHome: () => context.go('/faculty'),
            ),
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
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null || schoolId.isEmpty) {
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
      final all = await attRepo.fetchTimetables(schoolId);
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

  void _refreshAll() {
    ref.invalidate(dashboardSummaryProvider);
    ref.invalidate(pendingOfflineCountProvider);
    _loadTodaySchedule();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final pendingSync = ref.watch(pendingOfflineCountProvider).value ?? 0;
    final stats = summaryAsync.value ?? <String, dynamic>{};

    const schedulePalettes = [
      [Color(0xFF2563EB), Color(0xFF2563EB)],
      [Color(0xFF059669), Color(0xFF059669)],
      [Color(0xFF6366F1), Color(0xFF6366F1)],
      [Color(0xFFD97706), Color(0xFFD97706)],
      [Color(0xFF0891B2), Color(0xFF0891B2)],
      [Color(0xFF7C3AED), Color(0xFF7C3AED)],
    ];

    final todayCount =
        (stats['today_periods'] as num?)?.toInt() ?? _todaySlots.length;
    final takenToday = (stats['sessions_taken_today'] as num?)?.toInt() ?? 0;
    final assignedSubjects =
        (stats['assigned_subjects'] as num?)?.toInt() ?? 0;
    final pendingLeaves =
        (stats['pending_student_leaves'] as num?)?.toInt() ?? 0;
    final draftMarks = (stats['draft_marks'] as num?)?.toInt() ?? 0;
    final remainingToday = (todayCount - takenToday).clamp(0, todayCount);

    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final daySlices = [
      for (var d = 1; d <= 6; d++)
        CleanChartSlice(
          label: weekdays[d - 1],
          value: _weekSlots
              .where((r) => (r['day_of_week'] as num?)?.toInt() == d)
              .length
              .toDouble(),
          color: d == DateTime.now().weekday
              ? const Color(0xFF2563EB)
              : const Color(0xFF6366F1),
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
                        label: 'Today: $todayCount periods',
                        tone: CleanStatusTone.blue,
                      ),
                      CleanStatusBadge(
                        label: pendingSync > 0
                            ? '$pendingSync Queued Offline'
                            : 'All Synced',
                        tone: pendingSync > 0
                            ? CleanStatusTone.warning
                            : CleanStatusTone.success,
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
                      label: 'Instant OMR Result',
                      variant: CleanButtonVariant.outline,
                      size: CleanButtonSize.compact,
                      icon: LucideIcons.sparkles,
                      onPressed: () => context.go('/faculty/omr/instant'),
                    ),
                    CleanButton(
                      label: 'Take Attendance',
                      size: CleanButtonSize.compact,
                      icon: LucideIcons.userCheck,
                      onPressed: () => context.go('/faculty/attendance'),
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
                        icon: LucideIcons.bookOpen,
                        accentColor: const Color(0xFF4F46E5),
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
                        icon: LucideIcons.clipboardCheck,
                        accentColor: const Color(0xFF059669),
                        value: '$draftMarks',
                        label: 'Marks & OMR Queue',
                        trendText:
                            draftMarks > 0 ? '$draftMarks draft' : 'Up to date',
                        trendPositive: draftMarks == 0,
                        comparisonText: 'papers',
                        onTap: () => context.go('/faculty/exams'),
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: KpiMetricCard(
                        icon: LucideIcons.inbox,
                        accentColor: const Color(0xFF7C3AED),
                        value: '$pendingLeaves',
                        label: 'Leaves & Sync',
                        trendText:
                            pendingSync > 0 ? '$pendingSync queued' : 'Synced',
                        trendPositive: pendingSync == 0,
                        comparisonText: 'offline queue',
                        onTap: () => context.go('/faculty/leaves'),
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
                        leadingIcon: LucideIcons.barChart3,
                        title: 'Weekly Class Load',
                        subtitle: 'Periods across Monday – Saturday',
                        child: SizedBox(
                          height: 196,
                          child: CleanStepBarChart(
                            height: 170,
                            slices: daySlices,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: cardW,
                      child: CleanCard(
                        padding: const EdgeInsets.all(18),
                        accentColor: const Color(0xFF059669),
                        leadingIcon: LucideIcons.gauge,
                        title: 'Today\'s Attendance Progress',
                        subtitle: 'Sessions marked vs remaining today',
                        child: SizedBox(
                          height: 196,
                          child: CleanSemiGaugeChart(
                            primaryLabel: 'Marked',
                            primaryCount: takenToday,
                            secondaryLabel: 'Remaining',
                            secondaryCount: remainingToday,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: cardW,
                      child: CleanCard(
                        padding: const EdgeInsets.all(18),
                        accentColor: const Color(0xFF4F46E5),
                        leadingIcon: LucideIcons.pieChart,
                        title: 'Assessment & OMR Overview',
                        subtitle: 'Workload & pending faculty items',
                        child: SizedBox(
                          height: 196,
                          child: CleanDonutChart(
                            centerValue: '${assignedSubjects + draftMarks + pendingLeaves}',
                            centerLabel: 'Items',
                            slices: [
                              CleanChartSlice(
                                label: 'Subjects',
                                value: assignedSubjects.toDouble(),
                                color: const Color(0xFF2563EB),
                              ),
                              CleanChartSlice(
                                label: 'Draft Marks',
                                value: draftMarks.toDouble(),
                                color: const Color(0xFFD97706),
                              ),
                              CleanChartSlice(
                                label: 'Leaves',
                                value: pendingLeaves.toDouble(),
                                color: const Color(0xFF10B981),
                              ),
                            ],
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
                final todayCard = CleanCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  title: 'Today\'s Scheduled Classes (${_todaySlots.length})',
                  subtitle: 'Tap any session to open period attendance marking',
                  trailing: CleanButton(
                    label: 'All Attendance',
                    variant: CleanButtonVariant.outline,
                    size: CleanButtonSize.compact,
                    onPressed: () => context.go('/faculty/attendance'),
                  ),
                  child: _loadingSlots
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: ShadSkeleton(height: 140),
                        )
                      : CatalystDataTable<Map<String, dynamic>>(
                          items: _todaySlots,
                          embedded: true,
                          pageSize: 6,
                          emptyTitle: 'No Classes Scheduled Today',
                          emptyMessage:
                              'Use Take Attendance to record an ad-hoc session.',
                          columns: [
                            CatalystColumn<Map<String, dynamic>>(
                              label: 'Subject',
                              cellBuilder: (_, row) {
                                final sub =
                                    row['subjects'] as Map<String, dynamic>?;
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      sub?['name']?.toString() ?? 'Class',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                    Text(
                                      sub?['code']?.toString() ?? '—',
                                      style:
                                          catalystMonoStyle(context, fontSize: 12),
                                    ),
                                  ],
                                );
                              },
                            ),
                            CatalystColumn<Map<String, dynamic>>(
                              label: 'Section & Room',
                              cellBuilder: (_, row) {
                                final sec =
                                    row['sections'] as Map<String, dynamic>?;
                                return Text(
                                  'Sec ${sec?['name'] ?? '-'}  •  Rm ${row['rooms']?['name'] ?? '-'}',
                                );
                              },
                            ),
                            CatalystColumn<Map<String, dynamic>>(
                              label: 'Timing',
                              cellBuilder: (_, row) {
                                final period = row['timetable_slots']
                                    as Map<String, dynamic>?;
                                return Text(
                                  '${period?['start_time'] ?? '09:00'} – ${period?['end_time'] ?? '10:00'}',
                                  style: const TextStyle(
                                    fontFeatures: [
                                      FontFeature.tabularFigures()
                                    ],
                                  ),
                                );
                              },
                            ),
                            CatalystColumn<Map<String, dynamic>>(
                              label: 'Action',
                              cellBuilder: (_, row) {
                                final secId =
                                    row['section_id']?.toString() ?? '';
                                final subId =
                                    row['subject_id']?.toString() ?? '';
                                return CleanButton(
                                  label: 'Mark Attendance',
                                  size: CleanButtonSize.compact,
                                  onPressed: () => context.go(
                                    '/faculty/attendance?sectionId=$secId&subjectId=$subId',
                                  ),
                                );
                              },
                            ),
                          ],
                          mobileCardBuilder: (_, row) {
                            final sub = row['subjects'] as Map<String, dynamic>?;
                            final sec = row['sections'] as Map<String, dynamic>?;
                            final secId = row['section_id']?.toString() ?? '';
                            final subId = row['subject_id']?.toString() ?? '';
                            return Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${sub?['code'] ?? ''} ${sub?['name'] ?? 'Class'}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall,
                                        ),
                                        Text(
                                          'Sec ${sec?['name'] ?? '-'} • Rm ${row['rooms']?['name'] ?? '-'}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  CleanButton(
                                    label: 'Mark',
                                    size: CleanButtonSize.compact,
                                    onPressed: () => context.go(
                                      '/faculty/attendance?sectionId=$secId&subjectId=$subId',
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                );

                final deskCard = CleanCard(
                  padding: const EdgeInsets.all(16),
                  title: 'Teaching Workspace',
                  subtitle: 'Direct shortcuts across modules',
                  child: Column(
                    children: [
                      _QuickActionRow(
                        icon: LucideIcons.sparkles,
                        title: 'Instant OMR Grading',
                        subtitle: 'Define answer key & scan sheets',
                        onTap: () => context.go('/faculty/omr/instant'),
                      ),
                      const ShadDivider(),
                      _QuickActionRow(
                        icon: LucideIcons.scanBarcode,
                        title: 'OMR Scanner & Review',
                        subtitle: 'Exam-linked sheet processing',
                        onTap: () => context.go('/faculty/omr'),
                      ),
                      const ShadDivider(),
                      _QuickActionRow(
                        icon: LucideIcons.zap,
                        title: 'Quizzes & Question Bank',
                        subtitle: 'Online tests & question authoring',
                        onTap: () => context.go('/faculty/quizzes'),
                      ),
                      const ShadDivider(),
                      _QuickActionRow(
                        icon: LucideIcons.clipboardList,
                        title: 'Assignments & Grading',
                        subtitle: 'Review student work & marks',
                        onTap: () => context.go('/faculty/assignments'),
                      ),
                      const ShadDivider(),
                      _QuickActionRow(
                        icon: LucideIcons.bookOpenCheck,
                        title: 'Syllabus Unit Progress',
                        subtitle: 'Log hours & completed topics',
                        onTap: () => context.go('/faculty/syllabus'),
                      ),
                      const ShadDivider(),
                      _QuickActionRow(
                        icon: LucideIcons.calendarOff,
                        title: 'Student Leaves & Approvals',
                        subtitle: '$pendingLeaves awaiting review',
                        onTap: () => context.go('/faculty/leaves'),
                      ),
                    ],
                  ),
                );

                if (!wide) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      todayCard,
                      const SizedBox(height: 16),
                      deskCard,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: todayCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 2, child: deskCard),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            if (_loadingSlots)
              const ShadSkeleton(height: 220)
            else
              CatalystWeeklySchedule(
                title: 'My Weekly Teaching Schedule',
                emptyTitle: 'No scheduled periods mapped yet',
                emptyMessage:
                    'Ask your School Admin to assign teaching slots, or take ad-hoc attendance directly.',
                emptyActionLabel: 'Take Ad-hoc Attendance',
                onEmptyAction: () => context.go('/faculty/attendance'),
                blocks: [
                  for (var idx = 0; idx < _weekSlots.length; idx++)
                    _facultyBlock(
                      _weekSlots[idx],
                      schedulePalettes[idx % schedulePalettes.length],
                    ),
                ],
              ),
            const SizedBox(height: 10),
            Text(
              'Tap any class block above to open Attendance Marking directly for that section and subject.',
              style: TextStyle(fontSize: 12, color: c.textMuted),
            ),
          ],
        ),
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

class _QuickActionRow extends StatelessWidget {
  const _QuickActionRow({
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
