import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/ui/catalyst_tokens.dart';
import '../../../core/ui/widgets/catalyst_adaptive_shell.dart';
import '../../../core/ui/widgets/catalyst_button.dart';
import '../../../core/ui/widgets/catalyst_card.dart';
import '../../academic/presentation/academic_providers.dart';

class CollegeAdminShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const CollegeAdminShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CatalystAdaptiveShell(
      selectedIndex: navigationShell.currentIndex,
      onSelectIndex: (idx) => navigationShell.goBranch(
        idx,
        initialLocation: idx == navigationShell.currentIndex,
      ),
      title: 'Catalyst Admin',
      userName: 'College Admin',
      userRoleLabel: 'ADMINISTRATOR',
      destinations: const [
        CatalystNavDestination(
          icon: LucideIcons.layoutDashboard,
          label: 'Overview',
          route: '/college-admin',
        ),
        CatalystNavDestination(
          icon: LucideIcons.graduationCap,
          label: 'Academics',
          route: '/college-admin/academics',
        ),
        CatalystNavDestination(
          icon: LucideIcons.users,
          label: 'Faculty',
          route: '/college-admin/faculty',
        ),
        CatalystNavDestination(
          icon: LucideIcons.userCheck,
          label: 'Students',
          route: '/college-admin/students',
        ),
        CatalystNavDestination(
          icon: LucideIcons.settings,
          label: 'Settings',
          route: '/college-admin/settings',
        ),
      ],
      body: navigationShell,
    );
  }
}

class CollegeAdminDashboardScreen extends ConsumerWidget {
  const CollegeAdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final yearsAsync = ref.watch(academicYearsProvider);
    final deptsAsync = ref.watch(departmentsProvider);
    final facultyAsync = ref.watch(facultyListProvider);
    final studentsAsync = ref.watch(studentsListProvider);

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
                    'College Overview',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text(
                    'Academic structure, faculty directory, and student enrollment metrics',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
              CatalystButton(
                label: 'Refresh',
                icon: LucideIcons.refreshCw,
                variant: CatalystButtonVariant.secondary,
                onPressed: () {
                  ref.invalidate(academicYearsProvider);
                  ref.invalidate(departmentsProvider);
                  ref.invalidate(facultyListProvider);
                  ref.invalidate(studentsListProvider);
                },
              ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s24),
          GridView.count(
            crossAxisCount: isWide ? 4 : 2,
            crossAxisSpacing: CatalystSpacing.s16,
            mainAxisSpacing: CatalystSpacing.s16,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: isWide ? 1.6 : 1.3,
            children: [
              CatalystStatMetric(
                label: 'Academic Years',
                value: yearsAsync.value?.length.toString() ?? '—',
                comparison: yearsAsync.value?.any((y) => y.isCurrent) == true
                    ? 'Active year configured'
                    : 'Setup required',
              ),
              CatalystStatMetric(
                label: 'Departments',
                value: deptsAsync.value?.length.toString() ?? '—',
              ),
              CatalystStatMetric(
                label: 'Faculty Members',
                value: facultyAsync.value?.length.toString() ?? '—',
              ),
              CatalystStatMetric(
                label: 'Enrolled Students',
                value: studentsAsync.value?.length.toString() ?? '—',
              ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s32),
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: CatalystSpacing.s16),
          Wrap(
            spacing: CatalystSpacing.s16,
            runSpacing: CatalystSpacing.s16,
            children: [
              _QuickActionCard(
                icon: LucideIcons.building2,
                title: 'Configure Academics',
                subtitle: 'Years, departments, programs & subjects',
                onTap: () => context.go('/college-admin/academics'),
              ),
              _QuickActionCard(
                icon: LucideIcons.userPlus,
                title: 'Manage Faculty',
                subtitle: 'Add or bulk import teaching staff',
                onTap: () => context.go('/college-admin/faculty'),
              ),
              _QuickActionCard(
                icon: LucideIcons.graduationCap,
                title: 'Manage Students',
                subtitle: 'Bulk import students & assign sections',
                onTap: () => context.go('/college-admin/students'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      child: CatalystCard(
        onTap: onTap,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(CatalystSpacing.s12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(CatalystRadius.card),
              ),
              child: Icon(
                icon,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: CatalystSpacing.s16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
