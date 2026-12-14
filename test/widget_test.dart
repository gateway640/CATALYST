import 'package:catalyst/core/l10n/app_localizations.dart';
import 'package:catalyst/core/ui/catalyst_ui.dart';
import 'package:catalyst/features/auth/domain/auth_models.dart';
import 'package:catalyst/features/auth/presentation/auth_controller.dart';
import 'package:catalyst/features/auth/presentation/login_screen.dart';
import 'package:catalyst/features/auth/presentation/maintenance_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeBootController extends BootController {
  _FakeBootController(this._status);
  final BootStatus _status;

  @override
  Future<BootStatus> build() async => _status;
}

Widget _appUnderTest(Widget home, BootStatus status) {
  return ProviderScope(
    overrides: [
      bootControllerProvider.overrideWith(() => _FakeBootController(status)),
    ],
    child: MaterialApp(
      theme: buildCatalystTheme(Brightness.light),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: home,
    ),
  );
}

void main() {
  testWidgets('LoginScreen toggles between Staff and Student PIN modes and validates', (tester) async {
    await tester.pumpWidget(_appUnderTest(const LoginScreen(), const BootStatus()));
    await tester.pumpAndSettle();

    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Student PIN'), findsOneWidget);

    await tester.tap(find.text('Student PIN'));
    await tester.pumpAndSettle();

    expect(find.text('Student PIN'), findsWidgets);
    expect(find.text('College code'), findsNothing);
    expect(find.text('Email address'), findsNothing);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your student PIN'), findsOneWidget);
  });

  testWidgets('MaintenanceScreen displays active message and countdown', (tester) async {
    final status = BootStatus(
      authenticated: true,
      role: 'student',
      schoolId: 's1',
      globalMaintenance: true,
      globalMessage: 'Database migration underway',
      globalEndsAt: DateTime.now().toUtc().add(const Duration(minutes: 45)),
    );

    await tester.pumpWidget(_appUnderTest(const MaintenanceScreen(), status));
    await tester.pumpAndSettle();

    expect(find.text('Scheduled maintenance'), findsOneWidget);
    expect(find.text('Database migration underway'), findsOneWidget);
    expect(find.text('Estimated completion'), findsOneWidget);
  });
}
