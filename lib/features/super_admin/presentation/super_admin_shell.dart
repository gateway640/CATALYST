import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/offline/local_database.dart';
import '../../../core/ui/catalyst_ui.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../shared/data/shared_repository.dart';
import '../../shared/presentation/notifications_screen.dart';

class SuperAdminShell extends ConsumerWidget {
  const SuperAdminShell({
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
    final schools = ref.watch(activeSchoolsProvider).value ?? const [];
    final activeSchoolId = ref.watch(schoolIdProvider);
    final activeSchool = schools.cast<Map<String, dynamic>?>().firstWhere(
          (s) => s?['id']?.toString() == activeSchoolId,
          orElse: () => schools.isNotEmpty ? schools.first : null,
        );

    final destinations = [
      CatalystNavDestination(
        label: l10n.dashboardNav,
        subtitle: 'Institution-wide metrics & side-by-side schools comparison',
        icon: LucideIcons.gauge,
        route: '/super-admin',
        group: 'Institution',
        groupIcon: LucideIcons.landmark,
        accentColor: ShadcnColors.blue,
        primaryMobile: true,
      ),
      CatalystNavDestination(
        label: l10n.schoolsNav,
        subtitle:
            'Manage schools, Deans/School Admins, feature switches & quotas',
        icon: LucideIcons.building2,
        route: '/super-admin/schools',
        group: 'Institution',
        groupIcon: LucideIcons.landmark,
        accentColor: ShadcnColors.indigo,
        primaryMobile: true,
      ),
      const CatalystNavDestination(
        label: 'Cross-School & Results',
        subtitle:
            'Approve inter-school transfers, visiting faculty & final result releases',
        icon: LucideIcons.gitCompareArrows,
        route: '/super-admin/approvals',
        group: 'Institution',
        groupIcon: LucideIcons.landmark,
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Institution Users',
        subtitle:
            'Search all accounts across schools and issue password resets',
        icon: LucideIcons.users,
        route: '/super-admin/users',
        group: 'Institution',
        groupIcon: LucideIcons.landmark,
        accentColor: ShadcnColors.violet,
      ),
      CatalystNavDestination(
        label: l10n.maintenanceNav,
        subtitle:
            'Whole-college & per-school Postgres RLS lockout and recovery controls',
        icon: LucideIcons.wrench,
        route: '/super-admin/maintenance',
        group: 'Governance & Policies',
        groupIcon: LucideIcons.settings,
        accentColor: ShadcnColors.amber,
      ),
      CatalystNavDestination(
        label: l10n.auditNav,
        subtitle:
            'Immutable record of school, user, cross-school & impersonation events',
        icon: LucideIcons.fileCheck,
        route: '/super-admin/audit',
        group: 'Governance & Policies',
        groupIcon: LucideIcons.settings,
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Show / Hide Controls',
        subtitle:
            'Show or hide portal modules across students, faculty, admins & schools',
        icon: LucideIcons.slidersHorizontal,
        route: '/super-admin/visibility',
        group: 'Governance & Policies',
        groupIcon: LucideIcons.settings,
        accentColor: ShadcnColors.violet,
        primaryMobile: true,
      ),
      const CatalystNavDestination(
        label: 'College Governance',
        subtitle:
            'Broadcast announcements, college academic calendar, holidays & templates',
        icon: LucideIcons.landmark,
        route: '/super-admin/governance',
        group: 'Governance & Policies',
        groupIcon: LucideIcons.settings,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'College Policies',
        subtitle:
            'College profile, approval rules, login notice & canonical OMR templates',
        icon: LucideIcons.settings,
        route: '/super-admin/settings',
        group: 'Governance & Policies',
        groupIcon: LucideIcons.settings,
        accentColor: ShadcnColors.slate,
      ),
      // --- School-Wise Operations (Principal full access to any School) ---
      const CatalystNavDestination(
        label: 'School Overview',
        subtitle: 'School-wise analytics, setup wizard, export & KPIs',
        icon: LucideIcons.pieChart,
        route: '/super-admin/school/overview',
        group: 'School Dashboard',
        groupIcon: LucideIcons.layoutDashboard,
        accentColor: ShadcnColors.blue,
        primaryMobile: true,
      ),
      const CatalystNavDestination(
        label: 'School Announcements',
        subtitle: 'Post circulars and manage notices for the selected school',
        icon: LucideIcons.megaphone,
        route: '/super-admin/school/announcements',
        group: 'School Dashboard',
        groupIcon: LucideIcons.layoutDashboard,
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'Online Admissions',
        subtitle: 'Review applications, allot sections & enroll admitted students',
        icon: LucideIcons.userPlus,
        route: '/super-admin/school/admissions',
        group: 'Admissions & People',
        groupIcon: LucideIcons.users,
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Students Directory',
        subtitle: 'Create, search, edit, transfer, ID cards & promote students',
        icon: LucideIcons.graduationCap,
        route: '/super-admin/school/people',
        group: 'Admissions & People',
        groupIcon: LucideIcons.users,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Faculty & Roles',
        subtitle: 'Provision faculty accounts, HOD powers & directory management',
        icon: LucideIcons.briefcase,
        route: '/super-admin/school/faculty',
        group: 'Admissions & People',
        groupIcon: LucideIcons.users,
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Bulk CSV Import',
        subtitle: 'Validate and bulk import student & faculty CSV batches',
        icon: LucideIcons.fileUp,
        route: '/super-admin/school/import',
        group: 'Admissions & People',
        groupIcon: LucideIcons.users,
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Promote & Audit',
        subtitle: 'Promote entire batches across years and audit enrollments',
        icon: LucideIcons.trendingUp,
        route: '/super-admin/school/promotion',
        group: 'Admissions & People',
        groupIcon: LucideIcons.users,
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Cross-School Requests',
        subtitle: 'Initiate or manage school-side transfer & shared teaching items',
        icon: LucideIcons.arrowLeftRight,
        route: '/super-admin/school/cross-school',
        group: 'Admissions & People',
        groupIcon: LucideIcons.users,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Years & Terms',
        subtitle: 'Configure school academic years & active term schedule',
        icon: LucideIcons.calendarRange,
        route: '/super-admin/school/academics',
        group: 'Academic Structure',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Depts & Programs',
        subtitle: 'Manage academic departments and degree programs',
        icon: LucideIcons.gitBranch,
        route: '/super-admin/school/departments',
        group: 'Academic Structure',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Classes & Rooms',
        subtitle: 'Create classes, study sections & physical classrooms',
        icon: LucideIcons.doorOpen,
        route: '/super-admin/school/classes',
        group: 'Academic Structure',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Subjects & Syllabus',
        subtitle: 'Maintain subject catalog, credits & unit syllabus topics',
        icon: LucideIcons.bookMarked,
        route: '/super-admin/school/subjects',
        group: 'Academic Structure',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Program Curriculum',
        subtitle: 'Map subjects into program semesters and electives',
        icon: LucideIcons.listTree,
        route: '/super-admin/school/curriculum',
        group: 'Academic Structure',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Teaching Assignments',
        subtitle: 'Assign faculty members to class sections & subjects',
        icon: LucideIcons.userCheck,
        route: '/super-admin/school/teaching-map',
        group: 'Academic Structure',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Calendar & Holidays',
        subtitle: 'School holidays & academic calendar schedule',
        icon: LucideIcons.calendarHeart,
        route: '/super-admin/school/calendar',
        group: 'Academic Structure',
        groupIcon: LucideIcons.bookOpen,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Timetable Builder',
        subtitle: 'Build clash-free weekly timetables for sections & rooms',
        icon: LucideIcons.calendarDays,
        route: '/super-admin/school/timetable-attendance',
        group: 'Timetable & Attendance',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Period Slots',
        subtitle: 'Define daily bell timings and period slots',
        icon: LucideIcons.clock,
        route: '/super-admin/school/period-slots',
        group: 'Timetable & Attendance',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Substitutions',
        subtitle: 'Assign faculty coverage for absent periods cleanly',
        icon: LucideIcons.arrowLeftRight,
        route: '/super-admin/school/substitutions',
        group: 'Timetable & Attendance',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'Attendance & Defaulters',
        subtitle: 'School attendance logs & shortage defaulter reports',
        icon: LucideIcons.checkSquare,
        route: '/super-admin/school/attendance-overview',
        group: 'Timetable & Attendance',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Take Attendance',
        subtitle: 'Mark or update live section attendance on behalf of faculty',
        icon: LucideIcons.userCheck,
        route: '/super-admin/school/take-attendance',
        group: 'Timetable & Attendance',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Corrections Queue',
        subtitle: 'Approve or reject post-lock attendance correction requests',
        icon: LucideIcons.fileEdit,
        route: '/super-admin/school/attendance-corrections',
        group: 'Timetable & Attendance',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Leave Approvals',
        subtitle: 'Review and approve student & faculty leave applications',
        icon: LucideIcons.calendarCheck2,
        route: '/super-admin/school/leaves',
        group: 'Timetable & Attendance',
        groupIcon: LucideIcons.calendarClock,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Exams & Validation',
        subtitle: 'Schedule exams, validate submitted marks & publish results',
        icon: LucideIcons.fileCheck2,
        route: '/super-admin/school/exams-ops',
        group: 'Exams, Marks & OMR',
        groupIcon: LucideIcons.clipboardCheck,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Results & Revaluation',
        subtitle: 'Result analytics, SGPA/CGPA report cards & revaluations',
        icon: LucideIcons.barChart3,
        route: '/super-admin/school/results',
        group: 'Exams, Marks & OMR',
        groupIcon: LucideIcons.clipboardCheck,
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Marks Entry',
        subtitle: 'Enter or review subject exam marks directly',
        icon: LucideIcons.fileSpreadsheet,
        route: '/super-admin/school/marks-entry',
        group: 'Exams, Marks & OMR',
        groupIcon: LucideIcons.clipboardCheck,
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Question Bank & Papers',
        subtitle: 'Curate questions and generate printable normal question papers',
        icon: LucideIcons.fileText,
        route: '/super-admin/school/question-bank',
        group: 'Exams, Marks & OMR',
        groupIcon: LucideIcons.clipboardCheck,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Model Papers',
        subtitle: 'Upload and publish subject model question papers',
        icon: LucideIcons.files,
        route: '/super-admin/school/model-papers',
        group: 'Exams, Marks & OMR',
        groupIcon: LucideIcons.clipboardCheck,
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Quizzes',
        subtitle: 'Create auto-graded timed MCQ quizzes & review analytics',
        icon: LucideIcons.zap,
        route: '/super-admin/school/quizzes',
        group: 'Exams, Marks & OMR',
        groupIcon: LucideIcons.clipboardCheck,
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'OMR Scanner',
        subtitle: 'Configure OMR exams, print sheets & scan answer sheets',
        icon: LucideIcons.scanBarcode,
        route: '/super-admin/school/omr',
        group: 'Exams, Marks & OMR',
        groupIcon: LucideIcons.clipboardCheck,
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Instant OMR Result',
        subtitle: 'Quick OMR setup, key entry & instant batch scanning',
        icon: LucideIcons.sparkles,
        route: '/super-admin/school/omr/instant',
        group: 'Exams, Marks & OMR',
        groupIcon: LucideIcons.clipboardCheck,
        accentColor: ShadcnColors.pink,
      ),
      const CatalystNavDestination(
        label: 'Seating & Backlogs',
        subtitle: 'Hall seating plans, invigilation duties & backlog verification',
        icon: LucideIcons.layoutGrid,
        route: '/super-admin/school/seating',
        group: 'Exams, Marks & OMR',
        groupIcon: LucideIcons.clipboardCheck,
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Assignments',
        subtitle: 'Create assignments and inspect student submissions',
        icon: LucideIcons.clipboardList,
        route: '/super-admin/school/lms',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.library,
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Study Materials',
        subtitle: 'Upload and organize digital study resources',
        icon: LucideIcons.folderOpen,
        route: '/super-admin/school/materials',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.library,
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Syllabus Progress',
        subtitle: 'Track unit completion & hours taught across subjects',
        icon: LucideIcons.bookOpenCheck,
        route: '/super-admin/school/syllabus-progress',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.library,
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Course Registrations',
        subtitle: 'Approve student course & open elective registrations',
        icon: LucideIcons.listChecks,
        route: '/super-admin/school/course-reg',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.library,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Mentor Groups',
        subtitle: 'Manage faculty mentor cohorts & counseling sessions',
        icon: LucideIcons.heartHandshake,
        route: '/super-admin/school/mentoring',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.library,
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Hostel & Mess',
        subtitle: 'Hostel rooms, student allocations & weekly mess menus',
        icon: LucideIcons.utensils,
        route: '/super-admin/school/hostel',
        group: 'Hostel',
        groupIcon: LucideIcons.bedDouble,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Hostel Gate Passes',
        subtitle: 'Approve outing/home gate passes & scan return status',
        icon: LucideIcons.qrCode,
        route: '/super-admin/school/gate-pass',
        group: 'Hostel',
        groupIcon: LucideIcons.bedDouble,
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'Hostel Feedback',
        subtitle: 'Resolve hostel & mess grievances from residents',
        icon: LucideIcons.messageSquare,
        route: '/super-admin/school/hostel-feedback',
        group: 'Hostel',
        groupIcon: LucideIcons.bedDouble,
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Bus & Fleet Routes',
        subtitle: 'Manage campus bus routes, live status & student passes',
        icon: LucideIcons.busFront,
        route: '/super-admin/school/transport',
        group: 'Transport & Campus',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.cyan,
      ),
      const CatalystNavDestination(
        label: 'Library & Books',
        subtitle: 'Catalog books, issue copies & manage returns',
        icon: LucideIcons.bookCopy,
        route: '/super-admin/school/library',
        group: 'Transport & Campus',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Clubs & Events',
        subtitle: 'Manage campus clubs, cultural fests & student RSVPs',
        icon: LucideIcons.sparkles,
        route: '/super-admin/school/clubs-events',
        group: 'Transport & Campus',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.violet,
      ),
      const CatalystNavDestination(
        label: 'Placement Cell',
        subtitle: 'Publish placement drives & track student applications',
        icon: LucideIcons.building,
        route: '/super-admin/school/placements',
        group: 'Transport & Campus',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.emerald,
      ),
      const CatalystNavDestination(
        label: 'Scholarships',
        subtitle: 'Publish scholarship schemes & approve awards',
        icon: LucideIcons.award,
        route: '/super-admin/school/scholarships',
        group: 'Transport & Campus',
        groupIcon: LucideIcons.bus,
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Fees & Receipts',
        subtitle: 'Fee structures, student allocations, dues & receipts',
        icon: LucideIcons.receipt,
        route: '/super-admin/school/fees',
        group: 'Fees & Certificates',
        groupIcon: LucideIcons.wallet,
        accentColor: ShadcnColors.teal,
      ),
      const CatalystNavDestination(
        label: 'Certificates',
        subtitle: 'Issue QR-verified digital certificates & manage revocations',
        icon: LucideIcons.badgeCheck,
        route: '/super-admin/school/certificates',
        group: 'Fees & Certificates',
        groupIcon: LucideIcons.wallet,
        accentColor: ShadcnColors.amber,
      ),
      const CatalystNavDestination(
        label: 'Document Requests',
        subtitle: 'Approve & issue bonafide, TC & study certificate requests',
        icon: LucideIcons.fileText,
        route: '/super-admin/school/services',
        group: 'Services & System',
        groupIcon: LucideIcons.lifeBuoy,
        accentColor: ShadcnColors.blue,
      ),
      const CatalystNavDestination(
        label: 'Feedback Surveys',
        subtitle: 'Create faculty & campus feedback surveys and inspect results',
        icon: LucideIcons.clipboardType,
        route: '/super-admin/school/surveys',
        group: 'Services & System',
        groupIcon: LucideIcons.lifeBuoy,
        accentColor: ShadcnColors.rose,
      ),
      const CatalystNavDestination(
        label: 'Grievance Helpdesk',
        subtitle: 'Resolve student & campus helpdesk support tickets',
        icon: LucideIcons.headphones,
        route: '/super-admin/school/helpdesk',
        group: 'Services & System',
        groupIcon: LucideIcons.lifeBuoy,
        accentColor: ShadcnColors.orange,
      ),
      const CatalystNavDestination(
        label: 'School Settings',
        subtitle: 'Edit selected school contact details, threshold & attendance rules',
        icon: LucideIcons.settings2,
        route: '/super-admin/school/settings',
        group: 'Services & System',
        groupIcon: LucideIcons.lifeBuoy,
        accentColor: ShadcnColors.slate,
      ),
    ];

    final pathOnly = Uri.tryParse(location)?.path ?? location;
    var selectedIndex = destinations.indexWhere((d) => d.route == pathOnly);
    if (selectedIndex < 0) selectedIndex = 0;

    String userEmailOrRole = 'Chairperson / Super Admin';
    try {
      final email = Supabase.instance.client.auth.currentUser?.email;
      if (email != null && email.isNotEmpty) {
        userEmailOrRole = email;
      }
    } catch (_) {}

    final currentDest = destinations[selectedIndex];
    final isSchoolRoute = pathOnly.startsWith('/super-admin/school');
    final instShort = (boot?.institutionShortCode.isNotEmpty == true
            ? boot!.institutionShortCode
            : 'CATALYST')
        .toUpperCase();
    final schCode = (activeSchool?['code'] ?? '').toString().trim().toUpperCase();
    final brandTitle = isSchoolRoute && schCode.isNotEmpty
        ? '$instShort · $schCode | Catalyst'
        : CatalystAdaptiveShell.formatBrandTitle({
            'name': boot?.institutionName ?? 'Catalyst',
            'short_code': boot?.institutionShortCode ?? 'CAT',
          });
    final resolvedSubtitle = isSchoolRoute && activeSchool != null
        ? '${currentDest.group ?? 'School Workspace'} • ${activeSchool['name']}'
        : currentDest.subtitle;

    return CatalystAdaptiveShell(
      title: currentDest.label,
      subtitle: resolvedSubtitle,
      brandTitle: brandTitle,
      brandTooltip: boot?.institutionName ?? 'Catalyst Institution',
      destinations: destinations,
      selectedIndex: selectedIndex,
      onSelectIndex: (idx) => context.go(destinations[idx].route),
      userName: boot?.fullName ?? 'Super Admin',
      userRoleLabel: userEmailOrRole,
      unreadNotificationCount: unread,
      pendingSyncCount: pendingSync,
      onOpenNotifications: () => openNotificationsSidePanel(
        context,
        ref,
        onOpenFullInbox: () => context.push('/notifications'),
      ),
      onOpenSettings: () => context.go('/super-admin/settings'),
      onSignOut: () => ref.read(bootControllerProvider.notifier).signOut(),
      body: child,
    );
  }
}
