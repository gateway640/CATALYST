import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Pure white #FFFFFF container with 12px radius, 1px #E2E8F0 border, zero drop shadow.
class CleanCard extends StatelessWidget {
  const CleanCard({
    required this.child,
    this.title,
    this.subtitle,
    this.trailing,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
    this.accentBorderColor,
    super.key,
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? accentBorderColor;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final hasHeader = title != null || subtitle != null || trailing != null;

    final inner = Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasHeader) ...[
            LayoutBuilder(
              builder: (_, box) {
                final titleColumn = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null)
                      Text(
                        title!,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                          color: c.textPrimary,
                        ),
                      ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: c.textMuted,
                        ),
                      ),
                    ],
                  ],
                );
                if (trailing != null && box.maxWidth < 560) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      titleColumn,
                      const SizedBox(height: 10),
                      trailing!,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: titleColumn),
                    if (trailing != null) ...[
                      const SizedBox(width: 12),
                      trailing!,
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: c.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: accentBorderColor ?? c.borderLight,
          width: 1,
        ),
      ),
      child: onTap == null
          ? inner
          : Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                child: inner,
              ),
            ),
    );
  }
}

/// FinScope KPI Metric Tile:
/// 1) 28x28 soft icon container (#F1F5F9, 6px radius)
/// 2) Bold tabular hero value (24–26px w700)
/// 3) Label underneath (13px #475569)
/// 4) Bottom trend indicator (+12.5% green / -2.5% red / neutral status + muted caption)
class KpiMetricCard extends StatelessWidget {
  const KpiMetricCard({
    required this.icon,
    required this.value,
    required this.label,
    this.trendText,
    this.trendPositive,
    this.comparisonText,
    this.onTap,
    super.key,
  });

  final IconData icon;
  final String value;
  final String label;
  final String? trendText;
  final bool? trendPositive;
  final String? comparisonText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final trendColor = trendPositive == true
        ? c.success
        : trendPositive == false
            ? c.destructive
            : c.textSecondary;

    return CleanCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: c.textPrimary.withValues(alpha: 0.72),
              ),
              const Spacer(),
              if (onTap != null)
                Icon(
                  LucideIcons.arrowUpRight,
                  size: 14,
                  color: c.textMuted.withValues(alpha: 0.75),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
              height: 1.1,
              color: c.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              height: 1.2,
              color: c.textSecondary,
            ),
          ),
          if (trendText != null || comparisonText != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                if (trendText != null) ...[
                  Text(
                    trendPositive == true
                        ? '↗ $trendText'
                        : trendPositive == false
                            ? '↘ $trendText'
                            : trendText!,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                      color: trendColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (comparisonText != null) const SizedBox(width: 5),
                ],
                if (comparisonText != null)
                  Expanded(
                    child: Text(
                      comparisonText!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.2,
                        color: c.textMuted,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
