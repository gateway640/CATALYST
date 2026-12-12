import 'package:flutter/material.dart';

import '../catalyst_tokens.dart';

enum CatalystButtonVariant { primary, secondary, ghost, destructive }

enum CatalystButtonSize { compact, standard, prominent }

/// Consistent, accessible button with non-jumping loading spinner.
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
        CatalystButtonSize.compact => 32,
        CatalystButtonSize.standard => 40,
        CatalystButtonSize.prominent => 48,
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
          c.textPrimary,
          c.borderHairline,
        ),
      CatalystButtonVariant.ghost => (
          Colors.transparent,
          c.textSecondary,
          Colors.transparent,
        ),
      CatalystButtonVariant.destructive => (
          c.danger,
          Colors.white,
          Colors.transparent,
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
          borderRadius: BorderRadius.circular(CatalystRadius.control),
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: BorderRadius.circular(CatalystRadius.control),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: size == CatalystButtonSize.compact
                    ? CatalystSpacing.s12
                    : CatalystSpacing.s16,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(CatalystRadius.control),
                border: border == Colors.transparent
                    ? null
                    : Border.all(color: border),
              ),
              child: Row(
                mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isLoading) ...[
                    SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(fg),
                      ),
                    ),
                    const SizedBox(width: CatalystSpacing.s8),
                  ] else if (icon != null) ...[
                    Icon(icon, size: 16, color: fg),
                    const SizedBox(width: CatalystSpacing.s8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: fg,
                        fontSize: size == CatalystButtonSize.compact ? 13 : 14,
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
