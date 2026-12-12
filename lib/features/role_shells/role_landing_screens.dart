import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/ui/catalyst_ui.dart';
import '../../core/ui/theme_controller.dart';
import '../auth/domain/auth_models.dart';
import '../auth/presentation/auth_controller.dart';
import '../super_admin/presentation/super_admin_controller.dart';

class RoleLandingScreen extends ConsumerWidget {
  const RoleLandingScreen({required this.role, super.key});

  final UserRole role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boot = ref.watch(bootControllerProvider).value;
    final impersonation = ref.watch(impersonationProvider);
    final brightness = Theme.of(context).brightness;

    final destinations = switch (role) {
      UserRole.collegeAdmin => const [
          CatalystNavDestination(
            label: 'Overview',
            icon: LucideIcons.layoutDashboard,
            route: '/college-admin',
          ),
        ],
      UserRole.faculty => const [
          CatalystNavDestination(
            label: 'Today',
            icon: LucideIcons.calendarCheck,
            route: '/faculty',
          ),
        ],
      UserRole.student => const [
          CatalystNavDestination(
            label: 'Home',
            icon: LucideIcons.graduationCap,
            route: '/student',
          ),
        ],
      UserRole.superAdmin => const [
          CatalystNavDestination(
            label: 'Dashboard',
            icon: LucideIcons.layoutDashboard,
            route: '/super-admin',
          ),
        ],
    };

    return CatalystAdaptiveShell(
      title: '${role.displayLabel} workspace',
      destinations: destinations,
      selectedIndex: 0,
      onSelectIndex: (_) {},
      userName: boot?.fullName ?? role.displayLabel,
      userRoleLabel: role.dbValue,
      isDark: brightness == Brightness.dark,
      impersonatingCollegeName: impersonation?.collegeName,
      onExitImpersonation: impersonation != null
          ? () async {
              await ref.read(impersonationProvider.notifier).stop();
              if (context.mounted) context.go('/super-admin/colleges');
            }
          : null,
      onToggleTheme: () =>
          ref.read(themeModeProvider.notifier).toggle(brightness),
      onSignOut: () => ref.read(bootControllerProvider.notifier).signOut(),
      body: ListView(
        padding: const EdgeInsets.all(CatalystSpacing.s24),
        children: [
          CatalystCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CatalystBadge(
                      label: impersonation != null
                          ? 'Support Inspection (Read-only)'
                          : 'Phase 1 Authenticated Session',
                      tone: CatalystBadgeTone.accent,
                    ),
                  ],
                ),
                const SizedBox(height: CatalystSpacing.s16),
                Text(
                  impersonation != null
                      ? impersonation.collegeName
                      : 'Signed in as ${boot?.fullName ?? role.displayLabel}',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: CatalystSpacing.s8),
                Text(
                  impersonation != null
                      ? 'College code: ${impersonation.collegeCode} • Plan: ${impersonation.settings?.plan ?? 'trial'} • Status: ${impersonation.settings?.status ?? 'active'}'
                      : 'Tenant isolation, password enforcement, privacy consent, and real-time maintenance guards are active for this session.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (impersonation != null) ...[
                  const SizedBox(height: CatalystSpacing.s16),
                  Text(
                    'Enabled modules: '
                    'OMR=${impersonation.settings?.omrEnabled ?? false}, '
                    'AI=${impersonation.settings?.aiEnabled ?? false}, '
                    'Quizzes=${impersonation.settings?.quizzesEnabled ?? true}, '
                    'Fees=${impersonation.settings?.feesEnabled ?? true}, '
                    'Certificates=${impersonation.settings?.certificatesEnabled ?? true}',
                    style: catalystMonoStyle(context, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
