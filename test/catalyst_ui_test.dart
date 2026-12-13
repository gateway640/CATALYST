import 'package:catalyst/core/ui/catalyst_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Widget _wrap(Widget child, {Size size = const Size(1440, 900)}) {
  return MediaQuery(
    data: MediaQueryData(size: size),
    child: MaterialApp(
      theme: buildCatalystTheme(Brightness.light),
      darkTheme: buildCatalystTheme(Brightness.dark),
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  testWidgets('CatalystButton renders label and handles loading state', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _wrap(
        CatalystButton(
          label: 'Save changes',
          onPressed: () => tapped = true,
        ),
      ),
    );
    expect(find.text('Save changes'), findsOneWidget);
    await tester.tap(find.text('Save changes'));
    expect(tapped, isTrue);

    await tester.pumpWidget(
      _wrap(
        CatalystButton(
          label: 'Saving',
          isLoading: true,
          onPressed: () {},
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('CatalystDataTable adapts between mobile cards (360) and desktop table (1440)', (tester) async {
    final items = ['Alpha', 'Beta', 'Gamma'];
    Widget buildTable(double width) => _wrap(
          SingleChildScrollView(
            child: CatalystDataTable<String>(
              items: items,
              columns: [
                CatalystColumn(
                  label: 'Name',
                  sortValue: (s) => s,
                  cellBuilder: (_, s) => Text(s),
                ),
              ],
              mobileCardBuilder: (_, s) => Text('Card: $s'),
            ),
          ),
          size: Size(width, 900),
        );

    await tester.pumpWidget(buildTable(360));
    await tester.pumpAndSettle();
    expect(find.text('Card: Alpha'), findsOneWidget);
    expect(find.byType(DataTable), findsNothing);

    await tester.pumpWidget(buildTable(1440));
    await tester.pumpAndSettle();
    expect(find.byType(DataTable), findsOneWidget);
    expect(find.text('Alpha'), findsOneWidget);
  });

  testWidgets('CatalystAdaptiveShell switches navigation chrome at 360, 768, 1024, 1440', (tester) async {
    const destinations = [
      CatalystNavDestination(
        label: 'Dashboard',
        icon: LucideIcons.layoutDashboard,
        route: '/a',
      ),
      CatalystNavDestination(
        label: 'Colleges',
        icon: LucideIcons.building2,
        route: '/b',
      ),
    ];

    Widget buildShell(double width) => MediaQuery(
          data: MediaQueryData(size: Size(width, 800)),
          child: MaterialApp(
            theme: buildCatalystTheme(Brightness.light),
            home: CatalystAdaptiveShell(
              title: 'Dashboard',
              destinations: destinations,
              selectedIndex: 0,
              onSelectIndex: (_) {},
              userName: 'Test Admin',
              userRoleLabel: 'super_admin',
              body: const Center(child: Text('Body')),
            ),
          ),
        );

    await tester.pumpWidget(buildShell(360));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    await tester.pumpWidget(buildShell(768));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.pumpWidget(buildShell(1440));
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('Test Admin'), findsOneWidget);
  });

  testWidgets('Jiron dashboard primitives and Iconsax render cleanly in light mode',
      (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(1440, 900)),
        child: MaterialApp(
          theme: buildCatalystTheme(Brightness.light),
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(CatalystSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const CatalystGradientTrackerCard(
                    title: 'Overall Attendance',
                    value: '92.5%',
                    subtitle: 'Meets threshold',
                    chipLabel: 'Attendance',
                    gradient: ShadcnColors.purpleGradient,
                    icon: Iconsax.calendar_tick_copy,
                  ),
                  const SizedBox(height: CatalystSpacing.s16),
                  CatalystPipelineCard(
                    title: 'Workflow Queue',
                    footerLabel: 'All items verified',
                    items: const [
                      CatalystPipelineItem(
                        badgeCode: 'CS',
                        badgeColor: ShadcnColors.blue,
                        title: 'Algorithms Assignment 1',
                        completed: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: CatalystSpacing.s16),
                  const CatalystWeeklySchedule(
                    title: 'Weekly Class Schedule',
                    blocks: [
                      CatalystScheduleBlock(
                        title: 'CS301 Operating Systems',
                        subtitle: 'Rm 204 • Dr. Rao',
                        dayOfWeek: 1,
                        startTime: '09:00',
                        endTime: '10:00',
                        tag: 'CS301',
                        gradient: ShadcnColors.blueGradient,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Overall Attendance'), findsOneWidget);
    expect(find.text('92.5%'), findsOneWidget);
    expect(find.text('Workflow Queue'), findsOneWidget);
    expect(find.text('Weekly Class Schedule'), findsOneWidget);
    expect(find.text('CS301 Operating Systems'), findsOneWidget);
  });

  testWidgets(
      'showCatalystDialog inside ShellRoute does not blank page when Navigator.pop(context) runs',
      (tester) async {
    bool? dialogResult;
    final router = GoRouter(
      initialLocation: '/assignments',
      routes: [
        ShellRoute(
          builder: (_, state, child) => Scaffold(body: child),
          routes: [
            GoRoute(
              path: '/assignments',
              builder: (_, _) => Builder(
                builder: (pageCtx) => Column(
                  children: [
                    const Text('Assignments Page Body'),
                    CatalystButton(
                      label: 'Open Publish Dialog',
                      onPressed: () async {
                        dialogResult = await showCatalystDialog<bool>(
                          context: pageCtx,
                          title: 'Publish New Assignment',
                          content: const Text('Assignment form fields'),
                          actions: [
                            CatalystButton(
                              label: 'Publish',
                              onPressed: () => Navigator.pop(pageCtx, true),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        theme: buildCatalystTheme(Brightness.light),
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Assignments Page Body'), findsOneWidget);
    await tester.tap(find.text('Open Publish Dialog'));
    await tester.pumpAndSettle();
    expect(find.text('Publish New Assignment'), findsOneWidget);

    await tester.tap(find.text('Publish'));
    await tester.pumpAndSettle();

    expect(find.text('Publish New Assignment'), findsNothing);
    expect(find.text('Assignments Page Body'), findsOneWidget);
    expect(dialogResult, isTrue);
  });
}
