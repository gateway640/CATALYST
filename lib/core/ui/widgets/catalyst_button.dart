import 'package:flutter/material.dart';

import '../catalyst_tokens.dart';

enum CatalystButtonVariant {
  primary,
  secondary,
  ghost,
  destructive,
  destructiveOutline,
  success,
  successOutline,
}

enum CatalystButtonSize { compact, standard, prominent }

/// Consistent FinScope / shadcn action button with smooth 8px radius and loading spinner.
class CatalystButton extends StatelessWidget {
  const CatalystButton({
    required this.label,
    required this.onPressed,
    this.variant = CatalystButtonVariant.primary,
    this.size = CatalystButtonSize.standard,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final CatalystButtonVariant variant;
  final CatalystButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;

  double get _height => switch (size) {
        CatalystButtonSize.compact => 36,
        CatalystButtonSize.standard => 40,
        CatalystButtonSize.prominent => 44,
      };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onPressed != null && !isLoading;

    final (bg, fg, border) = switch (variant) {
      CatalystButtonVariant.primary => (
          c.accent,
          c.onAccent,
          Colors.transparent,
        ),
      CatalystButtonVariant.secondary => (
          c.surfaceRaised,
          c.accent,
          const Color(0xFFBFDBFE),
        ),
      CatalystButtonVariant.ghost => (
          Colors.transparent,
          c.accent,
          Colors.transparent,
        ),
      CatalystButtonVariant.destructive => (
          c.danger,
          Colors.white,
          Colors.transparent,
        ),
      CatalystButtonVariant.destructiveOutline => (
          const Color(0xFFFEF2F2),
          c.danger,
          const Color(0xFFFECACA),
        ),
      CatalystButtonVariant.success => (
          c.success,
          Colors.white,
          Colors.transparent,
        ),
      CatalystButtonVariant.successOutline => (
          const Color(0xFFECFDF5),
          c.success,
          const Color(0xFFA7F3D0),
        ),
    };

    final child = AnimatedOpacity(
      duration: CatalystMotion.fast,
      opacity: enabled ? 1.0 : 0.55,
      child: SizedBox(
        height: _height,
        width: fullWidth ? double.infinity : null,
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(CatalystRadius.chip),
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: BorderRadius.circular(CatalystRadius.chip),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: size == CatalystButtonSize.compact
                    ? CatalystSpacing.s12
                    : CatalystSpacing.s16,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(CatalystRadius.chip),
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
                        valueColor: AlwaysStoppedAnimation<Color>(fg),
                      ),
                    ),
                    const SizedBox(width: CatalystSpacing.s8),
                  ] else if (icon != null) ...[
                    Icon(icon, size: 15, color: fg),
                    const SizedBox(width: CatalystSpacing.s8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: fg,
                        fontSize: size == CatalystButtonSize.compact ? 13 : 13.5,
                        fontWeight: FontWeight.w500,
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

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: child,
    );
  }
}
