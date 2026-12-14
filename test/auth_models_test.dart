import 'package:catalyst/features/auth/domain/auth_models.dart';
import 'package:catalyst/features/super_admin/domain/visibility_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isVersionLowerThan', () {
    test('detects outdated major/minor/patch versions', () {
      expect(isVersionLowerThan('1.0.0', '1.0.1'), isTrue);
      expect(isVersionLowerThan('1.2.9', '1.3.0'), isTrue);
      expect(isVersionLowerThan('1.9.9', '2.0.0'), isTrue);
      expect(isVersionLowerThan('1.0.0+12', '1.0.1'), isTrue);
    });

    test('accepts equal or newer versions', () {
      expect(isVersionLowerThan('1.0.0', '1.0.0'), isFalse);
      expect(isVersionLowerThan('1.1.0', '1.0.5'), isFalse);
      expect(isVersionLowerThan('2.0.0', '1.9.9'), isFalse);
    });
  });

  group('BootStatus maintenance & role parsing', () {
    test('global maintenance blocks non-super-admins but allows super_admin', () {
      const studentBoot = BootStatus(
        authenticated: true,
        role: 'student',
        schoolId: 'sch-1',
        globalMaintenance: true,
        globalMessage: 'DB upgrade',
      );
      expect(studentBoot.isBlockedByMaintenance, isTrue);
      expect(studentBoot.activeMaintenanceMessage, 'DB upgrade');

      const superBoot = BootStatus(
        authenticated: true,
        role: 'super_admin',
        globalMaintenance: true,
      );
      expect(superBoot.isBlockedByMaintenance, isFalse);
    });

    test('per-school maintenance or suspended status blocks school users', () {
      const maintBoot = BootStatus(
        authenticated: true,
        role: 'school_admin',
        schoolId: 'sch-1',
        schoolMaintenance: true,
        schoolMessage: 'School audit',
      );
      expect(maintBoot.isBlockedByMaintenance, isTrue);
      expect(maintBoot.activeMaintenanceMessage, 'School audit');

      const suspendedBoot = BootStatus(
        authenticated: true,
        role: 'faculty',
        schoolId: 'sch-1',
        schoolStatus: 'suspended',
      );
      expect(suspendedBoot.isBlockedByMaintenance, isTrue);
    });

    test('parses school_flags for module toggles with safe true defaults', () {
      const defaults = BootStatus(authenticated: true, role: 'student');
      expect(defaults.omrEnabled, isTrue);
      expect(defaults.aiEnabled, isTrue);
      expect(defaults.quizzesEnabled, isTrue);
      expect(defaults.feesEnabled, isTrue);
      expect(defaults.certificatesEnabled, isTrue);
      expect(defaults.admissionsEnabled, isTrue);
      expect(defaults.hostelEnabled, isTrue);
      expect(defaults.transportEnabled, isTrue);
      expect(defaults.libraryEnabled, isTrue);
      expect(defaults.placementsEnabled, isTrue);

      final parsed = BootStatus.fromJson({
        'authenticated': true,
        'role': 'faculty',
        'school_id': 'sch-1',
        'school_flags': {
          'omr_enabled': false,
          'ai_enabled': false,
          'quizzes_enabled': true,
          'fees_enabled': false,
          'certificates_enabled': true,
          'admissions_enabled': false,
          'hostel_enabled': true,
          'transport_enabled': false,
          'library_enabled': true,
          'placements_enabled': false,
        },
      });
      expect(parsed.omrEnabled, isFalse);
      expect(parsed.aiEnabled, isFalse);
      expect(parsed.quizzesEnabled, isTrue);
      expect(parsed.feesEnabled, isFalse);
      expect(parsed.certificatesEnabled, isTrue);
      expect(parsed.admissionsEnabled, isFalse);
      expect(parsed.hostelEnabled, isTrue);
      expect(parsed.transportEnabled, isFalse);
      expect(parsed.libraryEnabled, isTrue);
      expect(parsed.placementsEnabled, isFalse);
    });

    test('fromServerPayload parses single-college institution and school metadata', () {
      final unbootstrapped = BootStatus.fromServerPayload({
        'bootstrapped': false,
        'institution': {'name': 'Godavari Global University', 'short_code': 'GGU', 'pin_length': 10},
      });
      expect(unbootstrapped.bootstrapped, isFalse);
      expect(unbootstrapped.institutionShortCode, 'GGU');

      final adminBoot = BootStatus.fromServerPayload({
        'bootstrapped': true,
        'institution': {'name': 'Godavari Global University', 'short_code': 'GGU', 'pin_length': 10},
        'institution_settings': {'maintenance_enabled': false, 'require_super_admin_result_approval': true},
        'caller_profile': {'id': 'u1', 'role': 'school_admin', 'school_id': 'sch-1', 'full_name': 'Dean'},
        'caller_school': {'id': 'sch-1', 'name': 'School of CSE', 'code': 'scse', 'status': 'active', 'omr_enabled': true},
      });
      expect(adminBoot.parsedRole, UserRole.schoolAdmin);
      expect(adminBoot.schoolCode, 'scse');
      expect(adminBoot.requireSuperAdminResultApproval, isTrue);
    });
  });

  group('Super Admin Show / Hide visibility & route gating', () {
    test('enforces global module hides, per-role hides & school overrides', () {
      final studentBoot = BootStatus.fromServerPayload({
        'bootstrapped': true,
        'institution': {'name': 'GGU', 'short_code': 'GGU', 'pin_length': 10},
        'institution_settings': {
          'visibility_controls_json': {
            'modules': {
              'hostel': false,
              'transport': true,
              'library': true,
            },
            'role_hidden': {
              'student': ['library'],
              'faculty': ['fees'],
            },
            'feature_switches': {
              'allow_student_ai_chat': false,
              'show_fee_dues_banner': true,
            },
          },
        },
        'caller_profile': {
          'id': 'stu-1',
          'role': 'student',
          'school_id': 'sch-1',
          'full_name': 'Student One',
        },
        'caller_school': {
          'id': 'sch-1',
          'name': 'SCSE',
          'code': 'scse',
          'status': 'active',
          'transport_enabled': false,
        },
      });

      expect(studentBoot.isModuleVisible('hostel'), isFalse);
      expect(studentBoot.isModuleVisible('library'), isFalse);
      expect(studentBoot.isModuleVisible('transport'), isFalse);
      expect(studentBoot.isModuleVisible('attendance'), isTrue);
      expect(studentBoot.featureSwitch('allow_student_ai_chat'), isFalse);
      expect(studentBoot.featureSwitch('show_fee_dues_banner'), isTrue);

      expect(isRouteVisibleForBoot('/student/ai-prep', studentBoot), isFalse);
      expect(isRouteVisibleForBoot('/student/library', studentBoot), isFalse);
      expect(isRouteVisibleForBoot('/student/hostel', studentBoot), isFalse);
      expect(isRouteVisibleForBoot('/student/attendance', studentBoot), isTrue);

      final superAdminBoot = studentBoot.copyWith(role: 'super_admin');
      expect(superAdminBoot.isModuleVisible('hostel'), isTrue);
      expect(isRouteVisibleForBoot('/student/ai-prep', superAdminBoot), isTrue);
    });
  });
}
