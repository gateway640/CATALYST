import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Compact 36x20px shadcn-style toggle switch replacing bulky Material Switch.
class CleanSwitch extends StatelessWidget {
  const CleanSwitch({
    required this.value,
    required this.onChanged,
    this.width = 36,
    this.height = 20,
    this.activeColor,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final double width;
  final double height;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final enabled = onChanged != null;
    final thumbSize = height - 4;
    final onColor = activeColor ?? c.primary;

    return Semantics(
      toggled: value,
      enabled: enabled,
      button: true,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.5,
        child: MouseRegion(
          cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? () => onChanged!(!value) : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOutCubic,
              width: width,
              height: height,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: value ? onColor : c.surfaceMuted,
                borderRadius: BorderRadius.circular(height / 2),
                border: Border.all(
                  color: value ? onColor : c.borderStrong,
                  width: 1,
                ),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 140),
                curve: Curves.easeOutCubic,
                alignment:
                    value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: thumbSize,
                  height: thumbSize,
                  decoration: BoxDecoration(
                    color: c.surfaceWhite,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: value
                          ? Colors.transparent
                          : c.borderLight,
                      width: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
