import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class CleanDropdownOption<T> {
  const CleanDropdownOption({
    required this.value,
    required this.label,
    this.subtitle,
  });

  final T value;
  final String label;
  final String? subtitle;
}

/// Bespoke shadcn / FinScope dropdown menu using an anchored crisp popover
/// instead of Material's default menu overlay.
class CleanDropdown<T> extends StatefulWidget {
  const CleanDropdown({
    required this.value,
    required this.options,
    required this.onChanged,
    this.label,
    this.height = 36,
    this.minMenuWidth = 170,
    this.expandTrigger = false,
    super.key,
  });

  final T value;
  final List<CleanDropdownOption<T>> options;
  final ValueChanged<T> onChanged;
  final String? label;
  final double height;
  final double minMenuWidth;
  final bool expandTrigger;

  @override
  State<CleanDropdown<T>> createState() => _CleanDropdownState<T>();
}

class _CleanDropdownState<T> extends State<CleanDropdown<T>> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _entry;
  bool _isOpen = false;

  @override
  void deactivate() {
    _removeOverlay(updateState: false);
    super.deactivate();
  }

  @override
  void dispose() {
    _removeOverlay(updateState: false);
    super.dispose();
  }

  void _removeOverlay({bool updateState = true}) {
    _entry?.remove();
    _entry = null;
    if (updateState && mounted && _isOpen) {
      setState(() => _isOpen = false);
    } else {
      _isOpen = false;
    }
  }

  void _toggleMenu() {
    if (_isOpen) {
      _removeOverlay();
      return;
    }
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final triggerSize = renderBox.size;
    final triggerOffset = renderBox.localToGlobal(Offset.zero);
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final spaceBelow = viewportHeight - (triggerOffset.dy + triggerSize.height);
    final estMenuHeight = (widget.options.length * 36.0 + 10).clamp(60.0, 260.0);
    final openUpwards = spaceBelow < estMenuHeight + 16 && triggerOffset.dy > estMenuHeight + 16;

    final menuWidth = triggerSize.width > widget.minMenuWidth
        ? triggerSize.width
        : widget.minMenuWidth;

    _entry = OverlayEntry(
      builder: (overlayCtx) {
        final c = overlayCtx.clean;
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _removeOverlay,
              ),
            ),
            Positioned(
              width: menuWidth,
              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                targetAnchor:
                    openUpwards ? Alignment.topLeft : Alignment.bottomLeft,
                followerAnchor:
                    openUpwards ? Alignment.bottomLeft : Alignment.topLeft,
                offset: Offset(0, openUpwards ? -4 : 4),
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    constraints: const BoxConstraints(maxHeight: 260),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: c.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      border: Border.all(color: c.borderLight),
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                          color: Colors.black.withValues(alpha: 0.08),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final opt in widget.options)
                            _CleanDropdownItem(
                              label: opt.label,
                              subtitle: opt.subtitle,
                              selected: opt.value == widget.value,
                              onTap: () {
                                _removeOverlay();
                                widget.onChanged(opt.value);
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context, rootOverlay: true).insert(_entry!);
    setState(() => _isOpen = true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final selected = widget.options.cast<CleanDropdownOption<T>?>().firstWhere(
          (o) => o?.value == widget.value,
          orElse: () => widget.options.isNotEmpty ? widget.options.first : null,
        );

    final trigger = CompositedTransformTarget(
      link: _layerLink,
      child: Material(
        color: c.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        child: InkWell(
          onTap: _toggleMenu,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          child: Container(
            height: widget.height,
            padding: const EdgeInsets.symmetric(horizontal: 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              border: Border.all(
                color: _isOpen ? c.primary : c.borderStrong,
                width: _isOpen ? 1.4 : 1,
              ),
            ),
            child: Row(
              mainAxisSize:
                  widget.expandTrigger ? MainAxisSize.max : MainAxisSize.min,
              children: [
                if (widget.expandTrigger)
                  Expanded(
                    child: Text(
                      selected?.label ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: c.textPrimary,
                      ),
                    ),
                  )
                else
                  Text(
                    selected?.label ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: c.textPrimary,
                    ),
                  ),
                const SizedBox(width: 8),
                AnimatedRotation(
                  duration: const Duration(milliseconds: 140),
                  turns: _isOpen ? 0.5 : 0.0,
                  child: Icon(
                    LucideIcons.chevronDown,
                    size: 14,
                    color: c.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (widget.label == null) return trigger;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label!,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: c.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        trigger,
      ],
    );
  }
}

class _CleanDropdownItem extends StatelessWidget {
  const _CleanDropdownItem({
    required this.label,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Material(
      color: selected ? c.surfaceMuted : Colors.transparent,
      borderRadius: BorderRadius.circular(4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w400,
                        color: selected ? c.primary : c.textPrimary,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11.5, color: c.textMuted),
                      ),
                  ],
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 8),
                Icon(LucideIcons.check, size: 14, color: c.primary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
