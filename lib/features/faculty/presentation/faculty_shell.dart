import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/ui/catalyst_tokens.dart';
import '../../../core/ui/widgets/catalyst_adaptive_shell.dart';
import '../../../core/ui/widgets/catalyst_button.dart';
import '../../../core/ui/widgets/catalyst_card.dart';
import '../../academic/presentation/academic_providers.dart';

class FacultyShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const FacultyShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CatalystAdaptiveShell(
      selectedIndex: navigationShell.currentIndex,
      onSelectIndex: (idx) => navigationShell.goBranch(
        idx,
        initialLocation: idx == navigationShell.currentIndex,
      ),
      title: 'Catalyst Faculty',
      userName: 'Faculty',
      userRoleLabel: 'FACULTY',
      destinations: const [
        CatalystNavDestination(
          icon: LucideIcons.layoutDashboard,
          label: 'Overview',
          route: '/faculty',
        ),
        CatalystNavDestination(
          icon: LucideIcons.clipboardCheck,
          label: 'Attendance',
          route: '/faculty/attendance',
        ),
        CatalystNavDestination(
          icon: LucideIcons.bell,
          label: 'Notices',
          route: '/faculty/notices',
        ),
        CatalystNavDestination(
          icon: LucideIcons.settings,
          label: 'Settings',
          route: '/faculty/settings',
        ),
      ],
      body: navigationShell,
    );
  }
}

class FacultyDashboardScreen extends ConsumerWidget {
  const FacultyDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sectionsAsync = ref.watch(sectionsProvider);
    final subjectsAsync = ref.watch(subjectsProvider);
    final isWide = MediaQuery.sizeOf(context).width >= 800;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Faculty Workspace',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text(
                    'Mark attendance, manage classes, and view college notices.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
              CatalystButton(
                label: 'Mark Attendance',
                icon: LucideIcons.clipboardCheck,
                onPressed: () => context.go('/faculty/attendance'),
              ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s24),
          GridView.count(
            crossAxisCount: isWide ? 3 : 2,
            crossAxisSpacing: CatalystSpacing.s16,
            mainAxisSpacing: CatalystSpacing.s16,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: isWide ? 1.8 : 1.4,
            children: [
              CatalystStatMetric(
                label: 'Active Sections',
                value: sectionsAsync.value?.length.toString() ?? '—',
              ),
              CatalystStatMetric(
                label: 'Subjects',
                value: subjectsAsync.value?.length.toString() ?? '—',
              ),
              const CatalystStatMetric(
                label: 'Offline Queue',
                value: 'Ready',
                comparison: 'Auto-syncs on reconnect',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
