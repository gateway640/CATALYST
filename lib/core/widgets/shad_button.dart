import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

enum ShadButtonVariant {
  primary,
  secondary,
  outline,
  ghost,
  destructive,
  destructiveOutline,
  success,
  successOutline,
}

enum ShadButtonSize { compact, standard, large }

class ShadButton extends StatelessWidget {
  const ShadButton({
    required this.label,
    required this.onPressed,
    this.variant = ShadButtonVariant.primary,
    this.size = ShadButtonSize.standard,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final ShadButtonVariant variant;
  final ShadButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;

  double get _height => switch (size) {
        ShadButtonSize.compact => 36,
        ShadButtonSize.standard => 40,
        ShadButtonSize.large => 44,
      };

  @override
  Widget build(BuildContext context) {
    final c = context.shad;
    final enabled = onPressed != null && !isLoading;

    final (bg, fg, border) = switch (variant) {
      ShadButtonVariant.primary => (
          c.primary,
          c.primaryForeground,
          Colors.transparent,
        ),
      ShadButtonVariant.secondary => (
          c.secondary,
          c.secondaryForeground,
          c.infoBorder,
        ),
      ShadButtonVariant.outline => (
          c.surfaceWhite,
          c.foreground,
          c.borderStrong,
        ),
      ShadButtonVariant.ghost => (
          Colors.transparent,
          c.accentBlue,
          Colors.transparent,
        ),
      ShadButtonVariant.destructive => (
          c.destructive,
          c.destructiveForeground,
          Colors.transparent,
        ),
      ShadButtonVariant.destructiveOutline => (
          c.destructiveBg,
          c.destructive,
          c.destructiveBorder,
        ),
      ShadButtonVariant.success => (
          c.success,
          Colors.white,
          Colors.transparent,
        ),
      ShadButtonVariant.successOutline => (
          c.successBg,
          c.success,
          c.successBorder,
        ),
    };

    final child = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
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
              fontSize: size == ShadButtonSize.compact ? 12.5 : 13.5,
              fontWeight: FontWeight.w500,
              color: fg,
              letterSpacing: -0.1,
            ),
          ),
        ),
      ],
    );

    return Opacity(
      opacity: enabled ? 1.0 : 0.5,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          child: Container(
            height: _height,
            padding: EdgeInsets.symmetric(
              horizontal: size == ShadButtonSize.compact ? 12 : 16,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: border == Colors.transparent
                  ? null
                  : Border.all(color: border, width: 1),
            ),
            alignment: Alignment.center,
            child: child,
          ),
        ),
      ),
    );
  }
}
