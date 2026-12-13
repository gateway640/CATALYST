import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/attendance/presentation/faculty_attendance_screen.dart';
import '../../features/auth/domain/auth_models.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/consent_screen.dart';
import '../../features/auth/presentation/dedicated_auth_screen.dart';
import '../../features/auth/presentation/force_password_change_screen.dart';
import '../../features/auth/presentation/maintenance_screen.dart';
import '../../features/auth/presentation/system_gate_screens.dart';
import '../../features/college_admin/presentation/academics_config_screen.dart';
import '../../features/college_admin/presentation/admin_college_settings_screen.dart';
import '../../features/college_admin/presentation/admin_exams_ops_screen.dart';
import '../../features/college_admin/presentation/admin_timetable_attendance_screen.dart';
import '../../features/college_admin/presentation/college_admin_shell.dart';
import '../../features/college_admin/presentation/people_directory_screens.dart';
import '../../features/ecosystem/presentation/academic_lms_screen.dart';
import '../../features/ecosystem/presentation/admissions_screen.dart';
import '../../features/ecosystem/presentation/campus_library_screen.dart';
import '../../features/ecosystem/presentation/hostel_transport_screen.dart';
import '../../features/ecosystem/presentation/student_services_screen.dart';
import '../../features/exams/presentation/ai_exam_prep_screen.dart';
import '../../features/exams/presentation/faculty_exams_screen.dart';
import '../../features/exams/presentation/instant_omr_screen.dart';
import '../../features/faculty/presentation/faculty_shell.dart';
import '../../features/faculty/presentation/faculty_teaching_screen.dart';
import '../../features/operations/presentation/operations_screens.dart';
import '../../features/shared/presentation/account_settings_screen.dart';
import '../../features/shared/presentation/announcements_screen.dart';
import '../../features/shared/presentation/leave_screen.dart';
import '../../features/shared/presentation/notifications_screen.dart';
import '../../features/shared/presentation/verify_certificate_screen.dart';
import '../../features/student/presentation/student_academics_screen.dart';
import '../../features/student/presentation/student_profile_screen.dart';
import '../../features/student/presentation/student_shell.dart';
import '../../features/super_admin/presentation/super_admin_audit_screen.dart';
import '../../features/super_admin/presentation/super_admin_colleges_screen.dart';
import '../../features/super_admin/presentation/super_admin_controller.dart';
import '../../features/super_admin/presentation/super_admin_dashboard_screen.dart';
import '../../features/super_admin/presentation/super_admin_maintenance_screen.dart';
import '../../features/super_admin/presentation/super_admin_settings_screen.dart';
import '../../features/super_admin/presentation/super_admin_shell.dart';
import '../../features/super_admin/presentation/super_admin_users_screen.dart';

