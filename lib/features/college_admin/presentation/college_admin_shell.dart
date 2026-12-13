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
import '../../auth/presentation/auth_controller.dart';
import '../../shared/data/shared_repository.dart';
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
        icon: LucideIcons.layoutDashboard,
        route: '/college-admin',
        group: 'Overview',
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Announcements',
        icon: LucideIcons.megaphone,
        route: '/college-admin/announcements',
        group: 'Overview',
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'Leave Approvals',
        icon: LucideIcons.calendarOff,
        route: '/college-admin/leaves',
        group: 'Overview',
        accentColor: ShadcnColors.amber,
      ),
      if (boot?.admissionsEnabled ?? true)
        const CatalystNavDestination(
          label: 'Online Admissions',
          icon: LucideIcons.userPlus,
          route: '/college-admin/admissions',
          group: 'Admissions & People',
          accentColor: ShadcnColors.emerald,
        ),
      const CatalystNavDestination(
        label: 'Students Directory',
        icon: LucideIcons.graduationCap,
        route: '/college-admin/people',
        group: 'Admissions & People',
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Faculty & Roles',
        icon: LucideIcons.briefcase,
        route: '/college-admin/faculty',
        group: 'Admissions & People',
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Bulk CSV Import',
        icon: LucideIcons.upload,
        route: '/college-admin/import',
        group: 'Admissions & People',
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Promote & Audit',
        icon: LucideIcons.arrowUpCircle,
        route: '/college-admin/promotion',
        group: 'Admissions & People',
        accentColor: ShadcnColors.teal,
      ),
      CatalystNavDestination(
        label: 'Years & Terms',
        icon: LucideIcons.calendarRange,
        route: '/college-admin/academics',
        group: 'Academics & Schedule',
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Depts & Programs',
        icon: LucideIcons.layers,
        route: '/college-admin/departments',
        group: 'Academics & Schedule',
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Classes & Rooms',
        icon: LucideIcons.doorOpen,
        route: '/college-admin/classes',
        group: 'Academics & Schedule',
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Subjects & Syllabus',
        icon: LucideIcons.bookOpen,
        route: '/college-admin/subjects',
        group: 'Academics & Schedule',
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Program Curriculum',
        icon: LucideIcons.listTree,
        route: '/college-admin/curriculum',
        group: 'Academics & Schedule',
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Teaching Assignments',
        icon: LucideIcons.gitMerge,
        route: '/college-admin/teaching-map',
        group: 'Academics & Schedule',
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Timetable Builder',
        icon: LucideIcons.calendarClock,
        route: '/college-admin/timetable-attendance',
        group: 'Academics & Schedule',
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Substitutions',
        icon: LucideIcons.arrowLeftRight,
        route: '/college-admin/substitutions',
        group: 'Academics & Schedule',
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'Period Slots',
        icon: LucideIcons.clock,
        route: '/college-admin/period-slots',
        group: 'Academics & Schedule',
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Attendance & Defaulters',
        icon: LucideIcons.userCheck,
        route: '/college-admin/attendance-overview',
        group: 'Academics & Schedule',
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Corrections Queue',
        icon: LucideIcons.clipboardPen,
        route: '/college-admin/attendance-corrections',
        group: 'Academics & Schedule',
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Calendar & Holidays',
        icon: LucideIcons.calendarDays,
        route: '/college-admin/calendar',
        group: 'Academics & Schedule',
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Exams & Validation',
        icon: LucideIcons.clipboardCheck,
        route: '/college-admin/exams-ops',
        group: 'Exams, Fees & Certs',
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Results & Revaluation',
        icon: LucideIcons.chartColumn,
        route: '/college-admin/results',
        group: 'Exams, Fees & Certs',
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Seating & Backlogs',
        icon: LucideIcons.grid2x2,
        route: '/college-admin/seating',
        group: 'Exams, Fees & Certs',
        accentColor: ShadcnColors.violet,
      ),
      if (boot?.feesEnabled ?? true)
        const CatalystNavDestination(
          label: 'Fees & Receipts',
          icon: LucideIcons.indianRupee,
          route: '/college-admin/fees',
          group: 'Exams, Fees & Certs',
          accentColor: ShadcnColors.teal,
        ),
      if (boot?.certificatesEnabled ?? true)
        const CatalystNavDestination(
          label: 'Certificates',
          icon: LucideIcons.award,
          route: '/college-admin/certificates',
          group: 'Exams, Fees & Certs',
          accentColor: ShadcnColors.amber,
        ),
      const CatalystNavDestination(
        label: 'Assignments',
        icon: LucideIcons.fileCheck2,
        route: '/college-admin/lms',
        group: 'LMS & Mentoring',
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Study Materials',
        icon: LucideIcons.folderOpen,
        route: '/college-admin/materials',
        group: 'LMS & Mentoring',
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Syllabus Progress',
        icon: LucideIcons.listChecks,
        route: '/college-admin/syllabus-progress',
        group: 'LMS & Mentoring',
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Course Registrations',
        icon: LucideIcons.bookMarked,
        route: '/college-admin/course-reg',
        group: 'LMS & Mentoring',
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Mentor Groups',
        icon: LucideIcons.heartHandshake,
        route: '/college-admin/mentoring',
        group: 'LMS & Mentoring',
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Document Requests',
        icon: LucideIcons.fileBadge,
        route: '/college-admin/services',
        group: 'Campus Ecosystem',
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Feedback Surveys',
        icon: LucideIcons.messageSquareHeart,
        route: '/college-admin/surveys',
        group: 'Campus Ecosystem',
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Grievance Helpdesk',
        icon: LucideIcons.lifeBuoy,
        route: '/college-admin/helpdesk',
        group: 'Campus Ecosystem',
        accentColor: ShadcnColors.orange,
      ),
      if (boot?.hostelEnabled ?? true) ...[
        const CatalystNavDestination(
          label: 'Hostel & Mess',
          icon: LucideIcons.bedDouble,
          route: '/college-admin/hostel',
          group: 'Campus Ecosystem',
          accentColor: ShadcnColors.amber,
        ),
        const CatalystNavDestination(
          label: 'Hostel Gate Passes',
          icon: LucideIcons.qrCode,
          route: '/college-admin/gate-pass',
          group: 'Campus Ecosystem',
          accentColor: ShadcnColors.orange,
        ),
        const CatalystNavDestination(
          label: 'Hostel Feedback',
          icon: LucideIcons.messageSquare,
          route: '/college-admin/hostel-feedback',
          group: 'Campus Ecosystem',
          accentColor: ShadcnColors.rose,
        ),
      ],
      if (boot?.transportEnabled ?? true)
        const CatalystNavDestination(
          label: 'Bus & Fleet Routes',
          icon: LucideIcons.bus,
          route: '/college-admin/transport',
          group: 'Campus Ecosystem',
          accentColor: ShadcnColors.cyan,
        ),
      if (boot?.libraryEnabled ?? true)
        const CatalystNavDestination(
          label: 'Library & Books',
          icon: LucideIcons.library,
          route: '/college-admin/library',
          group: 'Campus Ecosystem',
          accentColor: ShadcnColors.indigo,
        ),
      const CatalystNavDestination(
        label: 'Clubs & Events',
        icon: LucideIcons.sparkles,
        route: '/college-admin/clubs-events',
        group: 'Campus Ecosystem',
        accentColor: ShadcnColors.violet,
      ),
      if (boot?.placementsEnabled ?? true)
        const CatalystNavDestination(
          label: 'Placement Cell',
          icon: LucideIcons.briefcase,
          route: '/college-admin/placements',
          group: 'Campus Ecosystem',
          accentColor: ShadcnColors.emerald,
        ),
      const CatalystNavDestination(
        label: 'Scholarships',
        icon: LucideIcons.badgeDollarSign,
        route: '/college-admin/scholarships',
        group: 'Campus Ecosystem',
        accentColor: ShadcnColors.teal,
      ),
      CatalystNavDestination(
        label: l10n.settingsNav,
        icon: LucideIcons.settings,
        route: '/college-admin/settings',
        group: 'System',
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
      userName: boot?.fullName ?? 'College Admin',
      userRoleLabel: collegeProfile?['code']?.toString() ?? 'college_admin',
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
      onOpenNotifications: () => context.push('/notifications'),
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
    final c = context.colors;
    final profileAsync = ref.watch(collegeProfileProvider);
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final depts = ref.watch(departmentsProvider).value ?? [];
    final sections = ref.watch(sectionsProvider).value ?? [];
    final assignments = ref.watch(teachingAssignmentsProvider).value ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: CatalystSpacing.s16,
            runSpacing: CatalystSpacing.s12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profileAsync.value?['name']?.toString() ??
                        'Institution Dashboard',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text(
                    'Code: ${profileAsync.value?['code'] ?? '—'}  |  Attendance Threshold: ${profileAsync.value?['attendance_threshold_pct'] ?? 75}%',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              Wrap(
                spacing: CatalystSpacing.s8,
                children: [
                  CatalystButton(
                    label: 'Setup Wizard',
                    variant: CatalystButtonVariant.secondary,
                    icon: LucideIcons.sparkles,
                    onPressed: profileAsync.hasValue
                        ? () => _openSetupWizard(profileAsync.value!)
                        : null,
                  ),
                  CatalystButton(
                    label: 'Export Data',
                    variant: CatalystButtonVariant.secondary,
                    icon: LucideIcons.download,
                    isLoading: _exporting,
                    onPressed: _exportAllData,
                  ),
                  CatalystButton(
                    label: 'Refresh',
                    variant: CatalystButtonVariant.ghost,
                    icon: LucideIcons.refreshCw,
                    onPressed: () {
                      ref.invalidate(collegeProfileProvider);
                      ref.invalidate(dashboardSummaryProvider);
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s20),
          if (profileAsync.hasValue &&
              profileAsync.value?['setup_completed_at'] == null)
            Padding(
              padding: const EdgeInsets.only(bottom: CatalystSpacing.s20),
              child: CatalystCard(
                child: Wrap(
                  spacing: CatalystSpacing.s16,
                  runSpacing: CatalystSpacing.s12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(LucideIcons.rocket, color: c.accent, size: 22),
                        const SizedBox(width: CatalystSpacing.s12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Finish your college initial setup',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              'Configure academic year, first department, program, and attendance policy.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                    CatalystButton(
                      label: 'Launch Wizard',
                      onPressed: () => _openSetupWizard(profileAsync.value!),
                    ),
                  ],
                ),
              ),
            ),
          summaryAsync.when(
            loading: () => const CatalystLoadingState(
                message: 'Loading live campus counters...'),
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
                    label: 'Active Students',
                    value: '${stats['total_students'] ?? 0}',
                    comparison: 'Enrolled across sections',
                    icon: LucideIcons.graduationCap,
                    accentColor: ShadcnColors.indigo,
                  ),
                ),
                SizedBox(
                  width: 240,
                  child: CatalystStatMetric(
                    label: 'Faculty Members',
                    value: '${stats['total_faculty'] ?? 0}',
                    comparison: '${assignments.length} subject mappings',
                    icon: LucideIcons.briefcase,
                    accentColor: ShadcnColors.violet,
                  ),
                ),
                SizedBox(
                  width: 240,
                  child: CatalystStatMetric(
                    label: 'Published Exams',
                    value: '${stats['published_exams'] ?? 0}',
                    comparison: 'Total classes: ${stats['total_classes'] ?? 0}',
                    icon: LucideIcons.clipboardCheck,
                    accentColor: ShadcnColors.blue,
                  ),
                ),
                SizedBox(
                  width: 240,
                  child: CatalystStatMetric(
                    label: 'Pending Leave Queue',
                    value: '${stats['pending_leaves'] ?? 0}',
                    comparison:
                        'Marks queue: ${stats['pending_marks_validation'] ?? 0} | Reval: ${stats['pending_revaluations'] ?? 0}',
                    comparisonColor: (stats['pending_leaves'] ?? 0) > 0
                        ? c.warning
                        : c.success,
                    icon: LucideIcons.calendarOff,
                    accentColor: ShadcnColors.amber,
                  ),
                ),
                SizedBox(
                  width: 240,
                  child: CatalystStatMetric(
                    label: 'Pending Fee Dues',
                    value:
                        'INR ${((stats['total_fee_dues'] as num?)?.toDouble() ?? 0).toStringAsFixed(0)}',
                    comparison:
                        'Corrections queue: ${stats['pending_corrections'] ?? 0}',
                    icon: LucideIcons.indianRupee,
                    accentColor: ShadcnColors.teal,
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
                Text('Institutional Data Quality Checklist',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: CatalystSpacing.s12),
                _QualityRow(
                  label: 'Departments configured',
                  ok: depts.isNotEmpty,
                  detail: '${depts.length} departments',
                  onFix: () => context.go('/college-admin/academics'),
                ),
                _QualityRow(
                  label: 'Sections created',
                  ok: sections.isNotEmpty,
                  detail: '${sections.length} sections',
                  onFix: () => context.go('/college-admin/academics'),
                ),
                _QualityRow(
                  label: 'Faculty-subject teaching assignments mapped',
                  ok: assignments.isNotEmpty,
                  detail: '${assignments.length} active mappings',
                  onFix: () => context.go('/college-admin/academics'),
                ),
                const SizedBox(height: CatalystSpacing.s16),
                Wrap(
                  spacing: CatalystSpacing.s12,
                  runSpacing: CatalystSpacing.s8,
                  children: [
                    CatalystButton(
                      label: 'Manage Academics',
                      variant: CatalystButtonVariant.secondary,
                      onPressed: () => context.go('/college-admin/academics'),
                    ),
                    CatalystButton(
                      label: 'People & Bulk Import',
                      variant: CatalystButtonVariant.secondary,
                      onPressed: () => context.go('/college-admin/people'),
                    ),
                    CatalystButton(
                      label: 'Timetable & Defaulters',
                      variant: CatalystButtonVariant.secondary,
                      onPressed: () =>
                          context.go('/college-admin/timetable-attendance'),
                    ),
                    CatalystButton(
                      label: 'Exams, Fees & Certificates',
                      onPressed: () => context.go('/college-admin/exams-ops'),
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

class _QualityRow extends StatelessWidget {
  const _QualityRow({
    required this.label,
    required this.ok,
    required this.detail,
    required this.onFix,
  });

  final String label;
  final bool ok;
  final String detail;
  final VoidCallback onFix;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: CatalystSpacing.s8),
      child: Row(
        children: [
          Icon(
            ok ? LucideIcons.circleCheck : LucideIcons.circleAlert,
            size: 18,
            color: ok ? c.success : c.warning,
          ),
          const SizedBox(width: CatalystSpacing.s12),
          Expanded(
            child: Text('$label ($detail)',
                style: Theme.of(context).textTheme.bodyMedium),
          ),
          CatalystButton(
            label: ok ? 'Inspect' : 'Fix',
            variant: CatalystButtonVariant.ghost,
            size: CatalystButtonSize.compact,
            onPressed: onFix,
          ),
        ],
      ),
    );
  }
}
