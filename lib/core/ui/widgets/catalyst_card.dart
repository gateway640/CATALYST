import 'package:flutter/material.dart';

import '../catalyst_theme.dart';
import '../catalyst_tokens.dart';

/// Shadcn/ui crisp white card surface with zinc-200 hairline border and whisper shadow.
class CatalystCard extends StatelessWidget {
  const CatalystCard({
    required this.child,
    this.padding = const EdgeInsets.all(CatalystSpacing.s20),
    this.onTap,
    this.accentStripColor,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? accentStripColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final body = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: c.surfaceCard,
        borderRadius: BorderRadius.circular(CatalystRadius.card),
        border: Border.all(
          color: accentStripColor != null
              ? accentStripColor!.withValues(alpha: 0.35)
              : c.borderHairline,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A09090B),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );

    if (onTap == null) return body;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(CatalystRadius.card),
        child: body,
      ),
    );
  }
}

/// Shadcn/ui dashboard metric card with tinted category icon badge and tabular numbers.
class CatalystStatMetric extends StatelessWidget {
  const CatalystStatMetric({
    required this.label,
    required this.value,
    this.comparison,
    this.comparisonColor,
    this.icon,
    this.accentColor,
    super.key,
  });

  final String label;
  final String value;
  final String? comparison;
  final Color? comparisonColor;
  final IconData? icon;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tone = accentColor ?? c.accent;

    return CatalystCard(
      padding: const EdgeInsets.all(CatalystSpacing.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: c.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (icon != null)
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: tone.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(CatalystRadius.control),
                  ),
                  child: Icon(icon, size: 15, color: tone),
                ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s8),
          Text(
            value,
            style: catalystMonoStyle(
              context,
              fontSize: 28,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
          if (comparison != null) ...[
            const SizedBox(height: CatalystSpacing.s8),
            Text(
              comparison!,
              style: TextStyle(
                fontSize: 12,
                color: comparisonColor ?? c.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
