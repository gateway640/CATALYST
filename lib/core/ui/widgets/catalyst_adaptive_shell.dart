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
  });

  final String label;
  final IconData icon;
  final String route;
}

/// Adaptive navigation shell:
/// - <600px: Bottom NavigationBar
/// - 600..1024px: NavigationRail
/// - >1024px: Fixed 250px Sidebar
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
            color: c.accent.withValues(alpha: 0.14),
            child: Row(
              children: [
                Icon(LucideIcons.eye, size: 16, color: c.accent),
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
        // Top header bar (56px)
        Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: CatalystSpacing.s24),
          decoration: BoxDecoration(
            color: c.surfaceCanvas,
            border: Border(bottom: BorderSide(color: c.borderHairline)),
          ),
          child: Row(
            children: [
              if (isPhone) ...[
                Text(
                  'Catalyst',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(width: CatalystSpacing.s12),
              ],
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              ...headerActions,
              if (onToggleTheme != null)
                IconButton(
                  tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
                  icon: Icon(
                    isDark ? LucideIcons.sun : LucideIcons.moon,
                    size: 18,
                  ),
                  onPressed: onToggleTheme,
                ),
              if (isPhone && onSignOut != null)
                IconButton(
                  tooltip: 'Sign out',
                  icon: const Icon(LucideIcons.logOut, size: 18),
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
      return Scaffold(
        body: SafeArea(child: mainColumn),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex.clamp(0, destinations.length - 1),
          onDestinationSelected: onSelectIndex,
          backgroundColor: c.surfaceDeep,
          indicatorColor: c.accent.withValues(alpha: 0.14),
          destinations: [
            for (final d in destinations)
              NavigationDestination(
                icon: Icon(d.icon, size: 18),
                label: d.label,
              ),
          ],
        ),
      );
    }

    if (!isDesktop) {
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: selectedIndex.clamp(0, destinations.length - 1),
                onDestinationSelected: onSelectIndex,
                backgroundColor: c.surfaceDeep,
                indicatorColor: c.accent.withValues(alpha: 0.14),
                labelType: NavigationRailLabelType.all,
                leading: Padding(
                  padding: const EdgeInsets.symmetric(vertical: CatalystSpacing.s12),
                  child: CatalystAvatar(name: userName, size: 32),
                ),
                trailing: Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: CatalystSpacing.s16),
                      child: onSignOut != null
                          ? IconButton(
                              tooltip: 'Sign out',
                              icon: const Icon(LucideIcons.logOut, size: 18),
                              onPressed: onSignOut,
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                ),
                destinations: [
                  for (final d in destinations)
                    NavigationRailDestination(
                      icon: Icon(d.icon, size: 18),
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

    // Desktop Sidebar (250px fixed)
    return Scaffold(
      body: Row(
        children: [
          Container(
            width: 250,
            color: c.surfaceDeep,
            padding: const EdgeInsets.all(CatalystSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: CatalystSpacing.s8,
                    vertical: CatalystSpacing.s8,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: c.accent,
                          borderRadius: BorderRadius.circular(CatalystRadius.chip),
                        ),
                        child: Text(
                          'C',
                          style: TextStyle(
                            color: c.onAccent,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: CatalystSpacing.s8),
                      Text(
                        'Catalyst',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: CatalystSpacing.s16),
                Text(
                  'Navigation',
                  style: TextStyle(
                    fontSize: 12,
                    color: c.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: CatalystSpacing.s8),
                Expanded(
                  child: ListView.separated(
                    itemCount: destinations.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: CatalystSpacing.s2),
                    itemBuilder: (ctx, i) {
                      final dest = destinations[i];
                      final selected = i == selectedIndex;
                      return Material(
                        color: selected ? c.surfaceRaised : Colors.transparent,
                        borderRadius: BorderRadius.circular(CatalystRadius.control),
                        child: InkWell(
                          onTap: () => onSelectIndex(i),
                          borderRadius: BorderRadius.circular(CatalystRadius.control),
                          child: Container(
                            height: 36,
                            padding: const EdgeInsets.symmetric(
                              horizontal: CatalystSpacing.s12,
                            ),
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(CatalystRadius.control),
                              border: selected
                                  ? Border.all(color: c.borderHairline)
                                  : null,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  dest.icon,
                                  size: 16,
                                  color: selected ? c.textPrimary : c.textMuted,
                                ),
                                const SizedBox(width: CatalystSpacing.s12),
                                Expanded(
                                  child: Text(
                                    dest.label,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: selected
                                          ? FontWeight.w500
                                          : FontWeight.w400,
                                      color: selected
                                          ? c.textPrimary
                                          : c.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Divider(color: c.borderHairline),
                const SizedBox(height: CatalystSpacing.s12),
                Row(
                  children: [
                    CatalystAvatar(name: userName, size: 34),
                    const SizedBox(width: CatalystSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userName,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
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
                        icon: Icon(LucideIcons.logOut, size: 16, color: c.textMuted),
                        onPressed: onSignOut,
                      ),
                  ],
                ),
              ],
            ),
          ),
          VerticalDivider(width: 1, color: c.borderHairline),
          Expanded(child: mainColumn),
        ],
      ),
    );
  }
}
