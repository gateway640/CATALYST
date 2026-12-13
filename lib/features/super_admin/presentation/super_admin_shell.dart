import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/offline/local_database.dart';
import '../../../core/ui/catalyst_ui.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../shared/data/shared_repository.dart';
import '../../shared/presentation/notifications_screen.dart';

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
    final collegeProfile = ref.watch(collegeProfileProvider).value;
    final pendingSync = ref.watch(pendingOfflineCountProvider).value ?? 0;

    final destinations = [
      CatalystNavDestination(
        label: l10n.dashboardNav,
        subtitle: 'Multi-tenant KPIs, campus capacity & active onboarding status',
        icon: LucideIcons.gauge,
        route: '/super-admin',
        group: 'Platform',
        groupIcon: LucideIcons.layoutDashboard,
        accentColor: ShadcnColors.blue,
      ),
      CatalystNavDestination(
        label: l10n.collegesNav,
        subtitle:
            'Manage colleges, subscription plans, quotas, admins & support view',
        icon: LucideIcons.building2,
        route: '/super-admin/colleges',
        group: 'Platform',
        groupIcon: LucideIcons.layoutDashboard,
        accentColor: ShadcnColors.indigo,
      ),
      const CatalystNavDestination(
        label: 'Platform Users',
        subtitle:
            'Search accounts across tenants and issue temporary password resets',
        icon: LucideIcons.users,
        route: '/super-admin/users',
        group: 'Platform',
        groupIcon: LucideIcons.layoutDashboard,
        accentColor: ShadcnColors.violet,
      ),
      CatalystNavDestination(
        label: l10n.maintenanceNav,
        subtitle:
            'Global Postgres RLS lockout & per-college portal maintenance switches',
        icon: LucideIcons.wrench,
        route: '/super-admin/maintenance',
        group: 'System & Governance',
        groupIcon: LucideIcons.settings,
        accentColor: ShadcnColors.amber,
      ),
      CatalystNavDestination(
        label: l10n.auditNav,
        subtitle:
            'Immutable record of tenant, user, security & impersonation events',
        icon: LucideIcons.fileCheck,
        route: '/super-admin/audit',
        group: 'System & Governance',
        groupIcon: LucideIcons.settings,
        accentColor: ShadcnColors.rose,
      ),
      CatalystNavDestination(
        label: l10n.settingsNav,
        subtitle:
            'Platform login announcements & canonical printable OMR templates',
        icon: LucideIcons.settings,
        route: '/super-admin/settings',
        group: 'System & Governance',
        groupIcon: LucideIcons.settings,
        accentColor: ShadcnColors.slate,
      ),
    ];

    var selectedIndex = destinations.indexWhere((d) => d.route == location);
    if (selectedIndex < 0) selectedIndex = 0;

    String userEmailOrRole = 'Platform Super Admin';
    try {
      final email = Supabase.instance.client.auth.currentUser?.email;
      if (email != null && email.trim().isNotEmpty) {
        userEmailOrRole = email.trim();
      }
    } catch (_) {
      // Safe fallback in headless tests without Supabase initialization.
    }

    return CatalystAdaptiveShell(
      title: destinations[selectedIndex].label,
      subtitle: destinations[selectedIndex].subtitle,
      brandTitle: CatalystAdaptiveShell.formatBrandTitle(collegeProfile),
      brandTooltip: collegeProfile?['name']?.toString(),
      destinations: destinations,
      selectedIndex: selectedIndex,
      onSelectIndex: (idx) => context.go(destinations[idx].route),
      userName: boot?.fullName ?? 'Super Admin',
      userRoleLabel: userEmailOrRole,
      isOffline: pendingSync > 0,
      onSignOut: () => ref.read(bootControllerProvider.notifier).signOut(),
      unreadNotificationCount: unread,
      onOpenNotifications: () => openNotificationsSidePanel(
        context,
        ref,
        onOpenFullInbox: () => context.push('/notifications'),
      ),
      onOpenSettings: () => context.go('/super-admin/settings'),
      body: child,
    );
  }
}
