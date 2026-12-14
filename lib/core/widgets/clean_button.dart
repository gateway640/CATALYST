import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

enum CleanButtonVariant {
  primary,
  outline,
  secondary,
  ghost,
  destructive,
  destructiveOutline,
  success,
  successOutline,
  warning,
}

enum CleanButtonSize { compact, standard, large }

/// Smooth 36px–40px FinScope/shadcn action button with 8px radius and loading state.
class CleanButton extends StatelessWidget {
  const CleanButton({
    required this.label,
    required this.onPressed,
    this.variant = CleanButtonVariant.primary,
    this.size = CleanButtonSize.standard,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final CleanButtonVariant variant;
  final CleanButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;

  double get _height => switch (size) {
        CleanButtonSize.compact => 36,
        CleanButtonSize.standard => 40,
        CleanButtonSize.large => 44,
      };

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final enabled = onPressed != null && !isLoading;

    final (bg, fg, border) = switch (variant) {
      CleanButtonVariant.primary => (
          c.primary,
          c.primaryForeground,
          Colors.transparent,
        ),
      CleanButtonVariant.outline => (
          c.surfaceWhite,
          c.textPrimary,
          c.borderStrong,
        ),
      CleanButtonVariant.secondary => (
          c.secondary,
          c.secondaryForeground,
          c.infoBorder,
        ),
      CleanButtonVariant.ghost => (
          Colors.transparent,
          c.accentBlue,
          Colors.transparent,
        ),
      CleanButtonVariant.destructive => (
          c.destructive,
          c.destructiveForeground,
          Colors.transparent,
        ),
      CleanButtonVariant.destructiveOutline => (
          c.destructiveBg,
          c.destructive,
          c.destructiveBorder,
        ),
      CleanButtonVariant.success => (
          c.success,
          Colors.white,
          Colors.transparent,
        ),
      CleanButtonVariant.successOutline => (
          c.successBg,
          c.success,
          c.successBorder,
        ),
      CleanButtonVariant.warning => (
          c.warningBg,
          c.warning,
          c.warningBorder,
        ),
    };

    return Opacity(
      opacity: enabled ? 1.0 : 0.55,
      child: SizedBox(
        height: _height,
        width: fullWidth ? double.infinity : null,
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: size == CleanButtonSize.compact ? 12 : 16,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                border: border == Colors.transparent
                    ? null
                    : Border.all(color: border, width: 1),
              ),
              child: Row(
                mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isLoading) ...[
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: fg,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ] else if (icon != null) ...[
                    Icon(icon, size: 15, color: fg),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: size == CleanButtonSize.compact ? 13 : 13.5,
                        fontWeight: FontWeight.w500,
                        color: fg,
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
}
