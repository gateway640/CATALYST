import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/offline/local_database.dart';
import '../../../core/ui/catalyst_ui.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../shared/data/shared_repository.dart';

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
    final unread = ref.watch(unreadNotificationCountProvider);
    final pendingSync = ref.watch(pendingOfflineCountProvider).value ?? 0;

    final destinations = [
      CatalystNavDestination(
        label: l10n.dashboardNav,
        icon: Iconsax.element_4_copy,
        route: '/super-admin',
        group: 'Platform',
        accentColor: ShadcnColors.blue,
      ),
      CatalystNavDestination(
        label: l10n.collegesNav,
        icon: Iconsax.buildings_2_copy,
        route: '/super-admin/colleges',
        group: 'Platform',
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Platform Users',
        icon: Iconsax.people_copy,
        route: '/super-admin/users',
        group: 'Platform',
        accentColor: ShadcnColors.violet,
      ),
      CatalystNavDestination(
        label: l10n.maintenanceNav,
        icon: Iconsax.shield_tick_copy,
        route: '/super-admin/maintenance',
        group: 'Operations',
        accentColor: ShadcnColors.amber,
      ),
      CatalystNavDestination(
        label: l10n.auditNav,
        icon: Iconsax.document_text_copy,
        route: '/super-admin/audit',
        group: 'Operations',
        accentColor: ShadcnColors.rose,
      ),
      CatalystNavDestination(
        label: l10n.settingsNav,
        icon: Iconsax.setting_2_copy,
        route: '/super-admin/settings',
        group: 'Operations',
        accentColor: ShadcnColors.slate,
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
      isOffline: pendingSync > 0,
      onSignOut: () => ref.read(bootControllerProvider.notifier).signOut(),
      unreadNotificationCount: unread,
      onOpenNotifications: () => context.push('/notifications'),
      onOpenSettings: () => context.go('/super-admin/settings'),
      body: child,
    );
  }
}
