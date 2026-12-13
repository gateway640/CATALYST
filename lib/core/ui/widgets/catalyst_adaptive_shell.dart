import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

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
    this.badgeCount,
  });

  final String label;
  final IconData icon;
  final String route;
  final String? group;
  final Color? accentColor;
  final int? badgeCount;
}

/// Light-only Jiron-inspired + Iconsax Adaptive Navigation Shell:
/// - <600px: Bottom NavigationBar (primary items) + Drawer (ALL grouped sidebar items)
/// - 600..1024px: NavigationRail (primary items) + Drawer (ALL grouped sidebar items)
/// - >=1024px: Fixed 256px pure white Sidebar with flush blue indicator bar
class CatalystAdaptiveShell extends StatefulWidget {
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
    this.onOpenSettings,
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
  final VoidCallback? onOpenSettings;
  final int pendingSyncCount;
  final VoidCallback? onSyncOffline;

  @override
  State<CatalystAdaptiveShell> createState() => _CatalystAdaptiveShellState();
}

class _CatalystAdaptiveShellState extends State<CatalystAdaptiveShell> {
  String _sidebarQuery = '';

  Widget _buildSidebar({
    required BuildContext context,
    required bool inDrawer,
  }) {
    final c = context.colors;
    final items = <Widget>[];
    String? lastGroup;
    final q = _sidebarQuery.trim().toLowerCase();

    for (var i = 0; i < widget.destinations.length; i++) {
      final dest = widget.destinations[i];
      if (q.isNotEmpty &&
          !dest.label.toLowerCase().contains(q) &&
          !(dest.group?.toLowerCase().contains(q) ?? false)) {
        continue;
      }
      if (dest.group != null && dest.group != lastGroup) {
        lastGroup = dest.group;
        items.add(
          Padding(
            padding: EdgeInsets.only(
              top: items.isEmpty ? CatalystSpacing.s8 : CatalystSpacing.s16,
              bottom: CatalystSpacing.s4,
              left: CatalystSpacing.s16,
            ),
            child: Text(
              dest.group!,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: c.textMuted,
              ),
            ),
          ),
        );
      }

      final selected = i == widget.selectedIndex;
      final tone = dest.accentColor ?? ShadcnColors.blue;

      items.add(
        Material(
          color: selected
              ? ShadcnColors.blue.withValues(alpha: 0.06)
              : Colors.transparent,
          child: InkWell(
            onTap: () {
              if (inDrawer) Navigator.of(context).pop();
              widget.onSelectIndex(i);
            },
            child: SizedBox(
              height: 40,
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: CatalystMotion.fast,
                    width: 3,
                    height: selected ? 22 : 0,
                    decoration: const BoxDecoration(
                      color: ShadcnColors.blue,
                      borderRadius: BorderRadius.horizontal(
                        right: Radius.circular(3),
                      ),
                    ),
                  ),
                  const SizedBox(width: 13),
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? tone.withValues(alpha: 0.14)
                          : c.surfaceCanvas,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      dest.icon,
                      size: 16,
                      color: selected ? tone : c.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      dest.label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                        color: selected ? c.textPrimary : c.textSecondary,
                      ),
                    ),
                  ),
                  if ((dest.badgeCount ?? 0) > 0)
                    Container(
                      margin: const EdgeInsets.only(right: CatalystSpacing.s12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: tone,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${dest.badgeCount}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: CatalystSpacing.s12),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      width: inDrawer ? double.infinity : 256,
      color: c.surfaceDeep,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              CatalystSpacing.s20,
              CatalystSpacing.s20,
              CatalystSpacing.s16,
              CatalystSpacing.s12,
            ),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [ShadcnColors.violet, ShadcnColors.blue],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x336366F1),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Iconsax.magic_star,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: CatalystSpacing.s12),
                Expanded(
                  child: Text(
                    'Catalyst',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (widget.destinations.length > 8)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                CatalystSpacing.s16,
                0,
                CatalystSpacing.s16,
                CatalystSpacing.s8,
              ),
              child: TextField(
                onChanged: (v) => setState(() => _sidebarQuery = v),
                style: const TextStyle(fontSize: 12.5),
                decoration: InputDecoration(
                  hintText: 'Quick jump module...',
                  hintStyle: TextStyle(fontSize: 12, color: c.textMuted),
                  prefixIcon: Icon(
                    Iconsax.search_normal_copy,
                    size: 15,
                    color: c.textMuted,
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 34,
                  ),
                  filled: true,
                  fillColor: c.surfaceCanvas,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: c.borderHairline),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: ShadcnColors.blue),
                  ),
                ),
              ),
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: CatalystSpacing.s12),
              children: items,
            ),
          ),
          Divider(color: c.borderHairline),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: CatalystSpacing.s16,
              vertical: CatalystSpacing.s12,
            ),
            child: Row(
              children: [
                CatalystAvatar(name: widget.userName, size: 34),
                const SizedBox(width: CatalystSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.userName,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      Text(
                        widget.userRoleLabel,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: c.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.onSignOut != null)
                  IconButton(
                    tooltip: 'Sign out',
                    icon: Icon(Iconsax.logout_copy, size: 18, color: c.danger),
                    onPressed: widget.onSignOut,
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
        if (widget.isOffline) const CatalystOfflineBanner(),
        if (widget.impersonatingCollegeName != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: CatalystSpacing.s16,
              vertical: CatalystSpacing.s8,
            ),
            color: ShadcnColors.amber.withValues(alpha: 0.14),
            child: Row(
              children: [
                const Icon(Iconsax.eye_copy,
                    size: 16, color: ShadcnColors.amber),
                const SizedBox(width: CatalystSpacing.s8),
                Expanded(
                  child: Text(
                    'Viewing as College Admin (Read-only): ${widget.impersonatingCollegeName}',
                    style: TextStyle(fontSize: 13, color: c.textPrimary),
                  ),
                ),
                if (widget.onExitImpersonation != null)
                  TextButton(
                    onPressed: widget.onExitImpersonation,
                    child: const Text('Exit view'),
                  ),
              ],
            ),
          ),
        Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: CatalystSpacing.s24),
          color: c.surfaceCanvas,
          child: Row(
            children: [
              if (!isDesktop)
                Builder(
                  builder: (drawerCtx) => Padding(
                    padding: const EdgeInsets.only(right: CatalystSpacing.s12),
                    child: _HeaderCircleButton(
                      tooltip: 'All Modules Menu',
                      icon: Iconsax.menu_1_copy,
                      onPressed: () => Scaffold.of(drawerCtx).openDrawer(),
                    ),
                  ),
                ),
              Expanded(
                child: Text(
                  widget.title,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              ...widget.headerActions,
              if (widget.pendingSyncCount > 0)
                Padding(
                  padding: const EdgeInsets.only(right: CatalystSpacing.s8),
                  child: ActionChip(
                    avatar: const Icon(Iconsax.refresh_copy, size: 14),
                    label: Text('${widget.pendingSyncCount} pending'),
                    onPressed: widget.onSyncOffline,
                  ),
                ),
              if (widget.onOpenSettings != null) ...[
                _HeaderCircleButton(
                  tooltip: 'Settings',
                  icon: Iconsax.setting_2_copy,
                  onPressed: widget.onOpenSettings!,
                ),
                const SizedBox(width: CatalystSpacing.s8),
              ],
              if (widget.onOpenNotifications != null)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _HeaderCircleButton(
                      tooltip: 'Notifications',
                      icon: Iconsax.notification_copy,
                      onPressed: widget.onOpenNotifications!,
                    ),
                    if (widget.unreadNotificationCount > 0)
                      Positioned(
                        right: 4,
                        top: 4,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                            color: ShadcnColors.rose,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              if (!isDesktop && widget.onSignOut != null) ...[
                const SizedBox(width: CatalystSpacing.s8),
                _HeaderCircleButton(
                  tooltip: 'Sign out',
                  icon: Iconsax.logout_copy,
                  iconColor: c.danger,
                  onPressed: widget.onSignOut!,
                ),
              ],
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
              child: widget.body,
            ),
          ),
        ),
      ],
    );

    if (isPhone) {
      final phonePrimary = widget.destinations.take(5).toList();
      final phoneSel =
          widget.selectedIndex < phonePrimary.length ? widget.selectedIndex : 0;
      return Scaffold(
        backgroundColor: c.surfaceCanvas,
        drawer: Drawer(
          backgroundColor: c.surfaceDeep,
          child: SafeArea(child: _buildSidebar(context: context, inDrawer: true)),
        ),
        body: SafeArea(child: mainColumn),
        bottomNavigationBar: NavigationBar(
          selectedIndex: phoneSel,
          onDestinationSelected: widget.onSelectIndex,
          backgroundColor: c.surfaceCard,
          indicatorColor: (phonePrimary[phoneSel].accentColor ?? c.accent)
              .withValues(alpha: 0.14),
          destinations: [
            for (final d in phonePrimary)
              NavigationDestination(
                icon: Icon(d.icon, size: 20, color: d.accentColor),
                label: d.label,
              ),
          ],
        ),
      );
    }

    if (!isDesktop) {
      final railPrimary = widget.destinations.take(6).toList();
      final railSel =
          widget.selectedIndex < railPrimary.length ? widget.selectedIndex : 0;
      return Scaffold(
        backgroundColor: c.surfaceCanvas,
        drawer: Drawer(
          backgroundColor: c.surfaceDeep,
          child: SafeArea(child: _buildSidebar(context: context, inDrawer: true)),
        ),
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: railSel,
                onDestinationSelected: widget.onSelectIndex,
                backgroundColor: c.surfaceDeep,
                indicatorColor: (railPrimary[railSel].accentColor ?? c.accent)
                    .withValues(alpha: 0.14),
                labelType: NavigationRailLabelType.all,
                leading: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: CatalystSpacing.s12,
                  ),
                  child: CatalystAvatar(name: widget.userName, size: 32),
                ),
                destinations: [
                  for (final d in railPrimary)
                    NavigationRailDestination(
                      icon: Icon(d.icon, size: 20, color: d.accentColor),
                      label: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 76),
                        child: Text(
                          d.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ),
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
      backgroundColor: c.surfaceCanvas,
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

class _HeaderCircleButton extends StatelessWidget {
  const _HeaderCircleButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.iconColor,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.surfaceCard,
            shape: BoxShape.circle,
            border: Border.all(color: c.borderHairline),
          ),
          child: Icon(icon, size: 18, color: iconColor ?? c.textSecondary),
        ),
      ),
    );
  }
}
