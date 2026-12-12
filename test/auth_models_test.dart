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
  });
}
