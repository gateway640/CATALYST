import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../widgets/clean_card.dart';
import '../catalyst_tokens.dart';

/// Pure white #FFFFFF flat container with 1px #E2E8F0 hairline border, zero shadow.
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
    return CleanCard(
      padding: padding,
      onTap: onTap,
      accentBorderColor: accentStripColor != null
          ? accentStripColor!.withValues(alpha: 0.4)
          : c.borderHairline,
      child: child,
    );
  }
}

/// Clean SaaS / FinScope KPI metric tile with soft #F1F5F9 icon container and tabular numerals.
class CatalystStatMetric extends StatelessWidget {
  const CatalystStatMetric({
    required this.label,
    required this.value,
    this.comparison,
    this.comparisonColor,
    this.icon,
    this.accentColor,
    this.onTap,
    super.key,
  });

  final String label;
  final String value;
  final String? comparison;
  final Color? comparisonColor;
  final IconData? icon;
  final Color? accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return KpiMetricCard(
      icon: icon ?? Icons.analytics_outlined,
      value: value,
      label: label,
      trendText: comparison,
      trendPositive: comparisonColor == c.success
          ? true
          : (comparisonColor == c.destructive ? false : null),
      onTap: onTap,
    );
  }
}

/// Compatibility alias updated to Clean SaaS KPI card look (no loud gradients/shadows).
class CatalystGradientTrackerCard extends StatelessWidget {
  const CatalystGradientTrackerCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.gradient,
    required this.icon,
    this.progress = 0.72,
    this.chipLabel,
    this.onTap,
    super.key,
  });

  final String title;
  final String value;
  final String subtitle;
  final List<Color> gradient;
  final IconData icon;
  final double progress;
  final String? chipLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return KpiMetricCard(
      icon: icon,
      value: value,
      label: title,
      comparisonText: subtitle,
      trendText: chipLabel,
      onTap: onTap,
    );
  }
}

/// Compact item row rendered inside [CatalystPipelineCard].
class CatalystPipelineItem {
  const CatalystPipelineItem({
    required this.badgeCode,
    required this.badgeColor,
    required this.title,
    this.completed = false,
    this.trailingText,
    this.onTap,
  });

  final String badgeCode;
  final Color badgeColor;
  final String title;
  final bool completed;
  final String? trailingText;
  final VoidCallback? onTap;
}

/// Calm FinScope-styled divided list card (`1px` #E2E8F0 border, subtle #F1F5F9 dividers).
class CatalystPipelineCard extends StatelessWidget {
  const CatalystPipelineCard({
    required this.title,
    required this.items,
    required this.footerLabel,
    this.accentColor = ShadcnColors.slate,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final List<CatalystPipelineItem> items;
  final String footerLabel;
  final Color accentColor;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return CleanCard(
      padding: const EdgeInsets.all(20),
      title: title,
      subtitle: footerLabel,
      trailing: (actionLabel != null && onAction != null)
          ? OutlinedButton(
              onPressed: onAction,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 32),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              child: Text(actionLabel!),
            )
          : null,
      child: items.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'All clear — nothing pending.',
                style: TextStyle(fontSize: 13, color: c.textMuted),
              ),
            )
          : Column(
              children: [
                for (var i = 0; i < items.take(4).length; i++) ...[
                  if (i > 0) Divider(height: 1, color: c.borderSubtle),
                  InkWell(
                    onTap: items[i].onTap,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: c.surfaceMuted,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              items[i].badgeCode,
                              style: TextStyle(
                                color: c.textSecondary,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              items[i].title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: c.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          if (items[i].trailingText != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: c.surfaceMuted,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: c.borderLight),
                              ),
                              child: Text(
                                items[i].trailingText!,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: c.textPrimary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures()
                                  ],
                                ),
                              ),
                            )
                          else if (items[i].completed)
                            Icon(
                              Icons.check_circle_outline_rounded,
                              size: 16,
                              color: c.success,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
