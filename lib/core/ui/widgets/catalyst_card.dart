import 'package:flutter/material.dart';

import '../catalyst_theme.dart';
import '../catalyst_tokens.dart';

/// Quiet surface card with hairline border and consistent 20px padding.
class CatalystCard extends StatelessWidget {
  const CatalystCard({
    required this.child,
    this.padding = const EdgeInsets.all(CatalystSpacing.s20),
    this.onTap,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final body = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: c.surfaceCard,
        borderRadius: BorderRadius.circular(CatalystRadius.card),
        border: Border.all(color: c.borderHairline),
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

/// Focused stat card: label, tabular numeral figure, and comparative subtitle.
/// Follows unslop rules (no sparklines or decorative icon clutter).
class CatalystStatMetric extends StatelessWidget {
  const CatalystStatMetric({
    required this.label,
    required this.value,
    this.comparison,
    this.comparisonColor,
    super.key,
  });

  final String label;
  final String value;
  final String? comparison;
  final Color? comparisonColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CatalystCard(
      padding: const EdgeInsets.all(CatalystSpacing.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: c.textSecondary,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: CatalystSpacing.s8),
          Text(
            value,
            style: catalystMonoStyle(
              context,
              fontSize: 28,
              fontWeight: FontWeight.w500,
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
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
