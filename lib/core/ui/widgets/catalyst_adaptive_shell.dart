import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../catalyst_tokens.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/clean_button.dart';
import '../../widgets/clean_search_input.dart';
import 'catalyst_badge.dart';
import 'catalyst_overlays.dart';
import 'catalyst_states.dart';

class CatalystNavDestination {
  const CatalystNavDestination({
    required this.label,
    required this.icon,
    required this.route,
    this.subtitle,
    this.group,
    this.groupIcon,
    this.accentColor,
    this.badgeCount,
    this.primaryMobile = false,
  });

  final String label;
  final IconData icon;
  final String route;
  final String? subtitle;
  final String? group;
  final IconData? groupIcon;
  final Color? accentColor;
  final int? badgeCount;
  final bool primaryMobile;
}

/// FinScope / Clean SaaS Adaptive Workspace Shell:
/// - `< 600px`: Flat 56px Top Bar + NavigationBar (primary items) + Full Sidebar Drawer
/// - `600..1023px`: Flat 56px Top Bar + 72px NavigationRail + Full Sidebar Drawer
/// - `>= 1024px`: Fixed 248px pure #FFFFFF Sidebar (1px #E2E8F0 right border) +
///   64px pure #FFFFFF Top App Bar (Title + Global Search `⌘ K` + Bell + User Pill)
class CatalystAdaptiveShell extends StatefulWidget {
  const CatalystAdaptiveShell({
    required this.title,
    this.subtitle,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelectIndex,
    required this.body,
    required this.userName,
    required this.userRoleLabel,
    this.brandTitle = 'Catalyst',
    this.brandTooltip,
    this.onSignOut,
    this.onToggleTheme,
    this.isDark = false,
    this.isOffline = false,
    this.impersonatingSchoolName,
    this.onExitImpersonation,
    this.headerActions = const [],
    this.unreadNotificationCount = 0,
    this.onOpenNotifications,
    this.onOpenSettings,
    this.pendingSyncCount = 0,
    this.onSyncOffline,
    super.key,
  });

  /// Formats sidebar header brand dynamically from institution or active school,
  /// e.g. `GGU | Catalyst` at platform scope or `SCSE | Catalyst` for a school.
  static String formatBrandTitle(Map<String, dynamic>? profileOrInstitution) {
    if (profileOrInstitution == null || profileOrInstitution.isEmpty) {
      return 'Catalyst';
    }
    final name = profileOrInstitution['name']?.toString().trim() ?? '';
    final shortCode = profileOrInstitution['short_code']?.toString().trim() ?? '';
    final code = profileOrInstitution['code']?.toString().trim() ?? '';
    var shortLabel = '';
    if (shortCode.isNotEmpty) {
      shortLabel = shortCode.toUpperCase();
    } else if (name.isNotEmpty && name.length <= 10 && !name.contains(' ')) {
      shortLabel = name;
    } else if (code.isNotEmpty) {
      shortLabel = code.toUpperCase();
    } else if (name.isNotEmpty) {
      if (name.length <= 10) {
        shortLabel = name;
      } else {
        final initials = name
            .split(RegExp(r'\s+'))
            .where((w) =>
                w.isNotEmpty &&
                !const {'of', 'and', 'for', 'the', 'in'}
                    .contains(w.toLowerCase()))
            .map((w) => w[0].toUpperCase())
            .take(5)
            .join();
        shortLabel = initials.length >= 2
            ? initials
            : name.split(RegExp(r'\s+')).first;
      }
    }
    if (shortLabel.isEmpty) return 'Catalyst';
    return '$shortLabel | Catalyst';
  }

