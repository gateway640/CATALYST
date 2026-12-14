import 'package:catalyst/core/ui/catalyst_ui.dart';
import 'package:catalyst/features/academic/presentation/academic_providers.dart';
import 'package:catalyst/features/auth/domain/auth_models.dart';
import 'package:catalyst/features/auth/presentation/auth_controller.dart';
import 'package:catalyst/features/super_admin/presentation/principal_school_scope.dart';
import 'package:catalyst/features/super_admin/presentation/super_admin_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeBootController extends BootController {
  _FakeBootController(this._status);
  final BootStatus _status;

  @override
  Future<BootStatus> build() async => _status;
}

void main() {
  test('schoolIdProvider resolves active school cleanly for Principal', () async {
    const superBoot = BootStatus(
      authenticated: true,
      userId: 'sa-1',
      role: 'super_admin',
      fullName: 'Principal Rao',
      profileStatus: 'active',
    );
    final schools = [
      {'id': 'school-a', 'code': 'SOET', 'name': 'School of Engineering'},
      {'id': 'school-b', 'code': 'SOB', 'name': 'School of Business'},
    ];

    final container = ProviderContainer(
      overrides: [
        bootControllerProvider
            .overrideWith(() => _FakeBootController(superBoot)),
        activeSchoolsProvider.overrideWith((ref) async => schools),
      ],
    );
    addTearDown(container.dispose);

    await container.read(bootControllerProvider.future);
    await container.read(activeSchoolsProvider.future);

    // Defaults to first active school when nothing selected yet
    expect(container.read(schoolIdProvider), 'school-a');

    // Switching updates schoolIdProvider immediately
    container
        .read(selectedPrincipalSchoolIdProvider.notifier)
        .selectSchool('school-b');
    expect(container.read(schoolIdProvider), 'school-b');
  });

  test('schoolIdProvider keeps boot.schoolId for School Admin', () async {
    const adminBoot = BootStatus(
      authenticated: true,
      userId: 'adm-1',
      role: 'school_admin',
      schoolId: 'school-own',
      fullName: 'Dean CSE',
      profileStatus: 'active',
    );

    final container = ProviderContainer(
      overrides: [
        bootControllerProvider
            .overrideWith(() => _FakeBootController(adminBoot)),
        activeSchoolsProvider.overrideWith((ref) async => [
              {'id': 'school-a', 'code': 'SOET', 'name': 'School of Engineering'},
            ]),
      ],
    );
    addTearDown(container.dispose);

    await container.read(bootControllerProvider.future);
    container.read(selectedPrincipalSchoolIdProvider.notifier).selectSchool('school-a');
    expect(container.read(schoolIdProvider), 'school-own');
  });

  testWidgets('PrincipalSchoolScope switches schools cleanly at 360 and 1280 widths',
      (tester) async {
    const superBoot = BootStatus(
      authenticated: true,
      userId: 'sa-1',
      role: 'super_admin',
      fullName: 'Principal Rao',
      profileStatus: 'active',
    );
    final schools = [
      {'id': 'school-a', 'code': 'SOET', 'name': 'School of Engineering'},
      {'id': 'school-b', 'code': 'SOB', 'name': 'School of Business'},
    ];

    Future<void> pumpAt(Size size) async {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            bootControllerProvider
                .overrideWith(() => _FakeBootController(superBoot)),
            activeSchoolsProvider.overrideWith((ref) async => schools),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: SizedBox.fromSize(
                size: size,
                child: PrincipalSchoolScope(
                  child: Consumer(
                    builder: (_, ref, _) => Center(
                      child: Text(
                        'Active School: ${ref.watch(schoolIdProvider)}',
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpAt(const Size(360, 780));
    expect(find.text('Active School: school-a'), findsOneWidget);
    expect(find.textContaining('SOET'), findsWidgets);

    await pumpAt(const Size(1280, 800));
    expect(find.text('Active School: school-a'), findsOneWidget);
    expect(find.text('2 Schools'), findsOneWidget);
  });
}
