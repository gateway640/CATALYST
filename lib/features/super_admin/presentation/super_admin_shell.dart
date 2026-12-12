import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/catalyst_ui.dart';
import '../../../core/ui/theme_controller.dart';
import '../../auth/presentation/auth_controller.dart';

class SuperAdminShell extends ConsumerWidget {
  const SuperAdminShell({
    required this.location,
    required this.child,
    super.key,
  });

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final boot = ref.watch(bootControllerProvider).value;
    final brightness = Theme.of(context).brightness;

    final destinations = [
      CatalystNavDestination(
        label: l10n.dashboardNav,
        icon: LucideIcons.layoutDashboard,
        route: '/super-admin',
      ),
      CatalystNavDestination(
        label: l10n.collegesNav,
        icon: LucideIcons.building2,
        route: '/super-admin/colleges',
      ),
      CatalystNavDestination(
        label: l10n.maintenanceNav,
        icon: LucideIcons.wrench,
        route: '/super-admin/maintenance',
      ),
      CatalystNavDestination(
        label: l10n.auditNav,
        icon: LucideIcons.fileText,
        route: '/super-admin/audit',
      ),
      CatalystNavDestination(
        label: l10n.settingsNav,
        icon: LucideIcons.settings,
        route: '/super-admin/settings',
      ),
    ];

    var selectedIndex = destinations.indexWhere((d) => d.route == location);
    if (selectedIndex < 0) selectedIndex = 0;

    return CatalystAdaptiveShell(
      title: destinations[selectedIndex].label,
      destinations: destinations,
      selectedIndex: selectedIndex,
      onSelectIndex: (idx) => context.go(destinations[idx].route),
      userName: boot?.fullName ?? 'Super Admin',
      userRoleLabel: 'super_admin',
      isDark: brightness == Brightness.dark,
      onToggleTheme: () =>
          ref.read(themeModeProvider.notifier).toggle(brightness),
      onSignOut: () => ref.read(bootControllerProvider.notifier).signOut(),
      body: child,
    );
  }
}
