import 'package:catalyst/features/auth/domain/auth_models.dart';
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
        collegeId: 'col-1',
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

    test('per-college maintenance or suspended status blocks college users', () {
      const maintBoot = BootStatus(
        authenticated: true,
        role: 'college_admin',
        collegeId: 'col-1',
        collegeMaintenance: true,
        collegeMessage: 'College audit',
      );
      expect(maintBoot.isBlockedByMaintenance, isTrue);
      expect(maintBoot.activeMaintenanceMessage, 'College audit');

      const suspendedBoot = BootStatus(
        authenticated: true,
        role: 'faculty',
        collegeId: 'col-1',
        collegeStatus: 'suspended',
      );
      expect(suspendedBoot.isBlockedByMaintenance, isTrue);
    });

    test('parses college_flags for module toggles with safe true defaults', () {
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
        'college_id': 'col-1',
        'college_flags': {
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
  });
}
