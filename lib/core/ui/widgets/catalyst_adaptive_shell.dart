import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../catalyst_tokens.dart';
import 'catalyst_badge.dart';
import 'catalyst_states.dart';

class CatalystNavDestination {
  const CatalystNavDestination({
    required this.label,
    required this.icon,
    required this.route,
    this.group,
    this.accentColor,
  });

  final String label;
  final IconData icon;
  final String route;
  final String? group;
  final Color? accentColor;
}

/// Shadcn/ui Light Adaptive Navigation Shell:
/// - <600px: Bottom NavigationBar (primary items) + Hamburger Menu Drawer (ALL grouped sidebar items)
/// - 600..1024px: NavigationRail (primary items) + Hamburger Menu Drawer (ALL grouped sidebar items)
/// - >=1024px: Fixed 264px Categorized shadcn/ui Sidebar showing ALL modules in colored groups
class CatalystAdaptiveShell extends StatelessWidget {
  const CatalystAdaptiveShell({
    required this.title,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelectIndex,
    required this.body,
    required this.userName,
    required this.userRoleLabel,
    this.onSignOut,
    this.onToggleTheme,
    this.isDark = false,
    this.isOffline = false,
    this.impersonatingCollegeName,
    this.onExitImpersonation,
    this.headerActions = const [],
    this.unreadNotificationCount = 0,
    this.onOpenNotifications,
    this.pendingSyncCount = 0,
    this.onSyncOffline,
    super.key,
  });

  final String title;
  final List<CatalystNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelectIndex;
  final Widget body;
  final String userName;
  final String userRoleLabel;
  final VoidCallback? onSignOut;
  final VoidCallback? onToggleTheme;
  final bool isDark;
  final bool isOffline;
  final String? impersonatingCollegeName;
  final VoidCallback? onExitImpersonation;
  final List<Widget> headerActions;
  final int unreadNotificationCount;
  final VoidCallback? onOpenNotifications;
  final int pendingSyncCount;
  final VoidCallback? onSyncOffline;

  Widget _buildSidebar({
    required BuildContext context,
    required bool inDrawer,
  }) {
    final c = context.colors;
    final items = <Widget>[];
    String? lastGroup;

    for (var i = 0; i < destinations.length; i++) {
      final dest = destinations[i];
      if (dest.group != null && dest.group != lastGroup) {
        lastGroup = dest.group;
        items.add(
          Padding(
            padding: EdgeInsets.only(
              top: items.isEmpty ? CatalystSpacing.s4 : CatalystSpacing.s16,
              bottom: CatalystSpacing.s4,
              left: CatalystSpacing.s8,
            ),
            child: Text(
              dest.group!.toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 0.7,
                fontWeight: FontWeight.w600,
                color: c.textMuted,
              ),
            ),
          ),
        );
      }

      final selected = i == selectedIndex;
      final tone = dest.accentColor ?? c.accent;

      items.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Material(
            color: selected ? c.surfaceCard : Colors.transparent,
            borderRadius: BorderRadius.circular(CatalystRadius.control),
            child: InkWell(
              onTap: () {
                if (inDrawer) Navigator.of(context).pop();
                onSelectIndex(i);
              },
              borderRadius: BorderRadius.circular(CatalystRadius.control),
              child: Container(
                height: 38,
                padding: const EdgeInsets.symmetric(
                  horizontal: CatalystSpacing.s8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(CatalystRadius.control),
                  border: selected
                      ? Border.all(color: c.borderHairline)
                      : null,
                  boxShadow: selected
                      ? const [
                          BoxShadow(
                            color: Color(0x0809090B),
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: tone.withValues(alpha: selected ? 0.14 : 0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        dest.icon,
                        size: 15,
                        color: tone,
                      ),
                    ),
                    const SizedBox(width: CatalystSpacing.s12),
                    Expanded(
                      child: Text(
                        dest.label,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w500,
                          color: selected ? c.textPrimary : c.textSecondary,
                        ),
                      ),
                    ),
                    if (selected)
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: tone,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      width: 264,
      color: c.surfaceDeep,
      padding: const EdgeInsets.all(CatalystSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: CatalystSpacing.s4,
              vertical: CatalystSpacing.s4,
            ),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [ShadcnColors.blue, ShadcnColors.indigo],
                    ),
                    borderRadius: BorderRadius.circular(CatalystRadius.control),
                  ),
                  child: const Text(
                    'C',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(width: CatalystSpacing.s12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Catalyst',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                    Text(
                      'Campus Operating System',
                      style: TextStyle(
                        fontSize: 11,
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: CatalystSpacing.s12),
          Divider(color: c.borderHairline),
          const SizedBox(height: CatalystSpacing.s8),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: items,
            ),
          ),
          Divider(color: c.borderHairline),
          const SizedBox(height: CatalystSpacing.s12),
          Container(
            padding: const EdgeInsets.all(CatalystSpacing.s8),
            decoration: BoxDecoration(
              color: c.surfaceCard,
              borderRadius: BorderRadius.circular(CatalystRadius.control),
              border: Border.all(color: c.borderHairline),
            ),
            child: Row(
              children: [
                CatalystAvatar(name: userName, size: 32),
                const SizedBox(width: CatalystSpacing.s8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      CatalystBadge(label: userRoleLabel),
                    ],
                  ),
                ),
                if (onSignOut != null)
                  IconButton(
                    tooltip: 'Sign out',
                    icon: Icon(LucideIcons.logOut, size: 16, color: c.danger),
                    onPressed: onSignOut,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isPhone = width < CatalystBreakpoints.phone;
    final isDesktop = width >= CatalystBreakpoints.tablet;
    final c = context.colors;

    final mainColumn = Column(
      children: [
        if (isOffline) const CatalystOfflineBanner(),
        if (impersonatingCollegeName != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: CatalystSpacing.s16,
              vertical: CatalystSpacing.s8,
            ),
            color: ShadcnColors.amber.withValues(alpha: 0.14),
            child: Row(
              children: [
                const Icon(LucideIcons.eye,
                    size: 16, color: ShadcnColors.amber),
                const SizedBox(width: CatalystSpacing.s8),
                Expanded(
                  child: Text(
                    'Viewing as College Admin (Read-only): $impersonatingCollegeName',
                    style: TextStyle(fontSize: 13, color: c.textPrimary),
                  ),
                ),
                if (onExitImpersonation != null)
                  TextButton(
                    onPressed: onExitImpersonation,
                    child: const Text('Exit view'),
                  ),
              ],
            ),
          ),
        Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: CatalystSpacing.s20),
          decoration: BoxDecoration(
            color: c.surfaceCard,
            border: Border(bottom: BorderSide(color: c.borderHairline)),
          ),
          child: Row(
            children: [
              if (!isDesktop)
                Builder(
                  builder: (drawerCtx) => Padding(
                    padding: const EdgeInsets.only(right: CatalystSpacing.s8),
                    child: IconButton(
                      tooltip: 'All Modules Menu',
                      icon: const Icon(LucideIcons.menu, size: 20),
                      onPressed: () => Scaffold.of(drawerCtx).openDrawer(),
                    ),
                  ),
                ),
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              ...headerActions,
              if (pendingSyncCount > 0)
                Padding(
                  padding: const EdgeInsets.only(right: CatalystSpacing.s8),
                  child: ActionChip(
                    avatar: const Icon(LucideIcons.refreshCw, size: 14),
                    label: Text('$pendingSyncCount pending'),
                    onPressed: onSyncOffline,
                  ),
                ),
              if (onOpenNotifications != null)
                IconButton(
                  tooltip: 'Notifications',
                  onPressed: onOpenNotifications,
                  icon: Badge(
                    isLabelVisible: unreadNotificationCount > 0,
                    label: Text('$unreadNotificationCount'),
                    child: const Icon(LucideIcons.bell, size: 18),
                  ),
                ),
              if (!isDesktop && onSignOut != null)
                IconButton(
                  tooltip: 'Sign out',
                  icon: Icon(LucideIcons.logOut, size: 18, color: c.danger),
                  onPressed: onSignOut,
                ),
            ],
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: CatalystBreakpoints.maxContentWidth,
              ),
              child: body,
            ),
          ),
        ),
      ],
    );