bool _isSharedUtilityPath(String path) =>
    path == '/privacy' ||
    path == '/admissions' ||
    path == '/notifications' ||
    path.startsWith('/verify-certificate');

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshListenable = ref.watch(routerRefreshProvider);

  return GoRouter(
    initialLocation: '/boot',
    refreshListenable: refreshListenable,
    redirect: (BuildContext context, GoRouterState state) {
      final path = state.uri.path;
      final bootAsync = ref.read(bootControllerProvider);
      final currentVersion = ref.read(appVersionProvider).value ?? '1.0.0';
      final impersonation = ref.read(impersonationProvider);

      if (bootAsync.isLoading && !bootAsync.hasValue) {
        return path == '/boot' ? null : '/boot';
      }
      if (bootAsync.hasError && !bootAsync.hasValue) {
        return path == '/boot-error' ? null : '/boot-error';
      }

      final boot = bootAsync.value!;

      // 1. Minimum app version gate
      if (isVersionLowerThan(currentVersion, boot.minAppVersion)) {
        return path == '/force-update' ? null : '/force-update';
      }

      // 2. Maintenance gate (Super Admin stays operational)
      if (boot.isBlockedByMaintenance) {
        return path == '/maintenance' ? null : '/maintenance';
      }

      // 3. Public routes when unauthenticated
      if (!boot.authenticated) {
        if (path.startsWith('/login') ||
            path == '/privacy' ||
            path == '/admissions' ||
            path.startsWith('/verify-certificate')) {
          return null;
        }
        return '/login/student';
      }

      // 4. Account status check
      if (boot.isAccountBlocked) {
        return path == '/account-blocked' ? null : '/account-blocked';
      }

      // 5. Forced first-login password change
      if (boot.mustChangePassword) {
        return path == '/force-password-change'
            ? null
            : '/force-password-change';
      }

      // 6. Privacy & student data consent
      if (!boot.consentAccepted) {
        return path == '/consent' || path == '/privacy' ? null : '/consent';
      }

      // 7. Role-based routing
      final role = boot.parsedRole!;
      final homeRoute = switch (role) {
        UserRole.superAdmin => '/super-admin',
        UserRole.collegeAdmin => '/college-admin',
        UserRole.faculty => '/faculty',
        UserRole.student => '/student',
      };

      const gateRoutes = {
        '/boot',
        '/boot-error',
        '/login',
        '/login/staff',
        '/login/super-admin',
        '/login/college-admin',
        '/login/faculty',
        '/login/student',
        '/maintenance',
        '/force-update',
        '/account-blocked',
        '/force-password-change',
        '/consent',
      };

      if (gateRoutes.contains(path)) {
        return homeRoute;
      }

      if (_isSharedUtilityPath(path)) {
        return null;
      }

      // Allow Super Admin read-only impersonation of College Admin shell
      if (role == UserRole.superAdmin &&
          impersonation != null &&
          path.startsWith('/college-admin')) {
        return null;
      }

      // Prevent cross-role route access
      if (role == UserRole.superAdmin && !path.startsWith('/super-admin')) {
        return '/super-admin';
      }
      if (role == UserRole.collegeAdmin && !path.startsWith('/college-admin')) {
        return '/college-admin';
      }
      if (role == UserRole.faculty && !path.startsWith('/faculty')) {
        return '/faculty';
      }
      if (role == UserRole.student && !path.startsWith('/student')) {
        return '/student';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/boot',
        builder: (_, _) => const BootLoadingScreen(),
      ),
      GoRoute(
        path: '/boot-error',
        builder: (ctx, _) => Consumer(
          builder: (_, ref, _) {
            final err = ref.watch(bootControllerProvider).error;
            return BootErrorScreen(message: err?.toString() ?? 'Unknown error');
          },
        ),
      ),
      GoRoute(
        path: '/login',
        builder: (_, _) =>
            const DedicatedAuthScreen(portalRole: AuthPortalRole.student),
      ),
      GoRoute(
        path: '/login/staff',
        builder: (_, _) =>
            const DedicatedAuthScreen(portalRole: AuthPortalRole.collegeAdmin),
      ),
      GoRoute(
        path: '/login/student',
        builder: (_, _) =>
            const DedicatedAuthScreen(portalRole: AuthPortalRole.student),
      ),
      GoRoute(
        path: '/login/faculty',
        builder: (_, _) =>
            const DedicatedAuthScreen(portalRole: AuthPortalRole.faculty),
      ),
      GoRoute(
        path: '/login/college-admin',
        builder: (_, _) =>
            const DedicatedAuthScreen(portalRole: AuthPortalRole.collegeAdmin),
      ),
      GoRoute(
        path: '/login/super-admin',
        builder: (_, _) =>
            const DedicatedAuthScreen(portalRole: AuthPortalRole.superAdmin),
      ),
      GoRoute(
        path: '/privacy',
        builder: (_, _) => const PrivacyTermsScreen(),
      ),
      GoRoute(
        path: '/admissions',
        builder: (_, _) => const PublicAdmissionScreen(),
      ),
      GoRoute(
        path: '/verify-certificate',
        builder: (_, _) => const VerifyCertificateScreen(),
      ),
      GoRoute(
        path: '/verify-certificate/:token',
        builder: (_, state) => VerifyCertificateScreen(
          initialToken: state.pathParameters['token'],
        ),
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, _) => Scaffold(
          appBar: AppBar(title: const Text('Notifications Inbox')),
          body: const SafeArea(child: NotificationsInboxScreen()),
        ),
      ),
      GoRoute(
        path: '/maintenance',
        builder: (_, _) => const MaintenanceScreen(),
      ),
      GoRoute(
        path: '/force-update',
        builder: (_, _) => const ForceUpdateScreen(),
      ),
      GoRoute(
        path: '/account-blocked',
        builder: (_, _) => const AccountBlockedScreen(),
      ),
      GoRoute(
        path: '/force-password-change',
        builder: (_, _) => const ForcePasswordChangeScreen(),
      ),
      GoRoute(
        path: '/consent',
        builder: (_, _) => const ConsentScreen(),
      ),
      ShellRoute(
        builder: (_, state, child) => SuperAdminShell(
          location: state.uri.path,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/super-admin',
            builder: (_, _) => const SuperAdminDashboardScreen(),
          ),
          GoRoute(
            path: '/super-admin/colleges',
            builder: (_, _) => const SuperAdminCollegesScreen(),
          ),
          GoRoute(
            path: '/super-admin/users',
            builder: (_, _) => const SuperAdminUsersScreen(),
          ),
          GoRoute(
            path: '/super-admin/maintenance',
            builder: (_, _) => const SuperAdminMaintenanceScreen(),
          ),
          GoRoute(
            path: '/super-admin/audit',
            builder: (_, _) => const SuperAdminAuditScreen(),
          ),
          GoRoute(
            path: '/super-admin/settings',
            builder: (_, _) => const SuperAdminSettingsScreen(),
          ),
        ],
      ),
      ShellRoute(
        builder: (_, state, child) => CollegeAdminShell(
          location: state.uri.path,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/college-admin',
            builder: (_, _) => const CollegeAdminDashboardScreen(),
          ),
          GoRoute(
            path: '/college-admin/announcements',
            builder: (_, _) => const SharedAnnouncementsScreen(),
          ),
          GoRoute(
            path: '/college-admin/notices-leave',
            redirect: (_, _) => '/college-admin/announcements',
          ),
          GoRoute(
            path: '/college-admin/leaves',
            builder: (_, _) => const LeaveManagementScreen(canApprove: true),
          ),
          GoRoute(
            path: '/college-admin/admissions',
            builder: (_, _) => const PeopleManagementScreen(
              initialTab: 4,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/people',
            builder: (_, _) => const PeopleManagementScreen(
              initialTab: 0,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/faculty',
            builder: (_, _) => const PeopleManagementScreen(
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/import',
            builder: (_, _) => const PeopleManagementScreen(
              initialTab: 2,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/promotion',
            builder: (_, _) => const PeopleManagementScreen(
              initialTab: 3,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/academics',
            builder: (_, _) => const AcademicsConfigScreen(
              initialTab: 0,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/departments',
            builder: (_, _) => const AcademicsConfigScreen(
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/classes',
            builder: (_, _) => const AcademicsConfigScreen(
              initialTab: 2,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/curriculum',
            builder: (_, _) => const AcademicsConfigScreen(
              initialTab: 3,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/subjects',
            builder: (_, _) => const AcademicsConfigScreen(
              initialTab: 4,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/teaching-map',
            builder: (_, _) => const AcademicsConfigScreen(
              initialTab: 5,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/calendar',
            builder: (_, _) => const AcademicsConfigScreen(
              initialTab: 6,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/timetable-attendance',
            builder: (_, _) => const AdminTimetableAttendanceScreen(
              initialTab: 0,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/substitutions',
            builder: (_, _) => const AdminTimetableAttendanceScreen(
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/period-slots',
            builder: (_, _) => const AdminTimetableAttendanceScreen(
              initialTab: 2,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/attendance-overview',
            builder: (_, _) => const AdminTimetableAttendanceScreen(
              initialTab: 3,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/attendance-corrections',
            builder: (_, _) => const AdminTimetableAttendanceScreen(
              initialTab: 4,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/exams-ops',
            builder: (_, _) => const AdminExamsOpsScreen(
              initialTab: 0,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/results',
            builder: (_, _) => const AdminExamsOpsScreen(
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/fees',
            builder: (_, _) => const AdminExamsOpsScreen(
              initialTab: 2,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/certificates',
            builder: (_, _) => const AdminExamsOpsScreen(
              initialTab: 3,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/lms',
            builder: (_, _) => const AcademicLmsHubScreen(
              isStaff: true,
              isAdmin: true,
              initialTab: 0,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/materials',
            builder: (_, _) => const AcademicLmsHubScreen(
              isStaff: true,
              isAdmin: true,
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/syllabus-progress',
            builder: (_, _) => const AcademicLmsHubScreen(
              isStaff: true,
              isAdmin: true,
              initialTab: 2,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/course-reg',
            builder: (_, _) => const AcademicLmsHubScreen(
              isStaff: true,
              isAdmin: true,
              initialTab: 3,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/mentoring',
            builder: (_, _) => const AcademicLmsHubScreen(
              isStaff: true,
              isAdmin: true,
              initialTab: 4,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/services',
            builder: (_, _) => const StudentServicesHubScreen(
              isStaff: true,
              isAdmin: true,
              initialTab: 0,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/surveys',
            builder: (_, _) => const StudentServicesHubScreen(
              isStaff: true,
              isAdmin: true,
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/helpdesk',
            builder: (_, _) => const StudentServicesHubScreen(
              isStaff: true,
              isAdmin: true,
              initialTab: 2,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/seating',
            builder: (_, _) => const StudentServicesHubScreen(
              isStaff: true,
              isAdmin: true,
              initialTab: 3,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/hostel',
            builder: (_, _) => const HostelTransportHubScreen(
              isStaff: true,
              isAdmin: true,
              initialTab: 0,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/gate-pass',
            builder: (_, _) => const HostelTransportHubScreen(
              isStaff: true,
              isAdmin: true,
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/hostel-feedback',
            builder: (_, _) => const HostelTransportHubScreen(
              isStaff: true,
              isAdmin: true,
              initialTab: 2,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/transport',
            builder: (_, _) => const HostelTransportHubScreen(
              isStaff: true,
              isAdmin: true,
              initialTab: 3,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/library',
            builder: (_, _) => const CampusLibraryHubScreen(
              isStaff: true,
              isAdmin: true,
              initialTab: 0,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/clubs-events',
            builder: (_, _) => const CampusLibraryHubScreen(
              isStaff: true,
              isAdmin: true,
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/placements',
            builder: (_, _) => const CampusLibraryHubScreen(
              isStaff: true,
              isAdmin: true,
              initialTab: 2,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/scholarships',
            builder: (_, _) => const CampusLibraryHubScreen(
              isStaff: true,
              isAdmin: true,
              initialTab: 3,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/college-admin/settings',
            builder: (_, _) => const AdminCollegeSettingsScreen(),
          ),
        ],
      ),
      ShellRoute(
        builder: (_, state, child) => FacultyShell(
          location: state.uri.path,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/faculty',
            builder: (_, _) => const FacultyDashboardScreen(),
          ),
          GoRoute(
            path: '/faculty/attendance',
            builder: (_, state) => FacultyAttendanceScreen(
              initialSectionId: state.uri.queryParameters['sectionId'],
              initialSubjectId: state.uri.queryParameters['subjectId'],
              initialTab: 0,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/attendance-history',
            builder: (_, _) => const FacultyAttendanceScreen(
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/teaching',
            builder: (_, _) => const FacultyTeachingScreen(
              initialTab: 0,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/question-bank',
            builder: (_, _) => const FacultyTeachingScreen(
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/model-papers',
            builder: (_, _) => const FacultyTeachingScreen(
              initialTab: 2,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/quizzes',
            builder: (_, _) => const FacultyTeachingScreen(
              initialTab: 3,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/assignments',
            builder: (_, _) => const AcademicLmsHubScreen(
              isStaff: true,
              initialTab: 0,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/materials',
            builder: (_, _) => const AcademicLmsHubScreen(
              isStaff: true,
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/syllabus',
            builder: (_, _) => const AcademicLmsHubScreen(
              isStaff: true,
              initialTab: 2,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/courses',
            builder: (_, _) => const AcademicLmsHubScreen(
              isStaff: true,
              initialTab: 3,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/mentees',
            builder: (_, _) => const AcademicLmsHubScreen(
              isStaff: true,
              initialTab: 4,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/exams',
            builder: (_, _) => const FacultyExamsScreen(
              initialTab: 0,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/omr',
            builder: (_, _) => const FacultyExamsScreen(
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/omr/instant',
            builder: (_, _) => const InstantOmrScanScreen(),
          ),
          GoRoute(
            path: '/faculty/notices',
            builder: (_, _) => const SharedAnnouncementsScreen(),
          ),
          GoRoute(
            path: '/faculty/leaves',
            builder: (_, _) => const LeaveManagementScreen(canApprove: true),
          ),
          GoRoute(
            path: '/faculty/surveys',
            builder: (_, _) => const StudentServicesHubScreen(
              isStaff: true,
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/helpdesk',
            builder: (_, _) => const StudentServicesHubScreen(
              isStaff: true,
              initialTab: 2,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/services',
            builder: (_, _) => const StudentServicesHubScreen(
              isStaff: true,
              initialTab: 3,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/hostel',
            builder: (_, _) => const HostelTransportHubScreen(
              isStaff: true,
              initialTab: 0,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/campus',
            builder: (_, _) => const HostelTransportHubScreen(
              isStaff: true,
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/hostel-feedback',
            builder: (_, _) => const HostelTransportHubScreen(
              isStaff: true,
              initialTab: 2,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/transport',
            builder: (_, _) => const HostelTransportHubScreen(
              isStaff: true,
              initialTab: 3,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/library',
            builder: (_, _) => const CampusLibraryHubScreen(
              isStaff: true,
              initialTab: 0,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/clubs',
            builder: (_, _) => const CampusLibraryHubScreen(
              isStaff: true,
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/faculty/settings',
            builder: (_, _) => const AccountSettingsScreen(),
          ),
        ],
      ),
      ShellRoute(
        builder: (_, state, child) => StudentShell(
          location: state.uri.path,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/student',
            builder: (_, _) => const StudentDashboardScreen(),
          ),
          GoRoute(
            path: '/student/attendance',
            builder: (_, _) => const StudentAttendanceTimetableScreen(
              initialTab: 0,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/timetable',
            builder: (_, _) => const StudentAttendanceTimetableScreen(
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/academics',
            builder: (_, _) => const StudentExamsQuizzesScreen(
              initialTab: 0,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/hall-ticket',
            builder: (_, _) => const StudentExamsQuizzesScreen(
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/model-papers',
            builder: (_, _) => const StudentExamsQuizzesScreen(
              initialTab: 2,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/quizzes',
            builder: (_, _) => const StudentExamsQuizzesScreen(
              initialTab: 3,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/ai-prep',
            builder: (_, _) => const AiExamPrepScreen(),
          ),
          GoRoute(
            path: '/student/lms',
            builder: (_, _) => const AcademicLmsHubScreen(
              isStaff: false,
              initialTab: 0,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/materials',
            builder: (_, _) => const AcademicLmsHubScreen(
              isStaff: false,
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/syllabus',
            builder: (_, _) => const AcademicLmsHubScreen(
              isStaff: false,
              initialTab: 2,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/courses',
            builder: (_, _) => const AcademicLmsHubScreen(
              isStaff: false,
              initialTab: 3,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/mentor',
            builder: (_, _) => const AcademicLmsHubScreen(
              isStaff: false,
              initialTab: 4,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/hostel',
            builder: (_, _) => const HostelTransportHubScreen(
              isStaff: false,
              initialTab: 0,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/gate-pass',
            builder: (_, _) => const HostelTransportHubScreen(
              isStaff: false,
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/hostel-feedback',
            builder: (_, _) => const HostelTransportHubScreen(
              isStaff: false,
              initialTab: 2,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/transport',
            builder: (_, _) => const HostelTransportHubScreen(
              isStaff: false,
              initialTab: 3,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/library',
            builder: (_, _) => const CampusLibraryHubScreen(
              isStaff: false,
              initialTab: 0,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/clubs',
            builder: (_, _) => const CampusLibraryHubScreen(
              isStaff: false,
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/campus-life',
            builder: (_, _) => const CampusLibraryHubScreen(
              isStaff: false,
              initialTab: 2,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/scholarships',
            builder: (_, _) => const CampusLibraryHubScreen(
              isStaff: false,
              initialTab: 3,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/operations',
            builder: (_, _) => const StudentOperationsHubScreen(
              initialTab: 0,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/certificates',
            builder: (_, _) => const StudentOperationsHubScreen(
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/documents-req',
            builder: (_, _) => const StudentServicesHubScreen(
              isStaff: false,
              initialTab: 0,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/surveys',
            builder: (_, _) => const StudentServicesHubScreen(
              isStaff: false,
              initialTab: 1,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/helpdesk',
            builder: (_, _) => const StudentServicesHubScreen(
              isStaff: false,
              initialTab: 2,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/seating',
            builder: (_, _) => const StudentServicesHubScreen(
              isStaff: false,
              initialTab: 3,
              standaloneSection: true,
            ),
          ),
          GoRoute(
            path: '/student/leave',
            builder: (_, _) => const LeaveManagementScreen(canApprove: false),
          ),
          GoRoute(
            path: '/student/more',
            builder: (_, _) => const SharedAnnouncementsScreen(),
          ),
          GoRoute(
            path: '/student/profile',
            builder: (_, _) => const StudentProfileScreen(),
          ),
          GoRoute(
            path: '/student/settings',
            builder: (_, _) => const AccountSettingsScreen(),
          ),
        ],
      ),
    ],
  );
});
