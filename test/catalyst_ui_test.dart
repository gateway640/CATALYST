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
        label: 'Schools',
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

  testWidgets('Clean SaaS FinScope primitives render cleanly without overflow across 375, 768, 1440',
      (tester) async {
    for (final w in const [375.0, 768.0, 1440.0]) {
      await tester.pumpWidget(
        _wrap(
          ListView(
            key: ValueKey(w),
            padding: const EdgeInsets.all(24),
            children: [
              const KpiMetricCard(
                icon: LucideIcons.wallet,
                value: '124,530',
                label: 'Active Revenue',
                trendText: '+12.5%',
                trendPositive: true,
                comparisonText: 'vs last month',
              ),
              const SizedBox(height: 16),
              CleanCard(
                title: 'Recent Records',
                subtitle: 'Updated live',
                trailing: CleanButton(
                  label: 'View All',
                  variant: CleanButtonVariant.outline,
                  size: CleanButtonSize.compact,
                  onPressed: () {},
                ),
                child: Column(
                  children: [
                    CleanSearchInput(
                      hint: 'Search...',
                      shortcutLabel: '⌘ K',
                      onChanged: (_) {},
                    ),
                    const SizedBox(height: 12),
                    const Wrap(
                      spacing: 8,
                      children: [
                        CleanStatusBadge(
                            label: 'Paid', tone: CleanStatusTone.success),
                        CleanStatusBadge(
                            label: 'Pending', tone: CleanStatusTone.warning),
                        CleanStatusBadge(
                            label: 'Overdue', tone: CleanStatusTone.danger),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          size: Size(w, 900),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('124,530'), findsOneWidget);
      expect(find.text('View All'), findsOneWidget);
      expect(find.text('Paid'), findsOneWidget);
    }
  });

  testWidgets(
      'CatalystAdaptiveShell FinScope accordion sidebar expands active group and toggles collapsed domain branches cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    var selectedIdx = 0;
    const groupedDestinations = [
      CatalystNavDestination(
        label: 'Home Overview',
        icon: LucideIcons.home,
        route: '/student',
        group: 'Dashboard',
        groupIcon: LucideIcons.layoutDashboard,
      ),
      CatalystNavDestination(
        label: 'Weekly Timetable',
        icon: LucideIcons.calendarDays,
        route: '/student/timetable',
        group: 'Dashboard',
        groupIcon: LucideIcons.layoutDashboard,
      ),
      CatalystNavDestination(
        label: 'Assignments',
        icon: LucideIcons.clipboardList,
        route: '/student/lms',
        group: 'Learning (LMS)',
        groupIcon: LucideIcons.bookOpen,
      ),
      CatalystNavDestination(
        label: 'Hostel & Mess Menu',
        icon: LucideIcons.utensils,
        route: '/student/hostel',
        group: 'Hostel',
        groupIcon: LucideIcons.bedDouble,
      ),
      CatalystNavDestination(
        label: 'Hostel Gate Pass',
        icon: LucideIcons.qrCode,
        route: '/student/gate-pass',
        group: 'Hostel',
        groupIcon: LucideIcons.bedDouble,
      ),
    ];

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => _wrap(
          CatalystAdaptiveShell(
            title: groupedDestinations[selectedIdx].label,
            subtitle: 'Campus overview & daily schedule',
            brandTitle: CatalystAdaptiveShell.formatBrandTitle({
              'name': 'Godavari Global University',
              'code': 'ggu',
            }),
            brandTooltip: 'Godavari Global University',
            destinations: groupedDestinations,
            selectedIndex: selectedIdx,
            onSelectIndex: (idx) => setState(() => selectedIdx = idx),
            userName: 'Sivamanikanta M',
            userRoleLabel: 'student',
            onOpenNotifications: () {},
            onOpenSettings: () {},
            body: const Center(child: Text('Grouped Workspace')),
          ),
          size: const Size(1440, 900),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Home Overview'), findsWidgets);
    expect(find.text('Campus overview & daily schedule'), findsNothing);
    expect(find.text('Search pages & modules...'), findsOneWidget);
    expect(find.text('⌘ K'), findsNothing);
    expect(find.byIcon(LucideIcons.bellDot), findsOneWidget);
    expect(find.text('Sivamanikanta M'), findsOneWidget);
    expect(find.text('GGU | Catalyst'), findsOneWidget);
    expect(
      CatalystAdaptiveShell.formatBrandTitle({'name': 'GGU', 'code': 'ggu1'}),
      'GGU | Catalyst',
    );
    expect(
      CatalystAdaptiveShell.formatBrandTitle({}),
      'Catalyst',
    );
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Learning (LMS)'), findsOneWidget);
    expect(find.text('Hostel'), findsOneWidget);

    // Active branch children are expanded; inactive domain branches stay collapsed.
    expect(find.text('Weekly Timetable'), findsOneWidget);
    expect(find.text('Assignments'), findsNothing);
    expect(find.text('Hostel & Mess Menu'), findsNothing);

    // Expanding Hostel expands only Hostel (collapsing Dashboard) cleanly.
    await tester.tap(find.text('Hostel'));
    await tester.pumpAndSettle();
    expect(find.text('Weekly Timetable'), findsNothing);
    expect(find.text('Hostel & Mess Menu'), findsOneWidget);
    expect(find.text('Hostel Gate Pass'), findsOneWidget);

    await tester.tap(find.text('Hostel Gate Pass'));
    await tester.pumpAndSettle();
    expect(selectedIdx, 4);
  });

  testWidgets(
      'CleanActivityBarChart and CleanBreakdownList render analytics cleanly across 375 and 1440',
      (tester) async {
    for (final w in const [375.0, 1440.0]) {
      await tester.pumpWidget(
        _wrap(
          ListView(
            key: ValueKey(w),
            padding: const EdgeInsets.all(24),
            children: const [
              CleanCard(
                title: 'Platform Activity & Onboarding',
                subtitle: '7-day audit trail vs new signups',
                child: CleanActivityBarChart(
                  primaryLabel: 'Audit events',
                  secondaryLabel: 'New signups',
                  buckets: [
                    CleanChartBucket(
                      label: 'Mon',
                      tooltipTitle: '2026-12-07',
                      primaryValue: 14,
                      secondaryValue: 4,
                    ),
                    CleanChartBucket(
                      label: 'Tue',
                      tooltipTitle: '2026-12-08',
                      primaryValue: 22,
                      secondaryValue: 9,
                    ),
                    CleanChartBucket(
                      label: 'Today',
                      tooltipTitle: '2026-12-13',
                      primaryValue: 18,
                      secondaryValue: 6,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
              CleanCard(
                title: 'Platform User Mix',
                child: CleanBreakdownList(
                  items: [
                    CleanBreakdownSegment(
                      label: 'Students',
                      count: 420,
                      total: 500,
                      color: Color(0xFF2563EB),
                    ),
                    CleanBreakdownSegment(
                      label: 'Faculty',
                      count: 70,
                      total: 500,
                      color: Color(0xFF059669),
                    ),
                  ],
                ),
              ),
            ],
          ),
          size: Size(w, 900),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Platform Activity & Onboarding'), findsOneWidget);
      expect(find.text('Students'), findsOneWidget);
      expect(find.text('420 (84%)'), findsOneWidget);

      await tester.tap(find.text('Tue'));
      await tester.pumpAndSettle();
      expect(
        find.text('2026-12-08: 22 audit events • 9 new signups'),
        findsOneWidget,
      );
    }
  });

  testWidgets(
      'CleanSwitch toggles compact state and showCleanSidePanel opens right-anchored drawer cleanly',
      (tester) async {
    var toggled = false;
    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CleanSwitch(
                  value: toggled,
                  onChanged: (v) => setState(() => toggled = v),
                ),
                const SizedBox(height: 12),
                CleanButton(
                  label: 'Open Right Panel',
                  size: CleanButtonSize.compact,
                  onPressed: () => showCleanSidePanel<void>(
                    context: context,
                    title: 'Edit School',
                    subtitle: 'Side panel drawer',
                    builder: (_) => const Text('Side Panel Content'),
                  ),
                ),
              ],
            ),
          ),
        ),
        size: const Size(1280, 800),
      ),
    );
    await tester.pumpAndSettle();

    expect(toggled, isFalse);
    await tester.tap(find.byType(CleanSwitch));
    await tester.pumpAndSettle();
    expect(toggled, isTrue);

    await tester.tap(find.text('Open Right Panel'));
    await tester.pumpAndSettle();
    expect(find.text('Edit School'), findsOneWidget);
    expect(find.text('Side Panel Content'), findsOneWidget);

    await tester.tap(find.byIcon(LucideIcons.x));
    await tester.pumpAndSettle();
    expect(find.text('Side Panel Content'), findsNothing);
  });

  testWidgets(
      'CleanDropdown selects custom options and showCleanDateTimePanel returns chosen timestamp',
      (tester) async {
    var status = 'active';
    DateTime? picked;
    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CleanDropdown<String>(
                  value: status,
                  options: const [
                    CleanDropdownOption(value: 'active', label: 'Active'),
                    CleanDropdownOption(value: 'suspended', label: 'Suspended'),
                  ],
                  onChanged: (v) => setState(() => status = v),
                ),
                const SizedBox(height: 12),
                CleanButton(
                  label: 'Pick Date Time',
                  size: CleanButtonSize.compact,
                  onPressed: () async {
                    final dt = await showCleanDateTimePanel(context: context);
                    setState(() => picked = dt);
                  },
                ),
              ],
            ),
          ),
        ),
        size: const Size(1280, 800),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Active'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Suspended'));
    await tester.pumpAndSettle();
    expect(status, 'suspended');

    await tester.tap(find.text('Pick Date Time'));
    await tester.pumpAndSettle();
    expect(find.text('Select Expected End Time'), findsOneWidget);
    await tester.tap(find.text('+1 hour'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply End Time'));
    await tester.pumpAndSettle();
    expect(picked, isNotNull);
  });

  testWidgets(
      'Overview analytics charts (Donut, StepBar, SemiGauge, Pie, AreaTrend, SegmentedRing, RankBars) render cleanly at 375 and 1440',
      (tester) async {
    addTearDown(tester.view.reset);

    for (final w in const [375.0, 1440.0]) {
      tester.view.physicalSize = Size(w, 900);
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        _wrap(
          SingleChildScrollView(
            key: ValueKey('overview-$w'),
            padding: const EdgeInsets.all(16),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              CleanDonutChart(
                centerValue: '251',
                centerLabel: 'Users',
                slices: [
                  CleanChartSlice(
                    label: 'Students',
                    value: 197,
                    color: Color(0xFF6366F1),
                  ),
                  CleanChartSlice(
                    label: 'Faculty',
                    value: 52,
                    color: Color(0xFFA855F7),
                  ),
                  CleanChartSlice(
                    label: 'Admins',
                    value: 2,
                    color: Color(0xFFEC4899),
                  ),
                ],
              ),
              SizedBox(height: 16),
              CleanStepBarChart(
                slices: [
                  CleanChartSlice(
                    label: 'Invited',
                    value: 3,
                    color: Color(0xFFA855F7),
                  ),
                  CleanChartSlice(
                    label: 'Inactive',
                    value: 0,
                    color: Color(0xFFEC4899),
                  ),
                  CleanChartSlice(
                    label: 'Activated',
                    value: 4,
                    color: Color(0xFF10B981),
                  ),
                ],
              ),
              SizedBox(height: 16),
              CleanSemiGaugeChart(
                primaryLabel: 'Active',
                primaryCount: 236,
                secondaryLabel: 'Suspended',
                secondaryCount: 15,
              ),
              SizedBox(height: 16),
              CleanPieChart(
                slices: [
                  CleanChartSlice(
                    label: 'Quizzes',
                    value: 8,
                    color: Color(0xFFF472B6),
                  ),
                  CleanChartSlice(
                    label: 'Fees',
                    value: 4,
                    color: Color(0xFFF59E0B),
                  ),
                  CleanChartSlice(
                    label: 'OMR',
                    value: 2,
                    color: Color(0xFF10B981),
                  ),
                ],
              ),
              SizedBox(height: 16),
              CleanAreaTrendChart(
                values: [2, 8, 5, 14, 9, 12, 18],
                labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Today'],
                lineColor: Color(0xFFF59E0B),
              ),
              SizedBox(height: 16),
              CleanSegmentedRingChart(
                ratio: 0.68,
                statusLabel: 'Healthy',
                caption: '68 processed • 0 queued',
              ),
              SizedBox(height: 16),
              CleanHorizontalRankBars(
                items: [
                  CleanChartSlice(
                    label: 'GGURPU',
                    value: 152,
                    color: Color(0xFF8B5CF6),
                  ),
                  CleanChartSlice(
                    label: 'GITAM',
                    value: 6,
                    color: Color(0xFF6366F1),
                  ),
                ],
              ),
              ],
            ),
          ),
          size: Size(w, 900),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('251'), findsOneWidget);
      expect(find.text('94%'), findsOneWidget);
      expect(find.text('68%'), findsOneWidget);
      expect(find.text('GGURPU'), findsOneWidget);
    }
  });

  testWidgets('CatalystAdaptiveShell shows More sheet on mobile when destinations > 4', (tester) async {
    final destinations = [
      for (var i = 0; i < 6; i++)
        CatalystNavDestination(
          label: 'Item $i',
          icon: LucideIcons.circle,
          route: '/r$i',
          group: 'Core',
          primaryMobile: i < 4,
        ),
    ];

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(360, 800)),
        child: MaterialApp(
          theme: buildCatalystTheme(Brightness.light),
          home: CatalystAdaptiveShell(
            title: 'Home',
            destinations: destinations,
            selectedIndex: 0,
            onSelectIndex: (_) {},
            userName: 'User',
            userRoleLabel: 'student',
            body: const Center(child: Text('Mobile Body')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('More'), findsOneWidget);

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('All Portal Modules'), findsOneWidget);
    expect(find.text('Item 5'), findsOneWidget);
  });

  testWidgets('CleanResponsiveRow stacks below breakpoint and lays out row above', (tester) async {
    Widget buildFor(double w) => MaterialApp(
          theme: buildCatalystTheme(Brightness.light),
          home: Scaffold(
            body: SizedBox(
              width: w,
              child: const CleanResponsiveRow(
                breakpoint: 500,
                children: [
                  Text('Field One'),
                  Text('Field Two'),
                ],
              ),
            ),
          ),
        );

    await tester.pumpWidget(buildFor(360));
    await tester.pumpAndSettle();
    final y1Phone = tester.getTopLeft(find.text('Field One')).dy;
    final y2Phone = tester.getTopLeft(find.text('Field Two')).dy;
    expect(y2Phone, greaterThan(y1Phone));

    await tester.pumpWidget(buildFor(900));
    await tester.pumpAndSettle();
    final y1Tab = tester.getTopLeft(find.text('Field One')).dy;
    final y2Tab = tester.getTopLeft(find.text('Field Two')).dy;
    expect(y1Tab, equals(y2Tab));
  });

  testWidgets('showCleanSidePanel uses bottom sheet on phone and dialog on desktop', (tester) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    Future<void> openPanelAt(Size sz, Key btnKey) async {
      tester.view.physicalSize = sz;
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildCatalystTheme(Brightness.light),
          home: Scaffold(
            body: Builder(
              builder: (ctx) => CleanButton(
                key: btnKey,
                label: 'Open Panel',
                onPressed: () => showCleanSidePanel<void>(
                  context: ctx,
                  title: 'Quick Action',
                  builder: (_) => const Text('Panel Content'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(btnKey));
      await tester.pumpAndSettle();
    }

    await openPanelAt(const Size(360, 780), const ValueKey('btn_phone'));
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Panel Content'), findsOneWidget);

    await tester.tap(find.byIcon(LucideIcons.x));
    await tester.pumpAndSettle();

    await openPanelAt(const Size(1280, 800), const ValueKey('btn_desktop'));
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Panel Content'), findsOneWidget);
  });

  testWidgets('AppColors & semantic CleanButton / KpiMetricCard colors render',
      (tester) async {
    expect(AppColors.light.primary, const Color(0xFF2563EB));
    expect(AppColors.light.success, const Color(0xFF059669));
    expect(AppColors.light.destructive, const Color(0xFFDC2626));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CleanCard(
                  accentColor: Color(0xFF2563EB),
                  leadingIcon: LucideIcons.landmark,
                  title: 'Colored Header Card',
                  subtitle: 'With Royal Blue top accent strip',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      CleanButton(
                        label: 'Primary Blue',
                        onPressed: _noop,
                      ),
                      CleanButton(
                        label: 'Secondary Ice',
                        variant: CleanButtonVariant.secondary,
                        onPressed: _noop,
                      ),
                      CleanButton(
                        label: 'Approve',
                        variant: CleanButtonVariant.success,
                        onPressed: _noop,
                      ),
                      CleanButton(
                        label: 'Publish',
                        variant: CleanButtonVariant.successOutline,
                        onPressed: _noop,
                      ),
                      CleanButton(
                        label: 'Reject',
                        variant: CleanButtonVariant.destructiveOutline,
                        onPressed: _noop,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12),
                KpiMetricCard(
                  icon: LucideIcons.award,
                  accentColor: Color(0xFF059669),
                  value: '94%',
                  label: 'Pass Rate',
                  trendText: '+4.2%',
                  trendPositive: true,
                  comparisonText: 'vs last semester',
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Colored Header Card'), findsOneWidget);
    expect(find.text('Approve'), findsOneWidget);
    expect(find.text('Reject'), findsOneWidget);
    expect(find.text('Pass Rate'), findsOneWidget);
  });
}

void _noop() {}