    if (isPhone) {
      final phonePrimary = destinations.take(5).toList();
      final phoneSel = selectedIndex < phonePrimary.length ? selectedIndex : 0;
      return Scaffold(
        drawer: Drawer(
          child: SafeArea(child: _buildSidebar(context: context, inDrawer: true)),
        ),
        body: SafeArea(child: mainColumn),
        bottomNavigationBar: NavigationBar(
          selectedIndex: phoneSel,
          onDestinationSelected: onSelectIndex,
          backgroundColor: c.surfaceCard,
          indicatorColor: (phonePrimary[phoneSel].accentColor ?? c.accent)
              .withValues(alpha: 0.14),
          destinations: [
            for (final d in phonePrimary)
              NavigationDestination(
                icon: Icon(d.icon, size: 18, color: d.accentColor),
                label: d.label,
              ),
          ],
        ),
      );
    }

    if (!isDesktop) {
      final railPrimary = destinations.take(6).toList();
      final railSel = selectedIndex < railPrimary.length ? selectedIndex : 0;
      return Scaffold(
        drawer: Drawer(
          child: SafeArea(child: _buildSidebar(context: context, inDrawer: true)),
        ),
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: railSel,
                onDestinationSelected: onSelectIndex,
                backgroundColor: c.surfaceDeep,
                indicatorColor: (railPrimary[railSel].accentColor ?? c.accent)
                    .withValues(alpha: 0.14),
                labelType: NavigationRailLabelType.all,
                leading: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: CatalystSpacing.s12,
                  ),
                  child: CatalystAvatar(name: userName, size: 32),
                ),
                destinations: [
                  for (final d in railPrimary)
                    NavigationRailDestination(
                      icon: Icon(d.icon, size: 18, color: d.accentColor),
                      label: Text(d.label),
                    ),
                ],
              ),
              VerticalDivider(width: 1, color: c.borderHairline),
              Expanded(child: mainColumn),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          _buildSidebar(context: context, inDrawer: false),
          VerticalDivider(width: 1, color: c.borderHairline),
          Expanded(child: mainColumn),
        ],
      ),
    );
  }
}
