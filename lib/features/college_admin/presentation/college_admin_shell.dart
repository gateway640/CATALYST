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
import '../../super_admin/domain/visibility_catalog.dart';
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
    final schoolProfile = ref.watch(schoolProfileProvider).value;
    final pendingSync = ref.watch(pendingOfflineCountProvider).value ?? 0;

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

    final allDestinations = [
      CatalystNavDestination(
        label: l10n.overviewNav,
        icon: LucideIcons.pieChart,
        route: '/school-admin',
        group: 'Dashboard',
        groupIcon: LucideIcons.layoutDashboard,
        accentColor: ShadcnColors.blue,
        primaryMobile: true,
      ),
      const CatalystNavDestination(
        label: 'Announcements',
        icon: LucideIcons.megaphone,
        route: '/school-admin/announcements',
        group: 'Dashboard',
        groupIcon: LucideIcons.layoutDashboard,
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'Online Admissions',
        icon: LucideIcons.userPlus,
        route: '/school-admin/admissions',
        group: 'Admissions & People',
        groupIcon: LucideIcons.users,
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Students Directory',
        icon: LucideIcons.graduationCap,
        route: '/school-admin/people',
        group: 'Admissions & People',
        groupIcon: LucideIcons.users,
        accentColor: ShadcnColors.indigo,
        primaryMobile: true,
      ),
      const CatalystNavDestination(
        label: 'Faculty & Roles',
        icon: LucideIcons.briefcase,
        route: '/school-admin/faculty',
        group: 'Admissions & People',
        groupIcon: LucideIcons.users,
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Bulk CSV Import',
        icon: LucideIcons.fileUp,
        route: '/school-admin/import',
        group: 'Admissions & People',
        groupIcon: LucideIcons.users,
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Promote & Audit',
        icon: LucideIcons.trendingUp,
        route: '/school-admin/promotion',
        group: 'Admissions & People',
        groupIcon: LucideIcons.users,
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Cross-School Requests',
        icon: LucideIcons.arrowLeftRight,
        route: '/school-admin/cross-school',
        group: 'Admissions & People',
        groupIcon: LucideIcons.users,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Years & Terms',
        icon: LucideIcons.calendarRange,
        route: '/school-admin/academics',
        group: 'Academic Structure',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Depts & Programs',
        icon: LucideIcons.gitBranch,
        route: '/school-admin/departments',
        group: 'Academic Structure',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Classes & Rooms',
        icon: LucideIcons.doorOpen,
        route: '/school-admin/classes',
        group: 'Academic Structure',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Subjects & Syllabus',
        icon: LucideIcons.bookMarked,
        route: '/school-admin/subjects',
        group: 'Academic Structure',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Program Curriculum',
        icon: LucideIcons.listTree,
        route: '/school-admin/curriculum',
        group: 'Academic Structure',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Teaching Assignments',
        icon: LucideIcons.userCheck,
        route: '/school-admin/teaching-map',
        group: 'Academic Structure',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Timetable Builder',
        icon: LucideIcons.calendarDays,
        route: '/school-admin/timetable-attendance',
        group: 'Timetable & Attendance',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.blue,
        primaryMobile: true,
      ),
      const CatalystNavDestination(
        label: 'Period Slots',
        icon: LucideIcons.clock,
        route: '/school-admin/period-slots',
        group: 'Timetable & Attendance',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Substitutions',
        icon: LucideIcons.arrowLeftRight,
        route: '/school-admin/substitutions',
        group: 'Timetable & Attendance',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'Attendance & Defaulters',
        icon: LucideIcons.checkSquare,
        route: '/school-admin/attendance-overview',
        group: 'Timetable & Attendance',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Corrections Queue',
        icon: LucideIcons.fileEdit,
        route: '/school-admin/attendance-corrections',
        group: 'Timetable & Attendance',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Leave Approvals',
        icon: LucideIcons.calendarCheck2,
        route: '/school-admin/leaves',
        group: 'Timetable & Attendance',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Calendar & Holidays',
        icon: LucideIcons.calendarHeart,
        route: '/school-admin/calendar',
        group: 'Timetable & Attendance',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Exams & Validation',
        icon: LucideIcons.fileCheck2,
        route: '/school-admin/exams-ops',
        group: 'Exams & Results',
        groupIcon: LucideIcons.clipboardCheck,
        accentColor: ShadcnColors.indigo,
        primaryMobile: true,
      ),
      const CatalystNavDestination(
        label: 'Results & Revaluation',
        icon: LucideIcons.barChart3,
        route: '/school-admin/results',
        group: 'Exams & Results',
        groupIcon: LucideIcons.clipboardCheck,
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Seating & Backlogs',
        icon: LucideIcons.layoutGrid,
        route: '/school-admin/seating',
        group: 'Exams & Results',
        groupIcon: LucideIcons.clipboardCheck,
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Assignments',
        icon: LucideIcons.clipboardList,
        route: '/school-admin/lms',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.library,
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Study Materials',
        icon: LucideIcons.folderOpen,
        route: '/school-admin/materials',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.library,
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Syllabus Progress',
        icon: LucideIcons.bookOpenCheck,
        route: '/school-admin/syllabus-progress',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.library,
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Course Registrations',
        icon: LucideIcons.listChecks,
        route: '/school-admin/course-reg',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.library,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Mentor Groups',
        icon: LucideIcons.heartHandshake,
        route: '/school-admin/mentoring',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.library,
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Hostel & Mess',
        icon: LucideIcons.utensils,
        route: '/school-admin/hostel',
        group: 'Hostel',
        groupIcon: LucideIcons.bedDouble,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Hostel Gate Passes',
        icon: LucideIcons.qrCode,
        route: '/school-admin/gate-pass',
        group: 'Hostel',
        groupIcon: LucideIcons.bedDouble,
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'Hostel Feedback',
        icon: LucideIcons.messageSquare,
        route: '/school-admin/hostel-feedback',
        group: 'Hostel',
        groupIcon: LucideIcons.bedDouble,
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Bus & Fleet Routes',
        icon: LucideIcons.busFront,
        route: '/school-admin/transport',
        group: 'Transport & Campus',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Library & Books',
        icon: LucideIcons.bookCopy,
        route: '/school-admin/library',
        group: 'Transport & Campus',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Clubs & Events',
        icon: LucideIcons.sparkles,
        route: '/school-admin/clubs-events',
        group: 'Transport & Campus',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Placement Cell',
        icon: LucideIcons.building,
        route: '/school-admin/placements',
        group: 'Transport & Campus',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Scholarships',
        icon: LucideIcons.award,
        route: '/school-admin/scholarships',
        group: 'Transport & Campus',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Fees & Receipts',
        icon: LucideIcons.receipt,
        route: '/school-admin/fees',
        group: 'Fees & Certificates',
        groupIcon: LucideIcons.wallet,
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Certificates',
        icon: LucideIcons.badgeCheck,
        route: '/school-admin/certificates',
        group: 'Fees & Certificates',
        groupIcon: LucideIcons.wallet,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Document Requests',
        icon: LucideIcons.fileText,
        route: '/school-admin/services',
        group: 'Services & System',
        groupIcon: LucideIcons.lifeBuoy,
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Feedback Surveys',
        icon: LucideIcons.clipboardType,
        route: '/school-admin/surveys',
        group: 'Services & System',
        groupIcon: LucideIcons.lifeBuoy,
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Grievance Helpdesk',
        icon: LucideIcons.headphones,
        route: '/school-admin/helpdesk',
        group: 'Services & System',
        groupIcon: LucideIcons.lifeBuoy,
        accentColor: ShadcnColors.orange,
      ),
      CatalystNavDestination(
        label: l10n.settingsNav,
        icon: LucideIcons.settings,
        route: '/school-admin/settings',
        group: 'Services & System',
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

    return CatalystAdaptiveShell(
      title: destinations[safeIdx].label,
      subtitle:
          '${destinations[safeIdx].group ?? 'School Workspace'} • ${schoolProfile?['name'] ?? 'School Admin Portal'}',
      brandTitle: brandTitle,
      brandTooltip:
          '${boot?.institutionName ?? 'College'} • ${schoolProfile?['name'] ?? 'School'}',
      destinations: destinations,
      selectedIndex: safeIdx,
      onSelectIndex: (index) => context.go(destinations[index].route),
      userName: boot?.fullName ?? 'School Admin',
      userRoleLabel: schCode.isNotEmpty ? '$schCode • School Admin' : 'School Admin',
      isOffline: pendingSync > 0,
      impersonatingSchoolName: impersonation?.schoolName,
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
      onOpenSettings: () => context.go('/school-admin/settings'),
      body: currentRouteVisible
          ? child
          : ModuleHiddenGate(
              onGoHome: () => context.go('/school-admin'),
            ),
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

  @override
  void initState() {
    super.initState();
    _loadTimetables();
  }

  Future<void> _loadTimetables() async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null || schoolId.isEmpty) return;
    try {
      final rows = await ref
          .read(attendanceRepositoryProvider)
          .fetchTimetables(schoolId);
      if (mounted) setState(() => _timetables = rows);
    } catch (_) {
      // Keep empty timetable counts safely if network fetch fails; refresh retries cleanly.
    }
  }

  Future<void> _openSetupWizard(Map<String, dynamic> profile) async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null || schoolId.isEmpty) return;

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
    var finishConfirmed = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'School Setup Wizard',
      subtitle: 'Configure school profile, academic term, and starter section',
      width: 480,
      builder: (ctx, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              CleanStatusBadge(
                label: '1. Profile & Rules',
                tone: step == 0
                    ? CleanStatusTone.blue
                    : CleanStatusTone.neutral,
              ),
              CleanStatusBadge(
                label: '2. Year & Dept',
                tone: step == 1
                    ? CleanStatusTone.blue
                    : CleanStatusTone.neutral,
              ),
              CleanStatusBadge(
                label: '3. Program & Section',
                tone: step == 2
                    ? CleanStatusTone.blue
                    : CleanStatusTone.neutral,
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (step == 0) ...[
            CatalystTextField(controller: nameCtrl, label: 'School Name'),
            const SizedBox(height: 12),
            CatalystTextField(
                controller: addressCtrl, label: 'Campus Address'),
            const SizedBox(height: 12),
            CleanResponsiveRow(
              breakpoint: 460,
              spacing: 10,
              children: [
                CatalystTextField(
                    controller: emailCtrl, label: 'Contact Email'),
                CatalystTextField(
                    controller: phoneCtrl, label: 'Contact Phone'),
              ],
            ),
            const SizedBox(height: 12),
            CleanResponsiveRow(
              breakpoint: 460,
              spacing: 10,
              children: [
                CatalystTextField(
                  controller: thresholdCtrl,
                  label: 'Min Attendance %',
                  keyboardType: TextInputType.number,
                ),
                CatalystTextField(
                  controller: editWinCtrl,
                  label: 'Faculty Edit Window (hrs)',
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ] else if (step == 1) ...[
            CatalystTextField(
                controller: ayNameCtrl, label: 'Current Academic Year'),
            const SizedBox(height: 12),
            CatalystTextField(
                controller: termNameCtrl, label: 'Current Term / Semester'),
            const SizedBox(height: 12),
            CleanResponsiveRow(
              breakpoint: 460,
              spacing: 10,
              flexes: const [2, 1],
              children: [
                CatalystTextField(
                    controller: deptNameCtrl,
                    label: 'Primary Department Name'),
                CatalystTextField(
                    controller: deptCodeCtrl, label: 'Dept Code'),
              ],
            ),
          ] else ...[
            CleanResponsiveRow(
              breakpoint: 460,
              spacing: 10,
              flexes: const [2, 1],
              children: [
                CatalystTextField(
                    controller: progNameCtrl, label: 'Program Name'),
                CatalystTextField(controller: progCodeCtrl, label: 'Code'),
              ],
            ),
            const SizedBox(height: 12),
            CleanResponsiveRow(
              breakpoint: 460,
              spacing: 10,
              flexes: const [2, 1],
              children: [
                CatalystTextField(
                    controller: classNameCtrl, label: 'Initial Class Name'),
                CatalystTextField(controller: secNameCtrl, label: 'Section'),
              ],
            ),
          ],
        ],
      ),
      footerBuilder: (panelCtx, setPanel) {
        final c = panelCtx.clean;
        final canProceed = step < 2 || finishConfirmed;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (step == 2) ...[
              CheckboxListTile(
                value: finishConfirmed,
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  'Confirm creating starter program, class, section, and marking setup complete.',
                  style: TextStyle(fontSize: 12.5, color: c.textPrimary),
                ),
                onChanged: (v) =>
                    setPanel(() => finishConfirmed = v ?? false),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                if (step > 0)
                  CleanButton(
                    label: 'Back',
                    variant: CleanButtonVariant.outline,
                    size: CleanButtonSize.compact,
                    onPressed: saving ? null : () => setPanel(() => step--),
                  ),
                const Spacer(),
                CleanButton(
                  label: 'Cancel',
                  variant: CleanButtonVariant.outline,
                  size: CleanButtonSize.compact,
                  onPressed:
                      saving ? null : () => Navigator.of(panelCtx).pop(),
                ),
                const SizedBox(width: 8),
                CleanButton(
                  label: step < 2 ? 'Save & Next' : 'Confirm & Finish Setup',
                  size: CleanButtonSize.compact,
                  isLoading: saving,
                  onPressed: canProceed
                      ? () async {
                          setPanel(() => saving = true);
                          final repo = ref.read(academicRepositoryProvider);
                          try {
                            if (step == 0) {
                              await repo.updateSchoolProfile(
                                schoolId: schoolId,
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
                              setPanel(() {
                                step = 1;
                                saving = false;
                              });
                            } else if (step == 1) {
                              final years =
                                  await repo.fetchAcademicYears(schoolId);
                              final ay = years.isNotEmpty
                                  ? years.first
                                  : await repo.createAcademicYear(
                                      schoolId: schoolId,
                                      name: ayNameCtrl.text,
                                      startDate:
                                          DateTime(DateTime.now().year, 7, 1),
                                      endDate: DateTime(
                                          DateTime.now().year + 1, 5, 31),
                                    );
                              final terms = await repo.fetchTerms(schoolId);
                              if (terms.isEmpty) {
                                await repo.createTerm(
                                  schoolId: schoolId,
                                  academicYearId: ay.id,
                                  name: termNameCtrl.text,
                                  termNumber: 1,
                                  startDate:
                                      DateTime(DateTime.now().year, 7, 1),
                                  endDate:
                                      DateTime(DateTime.now().year, 12, 15),
                                );
                              }
                              final depts =
                                  await repo.fetchDepartments(schoolId);
                              if (depts.isEmpty) {
                                await repo.createDepartment(
                                  schoolId: schoolId,
                                  name: deptNameCtrl.text,
                                  code: deptCodeCtrl.text,
                                );
                              }
                              ref.invalidate(academicYearsProvider);
                              ref.invalidate(termsProvider);
                              ref.invalidate(departmentsProvider);
                              setPanel(() {
                                step = 2;
                                saving = false;
                              });
                            } else {
                              final years =
                                  await repo.fetchAcademicYears(schoolId);
                              final depts =
                                  await repo.fetchDepartments(schoolId);
                              final progs = await repo.fetchPrograms(schoolId);
                              final prog = progs.isNotEmpty
                                  ? progs.first
                                  : await repo.createProgram(
                                      schoolId: schoolId,
                                      departmentId: depts.first.id,
                                      name: progNameCtrl.text,
                                      code: progCodeCtrl.text,
                                    );
                              final classes =
                                  await repo.fetchClasses(schoolId);
                              final cls = classes.isNotEmpty
                                  ? classes.first
                                  : await repo.createClass(
                                      schoolId: schoolId,
                                      programId: prog.id,
                                      academicYearId: years.first.id,
                                      name: classNameCtrl.text,
                                      yearNumber: 1,
                                    );
                              final secs = await repo.fetchSections(schoolId);
                              if (secs.isEmpty) {
                                await repo.createSection(
                                  schoolId: schoolId,
                                  classId: cls.id,
                                  name: secNameCtrl.text,
                                );
                              }
                              await repo.updateSchoolProfile(
                                schoolId: schoolId,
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
                              ref.invalidate(schoolProfileProvider);
                              if (panelCtx.mounted) {
                                Navigator.of(panelCtx).pop();
                              }
                              if (mounted) {
                                CatalystToast.show(
                                  context,
                                  'School setup completed.',
                                  tone: CatalystToastTone.success,
                                );
                              }
                            }
                          } catch (e) {
                            setPanel(() => saving = false);
                            if (mounted) {
                              CatalystToast.show(
                                context,
                                'Setup failed: $e',
                                tone: CatalystToastTone.danger,
                              );
                            }
                          }
                        }
                      : null,
                ),
              ],
            ),
          ],
        );
      },
    );

    nameCtrl.dispose();
    addressCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    thresholdCtrl.dispose();
    editWinCtrl.dispose();
    ayNameCtrl.dispose();
    termNameCtrl.dispose();
    deptNameCtrl.dispose();
    deptCodeCtrl.dispose();
    progNameCtrl.dispose();
    progCodeCtrl.dispose();
    classNameCtrl.dispose();
    secNameCtrl.dispose();
  }

  Future<void> _exportAllData() async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null) return;
    setState(() => _exporting = true);
    try {
      final bundle = await ref
          .read(academicRepositoryProvider)
          .exportSchoolData(schoolId);
      final jsonStr = const JsonEncoder.withIndent('  ').convert(bundle);
      await Clipboard.setData(ClipboardData(text: jsonStr));
      if (mounted) {
        CatalystToast.show(
          context,
          'School snapshot exported (${jsonStr.length} chars) & copied to clipboard.',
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

  String _schoolNav(String subPath) {
    final prefix = GoRouterState.of(context).uri.path.startsWith('/super-admin')
        ? '/super-admin/school'
        : '/school-admin';
    return '$prefix$subPath';
  }

  void _refreshAll() {
    ref.invalidate(schoolProfileProvider);
    ref.invalidate(dashboardSummaryProvider);
    ref.invalidate(schoolDashboardSummaryProvider);
    ref.invalidate(departmentsProvider);
    ref.invalidate(programsProvider);
    ref.invalidate(classesProvider);
    ref.invalidate(sectionsProvider);
    ref.invalidate(subjectsProvider);
    ref.invalidate(teachingAssignmentsProvider);
    ref.invalidate(facultyListProvider);
    ref.invalidate(studentsListProvider);
    _loadTimetables();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final profileAsync = ref.watch(schoolProfileProvider);
    final summaryAsync = ref.watch(schoolDashboardSummaryProvider);
    final depts = ref.watch(departmentsProvider).value ?? [];
    final programs = ref.watch(programsProvider).value ?? [];
    final classes = ref.watch(classesProvider).value ?? [];
    final sections = ref.watch(sectionsProvider).value ?? [];
    final subjects = ref.watch(subjectsProvider).value ?? [];
    final assignments = ref.watch(teachingAssignmentsProvider).value ?? [];
    final faculty = ref.watch(facultyListProvider).value ?? [];
    final students = ref.watch(studentsListProvider).value ?? [];

    final stats = summaryAsync.value ?? <String, dynamic>{};
    final totalStudents =
        (stats['total_students'] as num?)?.toInt() ?? students.length;
    final totalFaculty =
        (stats['total_faculty'] as num?)?.toInt() ?? faculty.length;
    final publishedExams = (stats['published_exams'] as num?)?.toInt() ?? 0;
    final pendingLeaves = (stats['pending_leaves'] as num?)?.toInt() ?? 0;
    final pendingMarks =
        (stats['pending_marks_validation'] as num?)?.toInt() ?? 0;
    final pendingCorrections =
        (stats['pending_corrections'] as num?)?.toInt() ?? 0;
    final pendingRevals = (stats['pending_revaluations'] as num?)?.toInt() ?? 0;
    final pendingTotal =
        pendingLeaves + pendingMarks + pendingCorrections + pendingRevals;
    final totalFeeDues = (stats['total_fee_dues'] as num?)?.toDouble() ?? 0.0;

    final activeStudentsCount = students.isNotEmpty
        ? students.where((s) => s.isActive).length
        : totalStudents;
    final inactiveStudentsCount = students.isNotEmpty
        ? (students.length - activeStudentsCount).clamp(0, students.length)
        : 0;

    final mappedSubjectIds = assignments
        .map((a) => a['subject_id']?.toString())
        .whereType<String>()
        .toSet();
    final mappedRatio = subjects.isNotEmpty
        ? (mappedSubjectIds.length / subjects.length).clamp(0.0, 1.0)
        : (assignments.isNotEmpty ? 1.0 : 0.0);

    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final ttByDay = [
      for (var d = 1; d <= 6; d++)
        _timetables
            .where((r) => (r['day_of_week'] as num?)?.toInt() == d)
            .length
            .toDouble(),
    ];

    final classYearMap = {for (final cl in classes) cl.id: cl.yearNumber};
    final yearBuckets = <int, int>{1: 0, 2: 0, 3: 0, 4: 0};
    for (final sec in sections) {
      final yr = (classYearMap[sec.classId] ?? 1).clamp(1, 4);
      yearBuckets[yr] = (yearBuckets[yr] ?? 0) + sec.capacity;
    }

    const rankPalette = [
      Color(0xFF8B5CF6),
      Color(0xFF6366F1),
      Color(0xFF3B82F6),
      Color(0xFF10B981),
      Color(0xFFF59E0B),
    ];
    final deptRanked = depts.map((d) {
      final facCount = faculty.where((f) => f.departmentId == d.id).length;
      final subCount = subjects.where((s) => s.departmentId == d.id).length;
      return (dept: d, score: facCount + subCount);
    }).toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    final deptRankSlices = [
      for (var i = 0; i < deptRanked.length && i < 5; i++)
        CleanChartSlice(
          label: deptRanked[i].dept.code.toUpperCase(),
          value: deptRanked[i].score.toDouble(),
          color: rankPalette[i % rankPalette.length],
        ),
    ];

    return RefreshIndicator(
      onRefresh: () async => _refreshAll(),
      child: ListView(
        padding: const EdgeInsets.all(20),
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
                          'Threshold ${profileAsync.value?['attendance_threshold_pct'] ?? 75}%',
                      tone: CleanStatusTone.blue,
                    ),
                    CleanStatusBadge(
                      label: totalFeeDues == 0
                          ? 'Dues: Clear'
                          : 'Dues: INR ${totalFeeDues.toStringAsFixed(0)}',
                      tone: totalFeeDues == 0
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
                    label: 'Setup Wizard',
                    variant: CleanButtonVariant.outline,
                    size: CleanButtonSize.compact,
                    icon: LucideIcons.sparkles,
                    onPressed: profileAsync.hasValue
                        ? () => _openSetupWizard(profileAsync.value!)
                        : null,
                  ),
                  CleanButton(
                    label: 'Export Data',
                    variant: CleanButtonVariant.outline,
                    size: CleanButtonSize.compact,
                    icon: LucideIcons.download,
                    isLoading: _exporting,
                    onPressed: _exportAllData,
                  ),
                  CleanButton(
                    label: 'Refresh',
                    variant: CleanButtonVariant.outline,
                    size: CleanButtonSize.compact,
                    icon: LucideIcons.refreshCw,
                    onPressed: _refreshAll,
                  ),
                ],
              ),
            ],
          ),
          if (summaryAsync.hasError) ...[
            const SizedBox(height: 14),
            CatalystErrorState(
              message: 'Live metrics error: ${summaryAsync.error}',
              onRetry: _refreshAll,
            ),
          ],
          if (profileAsync.hasValue &&
              profileAsync.value?['setup_completed_at'] == null) ...[
            const SizedBox(height: 14),
            CleanCard(
              padding: const EdgeInsets.all(14),
              accentBorderColor: c.borderStrong,
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.surfaceMuted,
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    ),
                    child: Icon(
                      LucideIcons.sparkles,
                      size: 16,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Finish your school initial setup',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                          ),
                        ),
                        Text(
                          'Configure academic year, department, program, and attendance policy.',
                          style: TextStyle(fontSize: 12, color: c.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  CleanButton(
                    label: 'Launch Wizard',
                    variant: CleanButtonVariant.secondary,
                    icon: LucideIcons.wandSparkles,
                    size: CleanButtonSize.compact,
                    onPressed: () => _openSetupWizard(profileAsync.value!),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (_, constraints) {
              final w = constraints.maxWidth;
              final cols = w >= 1000 ? 5 : (w >= 620 ? 3 : 2);
              const gap = 12.0;
              final tileW = (w - gap * (cols - 1)) / cols;

              final tiles = [
                _AdminQuickStatItem(
                  label: 'Total Students',
                  value: '$totalStudents',
                  subtitle: '${sections.length} active sections',
                  positive: true,
                  icon: LucideIcons.graduationCap,
                  iconTint: const Color(0xFF7C3AED),
                  iconBg: const Color(0xFFF3E8FF),
                  onTap: () => context.go(_schoolNav('/people')),
                ),
                _AdminQuickStatItem(
                  label: 'Faculty Members',
                  value: '$totalFaculty',
                  subtitle: '${assignments.length} subject maps',
                  positive: totalFaculty > 0,
                  icon: LucideIcons.briefcase,
                  iconTint: const Color(0xFF059669),
                  iconBg: const Color(0xFFDCFCE7),
                  onTap: () => context.go(_schoolNav('/faculty')),
                ),
                _AdminQuickStatItem(
                  label: 'Departments',
                  value: '${depts.length}',
                  subtitle: '${programs.length} progs • ${classes.length} classes',
                  positive: depts.isNotEmpty,
                  icon: LucideIcons.gitBranch,
                  iconTint: const Color(0xFF2563EB),
                  iconBg: const Color(0xFFDBEAFE),
                  onTap: () => context.go(_schoolNav('/departments')),
                ),
                _AdminQuickStatItem(
                  label: 'Published Exams',
                  value: '$publishedExams',
                  subtitle: '$pendingMarks awaiting marks',
                  positive: publishedExams > 0,
                  icon: LucideIcons.fileCheck2,
                  iconTint: const Color(0xFF6366F1),
                  iconBg: const Color(0xFFEEF2FF),
                  onTap: () => context.go(_schoolNav('/exams-ops')),
                ),
                _AdminQuickStatItem(
                  label: 'Pending Approvals',
                  value: '$pendingTotal',
                  subtitle: '$pendingLeaves leaves • $pendingCorrections corr',
                  positive: pendingTotal == 0,
                  icon: LucideIcons.clock,
                  iconTint: const Color(0xFFD97706),
                  iconBg: const Color(0xFFFEF3C7),
                  onTap: () => context.go(_schoolNav('/leaves')),
                ),
              ];

              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final item in tiles)
                    SizedBox(
                      width: tileW,
                      child: _AdminQuickStatTile(item: item),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (_, constraints) {
              final w = constraints.maxWidth;
              final cols = w >= 1120 ? 4 : (w >= 640 ? 2 : 1);
              const gap = 14.0;
              final cardW = (w - gap * (cols - 1)) / cols;
              final double? topH = cols > 1 ? 286 : null;
              final double? bottomH = cols > 1 ? 236 : null;

              final topCards = [
                _AdminAnalyticsCard(
                  width: cardW,
                  height: topH,
                  title: 'Campus People',
                  subtitle: 'Students & faculty distribution',
                  onMenuTap: () => context.go(_schoolNav('/people')),
                  child: CleanDonutChart(
                    centerValue: '${totalStudents + totalFaculty}',
                    centerLabel: 'Members',
                    slices: [
                      CleanChartSlice(
                        label: 'Students',
                        value: activeStudentsCount.toDouble(),
                        color: const Color(0xFF6366F1),
                      ),
                      CleanChartSlice(
                        label: 'Faculty',
                        value: totalFaculty.toDouble(),
                        color: const Color(0xFFA855F7),
                      ),
                      if (inactiveStudentsCount > 0)
                        CleanChartSlice(
                          label: 'Other',
                          value: inactiveStudentsCount.toDouble(),
                          color: const Color(0xFFEC4899),
                        ),
                    ],
                  ),
                ),
                _AdminAnalyticsCard(
                  width: cardW,
                  height: topH,
                  title: 'Approval Queues',
                  subtitle: 'Items waiting review across campus',
                  onMenuTap: () => context.go(_schoolNav('/leaves')),
                  child: CleanStepBarChart(
                    height: 174,
                    slices: [
                      CleanChartSlice(
                        label: 'Leaves',
                        value: pendingLeaves.toDouble(),
                        color: const Color(0xFFA855F7),
                      ),
                      CleanChartSlice(
                        label: 'Corrections',
                        value: pendingCorrections.toDouble(),
                        color: const Color(0xFFEC4899),
                      ),
                      CleanChartSlice(
                        label: 'Marks',
                        value: pendingMarks.toDouble(),
                        color: const Color(0xFF3B82F6),
                      ),
                      CleanChartSlice(
                        label: 'Revals',
                        value: pendingRevals.toDouble(),
                        color: const Color(0xFF10B981),
                      ),
                    ],
                  ),
                ),
                _AdminAnalyticsCard(
                  width: cardW,
                  height: topH,
                  title: 'Student Status',
                  subtitle: 'Active campus enrollment ratio',
                  onMenuTap: () => context.go(_schoolNav('/people')),
                  child: CleanSemiGaugeChart(
                    primaryLabel: 'Active',
                    primaryCount: activeStudentsCount,
                    secondaryLabel: 'Other / Alumni',
                    secondaryCount: inactiveStudentsCount,
                  ),
                ),
                _AdminAnalyticsCard(
                  width: cardW,
                  height: topH,
                  title: 'Academic Structure',
                  subtitle: 'Configured catalog entities',
                  onMenuTap: () => context.go(_schoolNav('/academics')),
                  child: CleanPieChart(
                    slices: [
                      CleanChartSlice(
                        label: 'Depts',
                        value: depts.length.toDouble(),
                        color: const Color(0xFFF472B6),
                      ),
                      CleanChartSlice(
                        label: 'Programs',
                        value: programs.length.toDouble(),
                        color: const Color(0xFFF59E0B),
                      ),
                      CleanChartSlice(
                        label: 'Classes',
                        value: classes.length.toDouble(),
                        color: const Color(0xFF10B981),
                      ),
                      CleanChartSlice(
                        label: 'Subjects',
                        value: subjects.length.toDouble(),
                        color: const Color(0xFF6366F1),
                      ),
                    ],
                  ),
                ),
              ];

              final bottomCards = [
                _AdminAnalyticsCard(
                  width: cardW,
                  height: bottomH,
                  title: 'Weekly Timetable',
                  subtitle: 'Scheduled class slots (Mon–Sat)',
                  trailingMetricLabel: 'Total',
                  trailingMetricValue: '${_timetables.length}',
                  onMenuTap: () =>
                      context.go(_schoolNav('/timetable-attendance')),
                  child: CleanAreaTrendChart(
                    height: 132,
                    lineColor: const Color(0xFFF59E0B),
                    values: ttByDay,
                    labels: weekdays,
                  ),
                ),
                _AdminAnalyticsCard(
                  width: cardW,
                  height: bottomH,
                  title: 'Curriculum Mapped',
                  subtitle: 'Subjects assigned to faculty',
                  onMenuTap: () => context.go(_schoolNav('/teaching-map')),
                  child: CleanSegmentedRingChart(
                    ratio: mappedRatio,
                    statusLabel: 'Mapped',
                    activeColor: const Color(0xFF10B981),
                    caption:
                        '${mappedSubjectIds.length}/${subjects.length} subjects • ${assignments.length} maps',
                  ),
                ),
                _AdminAnalyticsCard(
                  width: cardW,
                  height: bottomH,
                  title: 'Cohort Capacity',
                  subtitle: 'Seat capacity across study years',
                  onMenuTap: () => context.go(_schoolNav('/classes')),
                  child: CleanAreaTrendChart(
                    height: 132,
                    lineColor: const Color(0xFF10B981),
                    values: [
                      for (var yr = 1; yr <= 4; yr++)
                        (yearBuckets[yr] ?? 0).toDouble(),
                    ],
                    labels: const ['Yr 1', 'Yr 2', 'Yr 3', 'Yr 4'],
                  ),
                ),
                _AdminAnalyticsCard(
                  width: cardW,
                  height: bottomH,
                  title: 'Top Departments',
                  subtitle: 'Faculty & subjects per dept',
                  onMenuTap: () => context.go(_schoolNav('/departments')),
                  child: CleanHorizontalRankBars(
                    items: deptRankSlices,
                    emptyLabel: 'No departments created yet',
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
          ),
        ],
      ),
    );
  }
}

class _AdminQuickStatItem {
  const _AdminQuickStatItem({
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

class _AdminQuickStatTile extends StatelessWidget {
  const _AdminQuickStatTile({required this.item});

  final _AdminQuickStatItem item;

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
            border: Border.all(
              color: item.iconTint.withValues(alpha: 0.22),
            ),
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
                      color: item.positive ? c.successBg : c.warningBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      item.positive
                          ? LucideIcons.trendingUp
                          : LucideIcons.clock,
                      size: 10,
                      color: item.positive ? c.success : c.warning,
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

class _AdminAnalyticsCard extends StatelessWidget {
  const _AdminAnalyticsCard({
    required this.width,
    required this.title,
    required this.subtitle,
    required this.child,
    this.height,
    this.trailingMetricLabel,
    this.trailingMetricValue,
    this.onMenuTap,
  });

  final double width;
  final double? height;
  final String title;
  final String subtitle;
  final Widget child;
  final String? trailingMetricLabel;
  final String? trailingMetricValue;
  final VoidCallback? onMenuTap;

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
                      message: 'Open section',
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