  final String title;
  final String? subtitle;
  final String brandTitle;
  final String? brandTooltip;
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
  final String? impersonatingSchoolName;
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
  final Set<String> _expandedGroups = {};
  final TextEditingController _commandCtrl = TextEditingController();
  final ScrollController _sidebarScrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _ensureActiveGroupExpanded(resetOthers: true);
  }

  @override
  void didUpdateWidget(covariant CatalystAdaptiveShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldGroup = (oldWidget.selectedIndex >= 0 &&
            oldWidget.selectedIndex < oldWidget.destinations.length)
        ? oldWidget.destinations[oldWidget.selectedIndex].group
        : null;
    final newGroup = (widget.selectedIndex >= 0 &&
            widget.selectedIndex < widget.destinations.length)
        ? widget.destinations[widget.selectedIndex].group
        : null;
    if (oldGroup != newGroup ||
        oldWidget.destinations.length != widget.destinations.length) {
      _ensureActiveGroupExpanded(resetOthers: oldGroup != newGroup);
    }
  }

  void _ensureActiveGroupExpanded({bool resetOthers = false}) {
    if (widget.selectedIndex >= 0 &&
        widget.selectedIndex < widget.destinations.length) {
      final activeGroup = widget.destinations[widget.selectedIndex].group;
      if (resetOthers) {
        _expandedGroups.clear();
      }
      if (activeGroup != null) {
        _expandedGroups.add(activeGroup);
      }
    }
  }

  @override
  void dispose() {
    _commandCtrl.dispose();
    _sidebarScrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _openCommandPalette() async {
    _commandCtrl.clear();
    await showCatalystDialog<void>(
      context: context,
      maxWidth: 520,
      title: 'Quick Jump',
      content: StatefulBuilder(
        builder: (ctx, setD) {
          final c = ctx.clean;
          final q = _commandCtrl.text.trim().toLowerCase();
          final matches = <int>[];
          for (var i = 0; i < widget.destinations.length; i++) {
            final d = widget.destinations[i];
            if (q.isEmpty ||
                d.label.toLowerCase().contains(q) ||
                (d.group?.toLowerCase().contains(q) ?? false)) {
              matches.add(i);
            }
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CleanSearchInput(
                controller: _commandCtrl,
                hint: 'Jump to module or screen...',
                onChanged: (_) => setD(() {}),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 340),
                child: matches.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No matching module found.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: c.textMuted, fontSize: 13),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: matches.length,
                        separatorBuilder: (_, _) =>
                            Divider(height: 1, color: c.borderSubtle),
                        itemBuilder: (_, idx) {
                          final destIdx = matches[idx];
                          final dest = widget.destinations[destIdx];
                          final isSelected = destIdx == widget.selectedIndex;
                          return ListTile(
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusMd),
                            ),
                            tileColor: isSelected ? c.surfaceMuted : null,
                            leading: Icon(
                              dest.icon,
                              size: 17,
                              color: isSelected
                                  ? c.textPrimary
                                  : c.textSecondary,
                            ),
                            title: Text(
                              dest.label,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: c.textPrimary,
                              ),
                            ),
                            trailing: dest.group != null
                                ? Text(
                                    dest.group!,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: c.textMuted,
                                    ),
                                  )
                                : null,
                            onTap: () {
                              Navigator.of(ctx).pop();
                              widget.onSelectIndex(destIdx);
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBrandHeading(AppColors c) {
    const sep = ' | ';
    final title = widget.brandTitle;
    final sepIdx = title.indexOf(sep);
    if (sepIdx <= 0) {
      return Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 17.0,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
          color: c.textPrimary,
        ),
      );
    }
    final prefix = title.substring(0, sepIdx);
    final suffix = title.substring(sepIdx + sep.length);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: prefix,
            style: TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.35,
              color: c.textPrimary,
            ),
          ),
          TextSpan(
            text: sep,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w400,
              color: c.textMuted,
            ),
          ),
          TextSpan(
            text: suffix,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
              color: c.accentBlue,
            ),
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildSidebar({
    required BuildContext context,
    required bool inDrawer,
  }) {
    final c = context.clean;

    // Group destinations sequentially while preserving declaration order.
    final grouped = <String?, List<int>>{};
    for (var i = 0; i < widget.destinations.length; i++) {
      final g = widget.destinations[i].group;
      grouped.putIfAbsent(g, () => []).add(i);
    }

    final navList = <Widget>[];
    grouped.forEach((groupName, indices) {
      if (groupName == null) {
        // Flat rendering when caller does not specify accordion groups.
        for (final i in indices) {
          final dest = widget.destinations[i];
          final selected = i == widget.selectedIndex;
          navList.add(
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              child: Material(
                color: selected ? c.surfaceMuted : Colors.transparent,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                child: InkWell(
                  onTap: () {
                    if (inDrawer) Navigator.of(context).pop();
                    widget.onSelectIndex(i);
                  },
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  child: SizedBox(
                    height: 38,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        children: [
                          Icon(
                            dest.icon,
                            size: 17,
                            color: selected ? c.accentBlue : c.textSecondary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              dest.label,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: selected ? c.accentBlue : c.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        return;
      }

      final isExpanded = _expandedGroups.contains(groupName);
      final hasSelectedChild = indices.contains(widget.selectedIndex);
      final firstDest = widget.destinations[indices.first];
      final parentIcon = firstDest.groupIcon ?? firstDest.icon;
      final groupAccent = firstDest.accentColor ?? c.accentBlue;
      final groupBadges = indices.fold<int>(
        0,
        (sum, idx) => sum + (widget.destinations[idx].badgeCount ?? 0),
      );

      navList.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          child: Material(
            color: hasSelectedChild
                ? c.secondary
                : (isExpanded
                    ? c.surfaceMuted.withValues(alpha: 0.65)
                    : Colors.transparent),
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            child: InkWell(
              onTap: () => setState(() {
                if (isExpanded) {
                  _expandedGroups.remove(groupName);
                } else {
                  _expandedGroups
                    ..clear()
                    ..add(groupName);
                }
              }),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              child: Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  border: hasSelectedChild
                      ? Border.all(color: c.infoBorder, width: 1)
                      : null,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: hasSelectedChild
                            ? c.primary
                            : groupAccent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        parentIcon,
                        size: 14,
                        color: hasSelectedChild
                            ? c.primaryForeground
                            : groupAccent,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        groupName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: hasSelectedChild
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: hasSelectedChild
                              ? c.secondaryForeground
                              : c.textSecondary,
                        ),
                      ),
                    ),
                    if (!isExpanded && groupBadges > 0) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: c.primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$groupBadges',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: c.primaryForeground,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Icon(
                      isExpanded
                          ? LucideIcons.chevronUp
                          : LucideIcons.chevronDown,
                      size: 14,
                      color: hasSelectedChild ? c.primary : c.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      if (isExpanded) {
        final selectedPosInGroup = indices.indexOf(widget.selectedIndex);
        for (var pos = 0; pos < indices.length; pos++) {
          final i = indices[pos];
          final dest = widget.destinations[i];
          final selected = i == widget.selectedIndex;
          final isLast = pos == indices.length - 1;
          final highlightTrunkAbove =
              selectedPosInGroup >= 0 && pos <= selectedPosInGroup;

          navList.add(
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Material(
                color: selected ? c.secondary : Colors.transparent,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                child: InkWell(
                  onTap: () {
                    if (inDrawer) Navigator.of(context).pop();
                    widget.onSelectIndex(i);
                  },
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  child: SizedBox(
                    height: 33,
                    child: Row(
                      children: [
                        SizedBox(
                          width: 36,
                          height: 32,
                          child: CustomPaint(
                            painter: _SidebarTreeBranchPainter(
                              lineColor: c.borderLight,
                              dotColor: c.borderStrong,
                              activeColor: c.accentBlue,
                              isSelected: selected,
                              isLast: isLast,
                              highlightTrunkAbove: highlightTrunkAbove,
                            ),
                          ),
                        ),
                        const SizedBox(width: 1),
                        Expanded(
                          child: Text(
                            dest.label,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w500,
                              color: selected ? c.accentBlue : c.textSecondary,
                            ),
                          ),
                        ),
                        if ((dest.badgeCount ?? 0) > 0)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: c.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${dest.badgeCount}',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: c.primaryForeground,
                                ),
                              ),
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
        navList.add(const SizedBox(height: 4));
      }
    });

    return Container(
      width: inDrawer ? double.infinity : 248,
      color: c.surfaceWhite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.borderSubtle)),
            ),
            child: Tooltip(
              message: widget.brandTooltip ?? widget.brandTitle,
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.primary,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Icon(
                      LucideIcons.layers3,
                      size: 16,
                      color: c.primaryForeground,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildBrandHeading(c),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: RawScrollbar(
                controller: _sidebarScrollCtrl,
                thumbVisibility: false,
                trackVisibility: false,
                interactive: true,
                thickness: 2.5,
                radius: const Radius.circular(999),
                thumbColor: c.borderStrong.withValues(alpha: 0.45),
                fadeDuration: const Duration(milliseconds: 180),
                timeToFade: const Duration(milliseconds: 650),
                padding: const EdgeInsets.only(right: 2, top: 6, bottom: 6),
                child: ListView(
                  controller: _sidebarScrollCtrl,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: navList,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
            child: _buildSidebarProfileFooter(context, inDrawer: inDrawer),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarProfileFooter(
    BuildContext context, {
    required bool inDrawer,
  }) {
    final c = context.clean;
    final hasMenu =
        widget.onOpenSettings != null || widget.onSignOut != null;

    final cardContent = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: Row(
        children: [
          CatalystAvatar(name: widget.userName, size: 32),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.userName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  widget.userRoleLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: c.textMuted,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          if (hasMenu) ...[
            const SizedBox(width: 6),
            Icon(LucideIcons.chevronUp, size: 14, color: c.textMuted),
          ],
        ],
      ),
    );

    if (!hasMenu) return cardContent;

    return PopupMenuButton<String>(
      tooltip: 'Account & Session',
      offset: const Offset(0, -104),
      elevation: 0,
      color: c.surfaceWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        side: BorderSide(color: c.borderLight),
      ),
      onSelected: (value) {
        if (inDrawer) Navigator.of(context).pop();
        if (value == 'settings') widget.onOpenSettings?.call();
        if (value == 'signout') widget.onSignOut?.call();
      },
      itemBuilder: (_) => [
        if (widget.onOpenSettings != null)
          const PopupMenuItem<String>(
            value: 'settings',
            child: Row(
              children: [
                Icon(LucideIcons.settings, size: 15),
                SizedBox(width: 10),
                Text('Settings & Preferences', style: TextStyle(fontSize: 13)),
              ],
            ),
          ),
        if (widget.onSignOut != null)
          PopupMenuItem<String>(
            value: 'signout',
            child: Row(
              children: [
                Icon(LucideIcons.logOut, size: 15, color: c.destructive),
                const SizedBox(width: 10),
                Text(
                  'Sign out',
                  style: TextStyle(fontSize: 13, color: c.destructive),
                ),
              ],
            ),
          ),
      ],
      child: cardContent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isPhone = width < CatalystBreakpoints.phone;
    final isDesktop = width >= CatalystBreakpoints.tablet;
    final c = context.clean;

    final mainColumn = Column(
      children: [
        if (widget.isOffline) const CatalystOfflineBanner(),
        if (widget.impersonatingSchoolName != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: c.warningBg,
              border: Border(bottom: BorderSide(color: c.warningBorder)),
            ),
            child: Row(
              children: [
                Icon(LucideIcons.eye, size: 15, color: c.warning),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Viewing as School Admin (Read-only): ${widget.impersonatingSchoolName}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                if (widget.onExitImpersonation != null)
                  CleanButton(
                    label: 'Exit view',
                    variant: CleanButtonVariant.outline,
                    size: CleanButtonSize.compact,
                    onPressed: widget.onExitImpersonation,
                  ),
              ],
            ),
          ),

        // Pure #FFFFFF Top App Bar (FinScope clean header + utilities)
        Container(
          height: isPhone ? 56 : 62,
          padding: EdgeInsets.symmetric(horizontal: isPhone ? 12 : 20),
          decoration: BoxDecoration(
            color: c.surfaceWhite,
            border: Border(bottom: BorderSide(color: c.borderLight, width: 1)),
          ),
          child: LayoutBuilder(
            builder: (_, barConstraints) {
              final barWidth = barConstraints.maxWidth;
              return Row(
                children: [
                  if (!isDesktop)
                    Builder(
                      builder: (drawerCtx) => Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: _TopBarIconButton(
                          tooltip: 'Navigation Menu',
                          icon: LucideIcons.menu,
                          onTap: () => Scaffold.of(drawerCtx).openDrawer(),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isPhone ? 16.5 : 18,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.35,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  if (barWidth >= 600) ...[
                    SizedBox(
                      width: barWidth >= 880 ? 280 : 200,
                      child: CleanSearchInput(
                        height: 36,
                        hint: 'Search pages & modules...',
                        readOnly: true,
                        onTap: _openCommandPalette,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ] else ...[
                    _TopBarIconButton(
                      tooltip: 'Quick Jump',
                      icon: LucideIcons.search,
                      onTap: _openCommandPalette,
                    ),
                    const SizedBox(width: 8),
                  ],
                  ...widget.headerActions,
                  if (widget.pendingSyncCount > 0)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: CleanButton(
                        label: barWidth < 440
                            ? '${widget.pendingSyncCount}'
                            : '${widget.pendingSyncCount} pending',
                        variant: CleanButtonVariant.outline,
                        size: CleanButtonSize.compact,
                        icon: LucideIcons.refreshCw,
                        onPressed: widget.onSyncOffline,
                      ),
                    ),
                  if (barWidth >= 680) ...[
                    Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: c.canvasBackground,
                        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                        border: Border.all(color: c.borderLight),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: widget.isOffline ? c.warning : c.success,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            widget.isOffline ? 'Offline Queue' : 'Live Sync',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (widget.onOpenSettings != null && barWidth >= 420) ...[
                    _TopBarIconButton(
                      tooltip: 'Settings',
                      icon: LucideIcons.settings,
                      onTap: widget.onOpenSettings!,
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (widget.onOpenNotifications != null)
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        _TopBarIconButton(
                          tooltip: 'Notifications',
                          icon: widget.unreadNotificationCount > 0
                              ? LucideIcons.bellRing
                              : LucideIcons.bellDot,
                          onTap: widget.onOpenNotifications!,
                        ),
                        if (widget.unreadNotificationCount > 0)
                          Positioned(
                            right: -3,
                            top: -3,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: c.destructive,
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusSm),
                                border: Border.all(
                                    color: c.surfaceWhite, width: 1.5),
                              ),
                              child: Text(
                                widget.unreadNotificationCount > 99
                                    ? '99+'
                                    : '${widget.unreadNotificationCount}',
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  height: 1.1,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              );
            },
          ),
        ),
        Expanded(child: widget.body),
      ],
    );

    final Widget scaffold;
    final primaryIndices = _resolvePrimaryIndices(4);
    if (isPhone) {
      final hasOverflowMore = widget.destinations.length > primaryIndices.length;
      final mappedIdx = primaryIndices.indexOf(widget.selectedIndex);
      final phoneSel = mappedIdx >= 0
          ? mappedIdx
          : (hasOverflowMore ? primaryIndices.length : 0);

      scaffold = Scaffold(
        backgroundColor: c.canvasBackground,
        drawer: Drawer(
          backgroundColor: c.surfaceWhite,
          child: SafeArea(child: _buildSidebar(context: context, inDrawer: true)),
        ),
        body: SafeArea(child: mainColumn),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: c.surfaceWhite,
            border: Border(top: BorderSide(color: c.borderLight, width: 1)),
          ),
          child: NavigationBar(
            elevation: 0,
            height: 64,
            selectedIndex: phoneSel,
            onDestinationSelected: (idx) {
              if (hasOverflowMore && idx == primaryIndices.length) {
                _openMobileModulesSheet(context);
              } else {
                widget.onSelectIndex(primaryIndices[idx]);
              }
            },
            backgroundColor: c.surfaceWhite,
            indicatorColor: c.secondary,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [
              for (final origIdx in primaryIndices)
                NavigationDestination(
                  icon: Icon(
                    widget.destinations[origIdx].icon,
                    size: 20,
                    color: c.textSecondary,
                  ),
                  selectedIcon: Icon(
                    widget.destinations[origIdx].icon,
                    size: 20,
                    color: c.primary,
                  ),
                  label: _compactPhoneLabel(widget.destinations[origIdx].label),
                ),
              if (hasOverflowMore)
                NavigationDestination(
                  icon: Icon(
                    LucideIcons.layoutGrid,
                    size: 20,
                    color: c.textSecondary,
                  ),
                  selectedIcon: Icon(
                    LucideIcons.layoutGrid,
                    size: 20,
                    color: c.primary,
                  ),
                  label: 'More',
                ),
            ],
          ),
        ),
      );
    } else if (!isDesktop) {
      final railIndices = _resolvePrimaryIndices(5);
      final hasOverflowMore = widget.destinations.length > railIndices.length;
      final mappedIdx = railIndices.indexOf(widget.selectedIndex);
      final railSel = mappedIdx >= 0
          ? mappedIdx
          : (hasOverflowMore ? railIndices.length : 0);

      scaffold = Scaffold(
        backgroundColor: c.canvasBackground,
        drawer: Drawer(
          backgroundColor: c.surfaceWhite,
          child: SafeArea(child: _buildSidebar(context: context, inDrawer: true)),
        ),
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                minWidth: 78,
                selectedIndex: railSel,
                onDestinationSelected: (idx) {
                  if (hasOverflowMore && idx == railIndices.length) {
                    _openMobileModulesSheet(context);
                  } else {
                    widget.onSelectIndex(railIndices[idx]);
                  }
                },
                backgroundColor: c.surfaceWhite,
                indicatorColor: c.secondary,
                labelType: NavigationRailLabelType.all,
                leading: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.primary,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Icon(
                      LucideIcons.layers3,
                      size: 16,
                      color: c.primaryForeground,
                    ),
                  ),
                ),
                destinations: [
                  for (final origIdx in railIndices)
                    NavigationRailDestination(
                      icon: Icon(
                        widget.destinations[origIdx].icon,
                        size: 19,
                        color: c.textSecondary,
                      ),
                      selectedIcon: Icon(
                        widget.destinations[origIdx].icon,
                        size: 19,
                        color: c.primary,
                      ),
                      label: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 72),
                        child: Text(
                          widget.destinations[origIdx].label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                  if (hasOverflowMore)
                    NavigationRailDestination(
                      icon: Icon(
                        LucideIcons.layoutGrid,
                        size: 19,
                        color: c.textSecondary,
                      ),
                      selectedIcon: Icon(
                        LucideIcons.layoutGrid,
                        size: 19,
                        color: c.primary,
                      ),
                      label: const Text(
                        'All Modules',
                        style: TextStyle(fontSize: 11),
                      ),
                    ),
                ],
              ),
              VerticalDivider(width: 1, thickness: 1, color: c.borderLight),
              Expanded(child: mainColumn),
            ],
          ),
        ),
      );
    } else {
      scaffold = Scaffold(
        backgroundColor: c.canvasBackground,
        body: Row(
          children: [
            _buildSidebar(context: context, inDrawer: false),
            VerticalDivider(width: 1, thickness: 1, color: c.borderLight),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1600),
                  child: mainColumn,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true):
            _openCommandPalette,
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true):
            _openCommandPalette,
      },
      child: Focus(autofocus: false, child: scaffold),
    );
  }

  List<int> _resolvePrimaryIndices(int limit) {
    final indices = <int>[];
    for (var i = 0; i < widget.destinations.length; i++) {
      if (widget.destinations[i].primaryMobile) {
        indices.add(i);
        if (indices.length >= limit) break;
      }
    }
    if (indices.isEmpty) {
      for (var i = 0;
          i < widget.destinations.length && indices.length < limit;
          i++) {
        indices.add(i);
      }
    }
    return indices;
  }

  String _compactPhoneLabel(String raw) {
    final clean = raw.split('&').first.split('/').first.trim();
    if (clean.length <= 12) return clean;
    final words = clean.split(RegExp(r'\s+'));
    return words.first;
  }

  Future<void> _openMobileModulesSheet(BuildContext context) async {
    final c = context.clean;
    var query = '';
    final grouped = <String, List<MapEntry<int, CatalystNavDestination>>>{};
    for (var i = 0; i < widget.destinations.length; i++) {
      final d = widget.destinations[i];
      final key = d.group ?? 'Workspace';
      grouped.putIfAbsent(key, () => []).add(MapEntry(i, d));
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: c.surfaceWhite,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetCtx) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetCtx).height * 0.85,
          ),
          child: StatefulBuilder(
            builder: (ctx, setSheet) {
              final q = query.trim().toLowerCase();
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: c.borderStrong,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 12, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'All Portal Modules',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(LucideIcons.x, size: 18, color: c.textMuted),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: CleanSearchInput(
                      hint: 'Search modules...',
                      onChanged: (v) => setSheet(() => query = v),
                    ),
                  ),
                  Divider(height: 1, color: c.borderLight),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.all(16),
                      children: [
                        for (final entry in grouped.entries) ...[
                          Builder(
                            builder: (_) {
                              final items = entry.value.where((pair) {
                                if (q.isEmpty) return true;
                                return pair.value.label
                                        .toLowerCase()
                                        .contains(q) ||
                                    entry.key.toLowerCase().contains(q);
                              }).toList();
                              if (items.isEmpty) return const SizedBox.shrink();
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Text(
                                      entry.key.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.7,
                                        color: c.textMuted,
                                      ),
                                    ),
                                  ),
                                  GridView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: items.length,
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      mainAxisSpacing: 8,
                                      crossAxisSpacing: 8,
                                      childAspectRatio: 2.55,
                                    ),
                                    itemBuilder: (_, idx) {
                                      final pair = items[idx];
                                      final active =
                                          pair.key == widget.selectedIndex;
                                      final tileAccent =
                                          pair.value.accentColor ?? c.accentBlue;
                                      return Material(
                                        color: active
                                            ? c.secondary
                                            : c.surfaceWhite,
                                        borderRadius: BorderRadius.circular(10),
                                        child: InkWell(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          onTap: () {
                                            Navigator.of(ctx).pop();
                                            widget.onSelectIndex(pair.key);
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                color: active
                                                    ? c.primary
                                                    : c.borderLight,
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                Container(
                                                  width: 28,
                                                  height: 28,
                                                  alignment: Alignment.center,
                                                  decoration: BoxDecoration(
                                                    color: active
                                                        ? c.primary
                                                        : tileAccent.withValues(
                                                            alpha: 0.12),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            7),
                                                  ),
                                                  child: Icon(
                                                    pair.value.icon,
                                                    size: 15,
                                                    color: active
                                                        ? c.primaryForeground
                                                        : tileAccent,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    pair.value.label,
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: active
                                                          ? FontWeight.w600
                                                          : FontWeight.w500,
                                                      color: active
                                                          ? c.primary
                                                          : c.textPrimary,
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
                                  const SizedBox(height: 14),
                                ],
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _SidebarTreeBranchPainter extends CustomPainter {
  const _SidebarTreeBranchPainter({
    required this.lineColor,
    required this.dotColor,
    required this.activeColor,
    required this.isSelected,
    required this.isLast,
    required this.highlightTrunkAbove,
  });

  final Color lineColor;
  final Color dotColor;
  final Color activeColor;
  final bool isSelected;
  final bool isLast;
  final bool highlightTrunkAbove;

  @override
  void paint(Canvas canvas, Size size) {
    const double trunkX = 18.5;
    final double centerY = size.height / 2;
    const double tipX = 30.5;
    const double curveRadius = 5.0;

    final basePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // 1. Base vertical trunk (full height if there are siblings below).
    if (!isLast) {
      canvas.drawLine(
        const Offset(trunkX, 0),
        Offset(trunkX, size.height),
        basePaint,
      );
    } else {
      canvas.drawLine(
        const Offset(trunkX, 0),
        Offset(trunkX, centerY - curveRadius),
        basePaint,
      );
    }

    // 2. Highlighted trunk leading down from parent to the selected branch.
    if (highlightTrunkAbove && !isSelected) {
      final activeTrunkPaint = Paint()
        ..color = activeColor
        ..strokeWidth = 1.25
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        const Offset(trunkX, 0),
        Offset(trunkX, size.height),
        activeTrunkPaint,
      );
    }

    // 3. Curved elbow connector from trunk to item label.
    final elbowPath = Path()
      ..moveTo(trunkX, isSelected ? 0 : centerY - curveRadius);
    if (isSelected) {
      elbowPath.lineTo(trunkX, centerY - curveRadius);
    }
    elbowPath.quadraticBezierTo(
      trunkX,
      centerY,
      trunkX + curveRadius,
      centerY,
    );
    elbowPath.lineTo(tipX, centerY);

    final elbowPaint = Paint()
      ..color = isSelected ? activeColor : lineColor
      ..strokeWidth = isSelected ? 1.3 : 1.1
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(elbowPath, elbowPaint);

    // 4. Clean subtle node dot (blue on active, subtle slate on inactive).
    final dotPaint = Paint()
      ..color = isSelected ? activeColor : dotColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(tipX, centerY),
      isSelected ? 2.5 : 1.8,
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SidebarTreeBranchPainter oldDelegate) {
    return lineColor != oldDelegate.lineColor ||
        dotColor != oldDelegate.dotColor ||
        activeColor != oldDelegate.activeColor ||
        isSelected != oldDelegate.isSelected ||
        isLast != oldDelegate.isLast ||
        highlightTrunkAbove != oldDelegate.highlightTrunkAbove;
  }
}

class _TopBarIconButton extends StatelessWidget {
  const _TopBarIconButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: c.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          child: Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              border: Border.all(color: c.borderLight),
            ),
            child: Icon(icon, size: 16, color: c.textSecondary),
          ),
        ),
      ),
    );
  }
}
