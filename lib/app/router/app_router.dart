import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/auth_models.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/consent_screen.dart';
import '../../features/auth/presentation/force_password_change_screen.dart';
import '../../features/auth/presentation/dedicated_auth_screen.dart';
import '../../features/auth/presentation/maintenance_screen.dart';
import '../../features/auth/presentation/system_gate_screens.dart';
import '../../features/faculty/presentation/faculty_shell.dart';
import '../../features/student/presentation/student_shell.dart';
import '../../features/attendance/presentation/faculty_attendance_screen.dart';
import '../../features/exams/presentation/ai_exam_prep_screen.dart';
import '../../features/exams/presentation/exam_hub_screen.dart';
import '../../features/operations/presentation/operations_screens.dart';
import '../../features/college_admin/presentation/college_admin_shell.dart';
import '../../features/college_admin/presentation/academics_config_screen.dart';
import '../../features/college_admin/presentation/people_directory_screens.dart';
import '../../features/super_admin/presentation/super_admin_audit_screen.dart';
import '../../features/super_admin/presentation/super_admin_colleges_screen.dart';
import '../../features/super_admin/presentation/super_admin_controller.dart';
import '../../features/super_admin/presentation/super_admin_dashboard_screen.dart';
import '../../features/super_admin/presentation/super_admin_maintenance_screen.dart';
import '../../features/super_admin/presentation/super_admin_settings_screen.dart';
import '../../features/super_admin/presentation/super_admin_shell.dart';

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
        if (path.startsWith('/login') || path.startsWith('/signup') || path == '/privacy') {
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
        '/signup/college-admin',
        '/maintenance',
        '/force-update',
        '/account-blocked',
        '/force-password-change',
        '/consent',
      };

      if (gateRoutes.contains(path)) {
        return homeRoute;
      }

      // Allow Super Admin read-only impersonation of College Admin shell
      if (role == UserRole.superAdmin &&
          impersonation != null &&
          path.startsWith('/college-admin')) {
        return null;
      }

      // Prevent cross-role route access (allow /privacy and /exam for all authenticated roles)
      if (path == '/privacy' || path == '/exam') {
        return null;
      }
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
        builder: (_, _) => const DedicatedAuthScreen(portalRole: AuthPortalRole.student),
      ),
      GoRoute(
        path: '/login/staff',
        builder: (_, _) => const DedicatedAuthScreen(portalRole: AuthPortalRole.collegeAdmin),
      ),
      GoRoute(
        path: '/login/student',
        builder: (_, _) => const DedicatedAuthScreen(portalRole: AuthPortalRole.student),
      ),
      GoRoute(
        path: '/login/faculty',
        builder: (_, _) => const DedicatedAuthScreen(portalRole: AuthPortalRole.faculty),
      ),
      GoRoute(
        path: '/login/college-admin',
        builder: (_, _) => const DedicatedAuthScreen(portalRole: AuthPortalRole.collegeAdmin),
      ),
      GoRoute(
        path: '/login/super-admin',
        builder: (_, _) => const DedicatedAuthScreen(portalRole: AuthPortalRole.superAdmin),
      ),
      GoRoute(
        path: '/signup/college-admin',
        builder: (_, _) => const DedicatedAuthScreen(portalRole: AuthPortalRole.collegeAdmin, isSignUp: true),
      ),
      GoRoute(
        path: '/privacy',
        builder: (_, _) => const PrivacyTermsScreen(),
      ),
      GoRoute(
        path: '/exam',
        builder: (_, _) => const ExamHubScreen(),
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
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            CollegeAdminShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/college-admin',
                builder: (_, _) => const CollegeAdminDashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/college-admin/academics',
                builder: (_, _) => const AcademicsConfigScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/college-admin/faculty',
                builder: (_, _) => const FacultyDirectoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/college-admin/students',
                builder: (_, _) => const StudentDirectoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/college-admin/settings',
                builder: (_, _) => const SuperAdminSettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            FacultyShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/faculty',
                builder: (_, _) => const FacultyDashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/faculty/attendance',
                builder: (_, _) => const FacultyAttendanceScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/faculty/notices',
                builder: (_, _) => const AnnouncementsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/faculty/settings',
                builder: (_, _) => const SuperAdminSettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            StudentShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/student',
                builder: (_, _) => const StudentDashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/student/ai-prep',
                builder: (_, _) => const AiExamPrepScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/student/fees',
                builder: (_, _) => const StudentFeesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/student/notices',
                builder: (_, _) => const AnnouncementsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/student/certificates',
                builder: (_, _) => const StudentCertificatesScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
