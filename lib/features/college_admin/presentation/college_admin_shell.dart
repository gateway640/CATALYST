import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/catalyst_ui.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../academic/data/academic_repository.dart';
import '../../attendance/data/attendance_repository.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../shared/data/shared_repository.dart';
import '../../shared/presentation/notifications_screen.dart';
import '../../super_admin/presentation/super_admin_controller.dart';
import '../../../core/offline/local_database.dart';

class CollegeAdminShell extends ConsumerWidget {
  const CollegeAdminShell({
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
    final impersonation = ref.watch(impersonationProvider);
    final collegeProfile = ref.watch(collegeProfileProvider).value;
    final pendingSync = ref.watch(pendingOfflineCountProvider).value ?? 0;

    final destinations = [
      CatalystNavDestination(
        label: l10n.overviewNav,
        icon: LucideIcons.pieChart,
        route: '/college-admin',
        group: 'Dashboard',
        groupIcon: LucideIcons.layoutDashboard,
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Announcements',
        icon: LucideIcons.megaphone,
        route: '/college-admin/announcements',
        group: 'Dashboard',
        groupIcon: LucideIcons.layoutDashboard,
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'Online Admissions',
        icon: LucideIcons.userPlus,
        route: '/college-admin/admissions',
        group: 'Admissions & People',
        groupIcon: LucideIcons.users,
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Students Directory',
        icon: LucideIcons.graduationCap,
        route: '/college-admin/people',
        group: 'Admissions & People',
        groupIcon: LucideIcons.users,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Faculty & Roles',
        icon: LucideIcons.briefcase,
        route: '/college-admin/faculty',
        group: 'Admissions & People',
        groupIcon: LucideIcons.users,
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Bulk CSV Import',
        icon: LucideIcons.fileUp,
        route: '/college-admin/import',
        group: 'Admissions & People',
        groupIcon: LucideIcons.users,
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Promote & Audit',
        icon: LucideIcons.trendingUp,
        route: '/college-admin/promotion',
        group: 'Admissions & People',
        groupIcon: LucideIcons.users,
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Years & Terms',
        icon: LucideIcons.calendarRange,
        route: '/college-admin/academics',
        group: 'Academic Structure',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Depts & Programs',
        icon: LucideIcons.gitBranch,
        route: '/college-admin/departments',
        group: 'Academic Structure',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Classes & Rooms',
        icon: LucideIcons.doorOpen,
        route: '/college-admin/classes',
        group: 'Academic Structure',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Subjects & Syllabus',
        icon: LucideIcons.bookMarked,
        route: '/college-admin/subjects',
        group: 'Academic Structure',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Program Curriculum',
        icon: LucideIcons.listTree,
        route: '/college-admin/curriculum',
        group: 'Academic Structure',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Teaching Assignments',
        icon: LucideIcons.userCheck,
        route: '/college-admin/teaching-map',
        group: 'Academic Structure',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Timetable Builder',
        icon: LucideIcons.calendarDays,
        route: '/college-admin/timetable-attendance',
        group: 'Timetable & Attendance',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Period Slots',
        icon: LucideIcons.clock,
        route: '/college-admin/period-slots',
        group: 'Timetable & Attendance',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Substitutions',
        icon: LucideIcons.arrowLeftRight,
        route: '/college-admin/substitutions',
        group: 'Timetable & Attendance',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'Attendance & Defaulters',
        icon: LucideIcons.checkSquare,
        route: '/college-admin/attendance-overview',
        group: 'Timetable & Attendance',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Corrections Queue',
        icon: LucideIcons.fileEdit,
        route: '/college-admin/attendance-corrections',
        group: 'Timetable & Attendance',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Leave Approvals',
        icon: LucideIcons.calendarCheck2,
        route: '/college-admin/leaves',
        group: 'Timetable & Attendance',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Calendar & Holidays',
        icon: LucideIcons.calendarHeart,
        route: '/college-admin/calendar',
        group: 'Timetable & Attendance',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Exams & Validation',
        icon: LucideIcons.fileCheck2,
        route: '/college-admin/exams-ops',
        group: 'Exams & Results',
        groupIcon: LucideIcons.clipboardCheck,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Results & Revaluation',
        icon: LucideIcons.barChart3,
        route: '/college-admin/results',
        group: 'Exams & Results',
        groupIcon: LucideIcons.clipboardCheck,
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Seating & Backlogs',
        icon: LucideIcons.layoutGrid,
        route: '/college-admin/seating',
        group: 'Exams & Results',
        groupIcon: LucideIcons.clipboardCheck,
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Assignments',
        icon: LucideIcons.clipboardList,
        route: '/college-admin/lms',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.library,
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Study Materials',
        icon: LucideIcons.folderOpen,
        route: '/college-admin/materials',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.library,
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Syllabus Progress',
        icon: LucideIcons.bookOpenCheck,
        route: '/college-admin/syllabus-progress',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.library,
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Course Registrations',
        icon: LucideIcons.listChecks,
        route: '/college-admin/course-reg',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.library,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Mentor Groups',
        icon: LucideIcons.heartHandshake,
        route: '/college-admin/mentoring',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.library,
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Hostel & Mess',
        icon: LucideIcons.utensils,
        route: '/college-admin/hostel',
        group: 'Hostel',
        groupIcon: LucideIcons.bedDouble,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Hostel Gate Passes',
        icon: LucideIcons.qrCode,
        route: '/college-admin/gate-pass',
        group: 'Hostel',
        groupIcon: LucideIcons.bedDouble,
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'Hostel Feedback',
        icon: LucideIcons.messageSquare,
        route: '/college-admin/hostel-feedback',
        group: 'Hostel',
        groupIcon: LucideIcons.bedDouble,
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Bus & Fleet Routes',
        icon: LucideIcons.busFront,
        route: '/college-admin/transport',
        group: 'Transport & Campus',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Library & Books',
        icon: LucideIcons.bookCopy,
        route: '/college-admin/library',
        group: 'Transport & Campus',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Clubs & Events',
        icon: LucideIcons.sparkles,
        route: '/college-admin/clubs-events',
        group: 'Transport & Campus',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Placement Cell',
        icon: LucideIcons.building,
        route: '/college-admin/placements',
        group: 'Transport & Campus',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Scholarships',
        icon: LucideIcons.award,
        route: '/college-admin/scholarships',
        group: 'Transport & Campus',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Fees & Receipts',
        icon: LucideIcons.receipt,
        route: '/college-admin/fees',
        group: 'Fees & Certificates',
        groupIcon: LucideIcons.wallet,
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Certificates',
        icon: LucideIcons.badgeCheck,
        route: '/college-admin/certificates',
        group: 'Fees & Certificates',
        groupIcon: LucideIcons.wallet,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Document Requests',
        icon: LucideIcons.fileText,
        route: '/college-admin/services',
        group: 'Services & System',
        groupIcon: LucideIcons.lifeBuoy,
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Feedback Surveys',
        icon: LucideIcons.clipboardType,
        route: '/college-admin/surveys',
        group: 'Services & System',
        groupIcon: LucideIcons.lifeBuoy,
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Grievance Helpdesk',
        icon: LucideIcons.headphones,
        route: '/college-admin/helpdesk',
        group: 'Services & System',
        groupIcon: LucideIcons.lifeBuoy,
        accentColor: ShadcnColors.orange,
      ),
      CatalystNavDestination(
        label: l10n.settingsNav,
        icon: LucideIcons.settings,
        route: '/college-admin/settings',
        group: 'Services & System',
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
          '${destinations[safeIdx].group ?? 'Campus Workspace'} • ${collegeProfile?['name'] ?? 'College Admin Portal'}',
      brandTitle: CatalystAdaptiveShell.formatBrandTitle(collegeProfile),
      brandTooltip: collegeProfile?['name']?.toString(),
      destinations: destinations,
      selectedIndex: safeIdx,
      onSelectIndex: (index) => context.go(destinations[index].route),
      userName: boot?.fullName ?? 'College Admin',
      userRoleLabel: collegeProfile?['code'] != null
          ? '${collegeProfile!['code'].toString().toUpperCase()} • College Admin'
          : 'College Admin',
      isOffline: pendingSync > 0,
      impersonatingCollegeName: impersonation?.collegeName,
      onExitImpersonation: impersonation != null
          ? () async {
              await ref.read(impersonationProvider.notifier).stop();
              if (context.mounted) context.go('/super-admin');
            }
          : null,
      onSignOut: () => ref.read(bootControllerProvider.notifier).signOut(),
      unreadNotificationCount: unread,
      onOpenNotifications: () => openNotificationsSidePanel(
        context,
        ref,
        onOpenFullInbox: () => context.push('/notifications'),
      ),
      onOpenSettings: () => context.go('/college-admin/settings'),
      body: child,
    );
  }
}

class CollegeAdminDashboardScreen extends ConsumerStatefulWidget {
  const CollegeAdminDashboardScreen({super.key});

  @override
  ConsumerState<CollegeAdminDashboardScreen> createState() =>
      _CollegeAdminDashboardScreenState();
}

class _CollegeAdminDashboardScreenState
    extends ConsumerState<CollegeAdminDashboardScreen> {
  bool _exporting = false;
  List<Map<String, dynamic>> _timetables = [];
  bool _loadingTimetables = true;
  String? _timetableError;

  @override
  void initState() {
    super.initState();
    _loadTimetables();
  }

  Future<void> _loadTimetables() async {
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null || collegeId.isEmpty) {
      if (mounted) setState(() => _loadingTimetables = false);
      return;
    }
    setState(() {
      _loadingTimetables = true;
      _timetableError = null;
    });
    try {
      final rows = await ref
          .read(attendanceRepositoryProvider)
          .fetchTimetables(collegeId);
      if (mounted) setState(() => _timetables = rows);
    } catch (e) {
      if (mounted) setState(() => _timetableError = '$e');
    }
    if (mounted) setState(() => _loadingTimetables = false);
  }

  Future<void> _openSetupWizard(Map<String, dynamic> profile) async {
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null || collegeId.isEmpty) return;

    var step = 0;
    final nameCtrl =
        TextEditingController(text: profile['name']?.toString() ?? '');
    final addressCtrl =
        TextEditingController(text: profile['address']?.toString() ?? '');
    final emailCtrl = TextEditingController(
        text: profile['contact_email']?.toString() ?? '');
    final phoneCtrl = TextEditingController(
        text: profile['contact_phone']?.toString() ?? '');
    final thresholdCtrl = TextEditingController(
      text: (profile['attendance_threshold_pct'] ?? 75).toString(),
    );
    final editWinCtrl = TextEditingController(
      text: (profile['attendance_edit_window_hours'] ?? 24).toString(),
    );

    final ayNameCtrl = TextEditingController(text: '2026-27');
    final termNameCtrl = TextEditingController(text: 'Semester 1');
    final deptNameCtrl =
        TextEditingController(text: 'Computer Science & Engineering');
    final deptCodeCtrl = TextEditingController(text: 'CSE');

    final progNameCtrl = TextEditingController(text: 'B.Tech Computer Science');
    final progCodeCtrl = TextEditingController(text: 'BTECH-CSE');
    final classNameCtrl = TextEditingController(text: '1st Year B.Tech CSE');
    final secNameCtrl = TextEditingController(text: 'A');
    var saving = false;

    await showCatalystDialog<void>(
      context: context,
      maxWidth: 640,
      title: 'College Setup Wizard',
      content: StatefulBuilder(
        builder: (ctx, setD) {
          return SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: CatalystSpacing.s8,
                  children: [
                    CatalystBadge(
                      label: '1. Profile & Rules',
                      tone: step == 0
                          ? CatalystBadgeTone.accent
                          : CatalystBadgeTone.neutral,
                    ),
                    CatalystBadge(
                      label: '2. Year & Dept',
                      tone: step == 1
                          ? CatalystBadgeTone.accent
                          : CatalystBadgeTone.neutral,
                    ),
                    CatalystBadge(
                      label: '3. Program & Section',
                      tone: step == 2
                          ? CatalystBadgeTone.accent
                          : CatalystBadgeTone.neutral,
                    ),
                  ],
                ),
                const SizedBox(height: CatalystSpacing.s16),
                if (step == 0) ...[
                  CatalystTextField(controller: nameCtrl, label: 'College Name'),
                  const SizedBox(height: CatalystSpacing.s12),
                  CatalystTextField(
                      controller: addressCtrl, label: 'Campus Address'),
                  const SizedBox(height: CatalystSpacing.s12),
                  Row(
                    children: [
                      Expanded(
                        child: CatalystTextField(
                            controller: emailCtrl, label: 'Contact Email'),
                      ),
                      const SizedBox(width: CatalystSpacing.s12),
                      Expanded(
                        child: CatalystTextField(
                            controller: phoneCtrl, label: 'Contact Phone'),
                      ),
                    ],
                  ),
                  const SizedBox(height: CatalystSpacing.s12),
                  Row(
                    children: [
                      Expanded(
                        child: CatalystTextField(
                          controller: thresholdCtrl,
                          label: 'Min Attendance %',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: CatalystSpacing.s12),
                      Expanded(
                        child: CatalystTextField(
                          controller: editWinCtrl,
                          label: 'Faculty Edit Window (hrs)',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                ] else if (step == 1) ...[
                  CatalystTextField(
                      controller: ayNameCtrl, label: 'Current Academic Year'),
                  const SizedBox(height: CatalystSpacing.s12),
                  CatalystTextField(
                      controller: termNameCtrl, label: 'Current Term / Semester'),
                  const SizedBox(height: CatalystSpacing.s12),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: CatalystTextField(
                            controller: deptNameCtrl,
                            label: 'Primary Department Name'),
                      ),
                      const SizedBox(width: CatalystSpacing.s12),
                      Expanded(
                        child: CatalystTextField(
                            controller: deptCodeCtrl, label: 'Dept Code'),
                      ),
                    ],
                  ),
                ] else ...[
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: CatalystTextField(
                            controller: progNameCtrl, label: 'Program Name'),
                      ),
                      const SizedBox(width: CatalystSpacing.s12),
                      Expanded(
                        child: CatalystTextField(
                            controller: progCodeCtrl, label: 'Code'),
                      ),
                    ],
                  ),
                  const SizedBox(height: CatalystSpacing.s12),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: CatalystTextField(
                            controller: classNameCtrl, label: 'Initial Class Name'),
                      ),
                      const SizedBox(width: CatalystSpacing.s12),
                      Expanded(
                        child: CatalystTextField(
                            controller: secNameCtrl, label: 'Section'),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: CatalystSpacing.s20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (step > 0)
                      CatalystButton(
                        label: 'Back',
                        variant: CatalystButtonVariant.ghost,
                        onPressed: saving ? null : () => setD(() => step--),
                      )
                    else
                      const SizedBox.shrink(),
                    CatalystButton(
                      label: step < 2 ? 'Save & Next' : 'Finish Setup',
                      isLoading: saving,
                      onPressed: () async {
                        setD(() => saving = true);
                        final repo = ref.read(academicRepositoryProvider);
                        try {
                          if (step == 0) {
                            await repo.updateCollegeProfile(
                              collegeId: collegeId,
                              name: nameCtrl.text,
                              address: addressCtrl.text,
                              contactEmail: emailCtrl.text,
                              contactPhone: phoneCtrl.text,
                              attendanceThresholdPct:
                                  double.tryParse(thresholdCtrl.text) ?? 75.0,
                              attendanceEditWindowHours:
                                  int.tryParse(editWinCtrl.text) ?? 24,
                              setupStep: 1,
                            );
                            setD(() {
                              step = 1;
                              saving = false;
                            });
                          } else if (step == 1) {
                            final years =
                                await repo.fetchAcademicYears(collegeId);
                            final ay = years.isNotEmpty
                                ? years.first
                                : await repo.createAcademicYear(
                                    collegeId: collegeId,
                                    name: ayNameCtrl.text,
                                    startDate: DateTime(DateTime.now().year, 7, 1),
                                    endDate:
                                        DateTime(DateTime.now().year + 1, 5, 31),
                                  );
                            final terms = await repo.fetchTerms(collegeId);
                            if (terms.isEmpty) {
                              await repo.createTerm(
                                collegeId: collegeId,
                                academicYearId: ay.id,
                                name: termNameCtrl.text,
                                termNumber: 1,
                                startDate: DateTime(DateTime.now().year, 7, 1),
                                endDate:
                                    DateTime(DateTime.now().year, 12, 15),
                              );
                            }
                            final depts = await repo.fetchDepartments(collegeId);
                            if (depts.isEmpty) {
                              await repo.createDepartment(
                                collegeId: collegeId,
                                name: deptNameCtrl.text,
                                code: deptCodeCtrl.text,
                              );
                            }
                            ref.invalidate(academicYearsProvider);
                            ref.invalidate(termsProvider);
                            ref.invalidate(departmentsProvider);
                            setD(() {
                              step = 2;
                              saving = false;
                            });
                          } else {
                            final years =
                                await repo.fetchAcademicYears(collegeId);
                            final depts =
                                await repo.fetchDepartments(collegeId);
                            final progs = await repo.fetchPrograms(collegeId);
                            final prog = progs.isNotEmpty
                                ? progs.first
                                : await repo.createProgram(
                                    collegeId: collegeId,
                                    departmentId: depts.first.id,
                                    name: progNameCtrl.text,
                                    code: progCodeCtrl.text,
                                  );
                            final classes = await repo.fetchClasses(collegeId);
                            final cls = classes.isNotEmpty
                                ? classes.first
                                : await repo.createClass(
                                    collegeId: collegeId,
                                    programId: prog.id,
                                    academicYearId: years.first.id,
                                    name: classNameCtrl.text,
                                    yearNumber: 1,
                                  );
                            final secs = await repo.fetchSections(collegeId);
                            if (secs.isEmpty) {
                              await repo.createSection(
                                collegeId: collegeId,
                                classId: cls.id,
                                name: secNameCtrl.text,
                              );
                            }
                            await repo.updateCollegeProfile(
                              collegeId: collegeId,
                              name: nameCtrl.text,
                              address: addressCtrl.text,
                              contactEmail: emailCtrl.text,
                              contactPhone: phoneCtrl.text,
                              attendanceThresholdPct:
                                  double.tryParse(thresholdCtrl.text) ?? 75.0,
                              attendanceEditWindowHours:
                                  int.tryParse(editWinCtrl.text) ?? 24,
                              setupStep: 3,
                              markSetupComplete: true,
                            );
                            ref.invalidate(programsProvider);
                            ref.invalidate(classesProvider);
                            ref.invalidate(sectionsProvider);
                            ref.invalidate(collegeProfileProvider);
                            if (ctx.mounted) Navigator.pop(ctx);
                            if (mounted) {
                              CatalystToast.show(
                                context,
                                'College setup completed.',
                                tone: CatalystToastTone.success,
                              );
                            }
                          }
                        } catch (e) {
                          setD(() => saving = false);
                          if (mounted) {
                            CatalystToast.show(context, 'Setup failed: $e',
                                tone: CatalystToastTone.danger);
                          }
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _exportAllData() async {
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;
    setState(() => _exporting = true);
    try {
      final bundle = await ref
          .read(academicRepositoryProvider)
          .exportCollegeData(collegeId);
      final jsonStr = const JsonEncoder.withIndent('  ').convert(bundle);
      await Clipboard.setData(ClipboardData(text: jsonStr));
      if (mounted) {
        CatalystToast.show(
          context,
          'College snapshot exported (${jsonStr.length} chars) & copied to clipboard.',
          tone: CatalystToastTone.success,
        );
      }
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'Export failed: $e',
            tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final profileAsync = ref.watch(collegeProfileProvider);
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final depts = ref.watch(departmentsProvider).value ?? [];
    final sections = ref.watch(sectionsProvider).value ?? [];
    final assignments = ref.watch(teachingAssignmentsProvider).value ?? [];
    final gradients = [
      ShadcnColors.purpleGradient,
      ShadcnColors.blueGradient,
      ShadcnColors.amberGradient,
      ShadcnColors.pinkGradient,
      ShadcnColors.emeraldGradient,
      ShadcnColors.cyanGradient,
    ];

    final stats = summaryAsync.value ?? <String, dynamic>{};
    final totalStudents = stats['total_students'] ?? 0;
    final totalFaculty = stats['total_faculty'] ?? 0;
    final publishedExams = stats['published_exams'] ?? 0;
    final pendingLeaves = (stats['pending_leaves'] as num?)?.toInt() ?? 0;
    final pendingMarks =
        (stats['pending_marks_validation'] as num?)?.toInt() ?? 0;
    final pendingCorrections =
        (stats['pending_corrections'] as num?)?.toInt() ?? 0;
    final pendingRevals = (stats['pending_revaluations'] as num?)?.toInt() ?? 0;
    final pendingTotal = pendingLeaves + pendingMarks + pendingCorrections;
    final totalFeeDues =
        (stats['total_fee_dues'] as num?)?.toDouble() ?? 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profileAsync.value?['name']?.toString() ??
                        'Institution Dashboard',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Code: ${profileAsync.value?['code'] ?? '—'}  •  Attendance Threshold: ${profileAsync.value?['attendance_threshold_pct'] ?? 75}%',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  CleanButton(
                    label: 'Setup Wizard',
                    variant: CleanButtonVariant.outline,
                    size: CleanButtonSize.compact,
                    icon: Iconsax.magic_star_copy,
                    onPressed: profileAsync.hasValue
                        ? () => _openSetupWizard(profileAsync.value!)
                        : null,
                  ),
                  CleanButton(
                    label: 'Export Data',
                    variant: CleanButtonVariant.outline,
                    size: CleanButtonSize.compact,
                    icon: Iconsax.export_2_copy,
                    isLoading: _exporting,
                    onPressed: _exportAllData,
                  ),
                  CleanButton(
                    label: 'Refresh',
                    variant: CleanButtonVariant.ghost,
                    size: CleanButtonSize.compact,
                    icon: Iconsax.global_refresh_copy,
                    onPressed: () {
                      ref.invalidate(collegeProfileProvider);
                      ref.invalidate(dashboardSummaryProvider);
                      _loadTimetables();
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (summaryAsync.hasError)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: CatalystErrorState(
                message: 'Live metrics error: ${summaryAsync.error}',
                onRetry: () => ref.invalidate(dashboardSummaryProvider),
              ),
            ),
          if (profileAsync.hasValue &&
              profileAsync.value?['setup_completed_at'] == null)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: CleanCard(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.surfaceMuted,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Iconsax.magic_star_copy,
                            color: c.textPrimary,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Finish your college initial setup',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              'Configure academic year, department, program, and attendance policy.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                    CleanButton(
                      label: 'Launch Wizard',
                      size: CleanButtonSize.compact,
                      onPressed: () => _openSetupWizard(profileAsync.value!),
                    ),
                  ],
                ),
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
                      icon: Iconsax.teacher_copy,
                      value: '$totalStudents',
                      label: 'Active Students',
                      trendText: '${sections.length} sections',
                      trendPositive: true,
                      comparisonText: 'enrolled',
                      onTap: () => context.go('/college-admin/people'),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: KpiMetricCard(
                      icon: Iconsax.briefcase_copy,
                      value: '$totalFaculty',
                      label: 'Faculty & Workload',
                      trendText: '${assignments.length} maps',
                      comparisonText: 'active subjects',
                      onTap: () => context.go('/college-admin/faculty'),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: KpiMetricCard(
                      icon: Iconsax.calendar_remove_copy,
                      value: '$pendingTotal',
                      label: 'Pending Approvals',
                      trendText: pendingTotal == 0
                          ? 'All clear'
                          : '$pendingLeaves leaves • $pendingMarks marks',
                      trendPositive: pendingTotal == 0,
                      comparisonText: '$pendingCorrections corr',
                      onTap: () => context.go('/college-admin/leaves'),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: KpiMetricCard(
                      icon: Iconsax.wallet_money_copy,
                      value: 'INR ${totalFeeDues.toStringAsFixed(0)}',
                      label: 'Fee Balance Due',
                      trendText: '$publishedExams published',
                      trendPositive: totalFeeDues == 0,
                      comparisonText: 'active exams',
                      onTap: () => context.go('/college-admin/fees'),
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
                      title: 'Setup Readiness',
                      accentColor: ShadcnColors.emerald,
                      footerLabel:
                          '${depts.length} depts • ${sections.length} sections',
                      actionLabel: 'Configure',
                      onAction: () => context.go('/college-admin/academics'),
                      items: [
                        CatalystPipelineItem(
                          badgeCode: 'DP',
                          badgeColor: ShadcnColors.indigo,
                          title: 'Departments (${depts.length})',
                          completed: depts.isNotEmpty,
                          onTap: () => context.go('/college-admin/departments'),
                        ),
                        CatalystPipelineItem(
                          badgeCode: 'SC',
                          badgeColor: ShadcnColors.violet,
                          title: 'Sections (${sections.length})',
                          completed: sections.isNotEmpty,
                          onTap: () => context.go('/college-admin/classes'),
                        ),
                        CatalystPipelineItem(
                          badgeCode: 'TA',
                          badgeColor: ShadcnColors.teal,
                          title: 'Subject Maps (${assignments.length})',
                          completed: assignments.isNotEmpty,
                          onTap: () =>
                              context.go('/college-admin/teaching-map'),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: CatalystPipelineCard(
                      title: 'Approval Queues',
                      accentColor: ShadcnColors.amber,
                      footerLabel: '$pendingTotal items need review',
                      actionLabel: 'Open',
                      onAction: () => context.go('/college-admin/leaves'),
                      items: [
                        CatalystPipelineItem(
                          badgeCode: 'LV',
                          badgeColor: ShadcnColors.amber,
                          title: 'Leave Requests',
                          trailingText: '$pendingLeaves',
                          onTap: () => context.go('/college-admin/leaves'),
                        ),
                        CatalystPipelineItem(
                          badgeCode: 'AC',
                          badgeColor: ShadcnColors.rose,
                          title: 'Att. Corrections',
                          trailingText: '$pendingCorrections',
                          onTap: () => context.go(
                              '/college-admin/attendance-corrections'),
                        ),
                        CatalystPipelineItem(
                          badgeCode: 'MK',
                          badgeColor: ShadcnColors.blue,
                          title: 'Marks Validation',
                          trailingText: '$pendingMarks',
                          onTap: () => context.go('/college-admin/exams-ops'),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: CatalystPipelineCard(
                      title: 'Exams & Academic',
                      accentColor: ShadcnColors.indigo,
                      footerLabel: 'Results & certification pipeline',
                      actionLabel: 'Manage',
                      onAction: () => context.go('/college-admin/results'),
                      items: [
                        CatalystPipelineItem(
                          badgeCode: 'EX',
                          badgeColor: ShadcnColors.indigo,
                          title: 'Published Exams',
                          trailingText: '$publishedExams',
                          onTap: () => context.go('/college-admin/exams-ops'),
                        ),
                        CatalystPipelineItem(
                          badgeCode: 'RV',
                          badgeColor: ShadcnColors.orange,
                          title: 'Revaluation Requests',
                          trailingText: '$pendingRevals',
                          onTap: () => context.go('/college-admin/results'),
                        ),
                        CatalystPipelineItem(
                          badgeCode: 'CT',
                          badgeColor: ShadcnColors.emerald,
                          title: 'Digital Certificates',
                          completed: true,
                          onTap: () =>
                              context.go('/college-admin/certificates'),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: CatalystPipelineCard(
                      title: 'Campus Operations',
                      accentColor: ShadcnColors.cyan,
                      footerLabel: 'Direct student service workflows',
                      actionLabel: 'Explore',
                      onAction: () => context.go('/college-admin/admissions'),
                      items: [
                        CatalystPipelineItem(
                          badgeCode: 'AD',
                          badgeColor: ShadcnColors.emerald,
                          title: 'Online Admissions',
                          completed: true,
                          onTap: () => context.go('/college-admin/admissions'),
                        ),
                        CatalystPipelineItem(
                          badgeCode: 'BS',
                          badgeColor: ShadcnColors.cyan,
                          title: 'Bus & Fleet Routes',
                          completed: true,
                          onTap: () => context.go('/college-admin/transport'),
                        ),
                        CatalystPipelineItem(
                          badgeCode: 'HS',
                          badgeColor: ShadcnColors.pink,
                          title: 'Hostel & Gate Passes',
                          completed: true,
                          onTap: () => context.go('/college-admin/hostel'),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: CatalystSpacing.s20),
          if (_timetableError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: CatalystSpacing.s12),
              child: CatalystErrorState(
                message: 'Timetable load issue: $_timetableError',
                onRetry: _loadTimetables,
              ),
            ),
          if (_loadingTimetables)
            const CatalystLoadingState(
                message: 'Loading institution weekly schedule...')
          else
            CatalystWeeklySchedule(
              title: 'Institution Timetable Overview',
              emptyTitle: 'No active timetable slots published yet',
              emptyMessage:
                  'Create periods and map faculty slots in Timetable Builder so schedules appear across all portals.',
              emptyActionLabel: 'Open Timetable Builder',
              onEmptyAction: () =>
                  context.go('/college-admin/timetable-attendance'),
              blocks: [
                for (var idx = 0; idx < _timetables.length; idx++)
                  _buildScheduleBlock(
                    _timetables[idx],
                    gradients[idx % gradients.length],
                    () => context.go('/college-admin/timetable-attendance'),
                  ),
              ],
            ),
          const SizedBox(height: CatalystSpacing.s16),
          Text(
            'Tip: Use the left Sidebar to jump directly to any module across Admissions, Academics, LMS, Exams, Hostel & Transport.',
            style: TextStyle(fontSize: 12, color: c.textMuted),
          ),
        ],
      ),
    );
  }

  CatalystScheduleBlock _buildScheduleBlock(
    Map<String, dynamic> r,
    List<Color> gradient,
    VoidCallback onTap,
  ) {
    final slot = r['timetable_slots'] as Map<String, dynamic>?;
    final sub = r['subjects'] as Map<String, dynamic>?;
    final sec = r['sections'] as Map<String, dynamic>?;
    final room = r['rooms'] as Map<String, dynamic>?;
    return CatalystScheduleBlock(
      title: '${sub?['code'] ?? ''} ${sub?['name'] ?? 'Class'}'.trim(),
      subtitle: 'Sec ${sec?['name'] ?? '-'} • Rm ${room?['name'] ?? '-'}',
      dayOfWeek: (r['day_of_week'] as num?)?.toInt() ?? 1,
      startTime: slot?['start_time']?.toString() ?? '09:00',
      endTime: slot?['end_time']?.toString() ?? '10:00',
      tag: (sub?['code']?.toString() ?? 'TT').toUpperCase(),
      gradient: gradient,
      badgeCount: sec?['name']?.toString(),
      onTap: onTap,
    );
  }
}
