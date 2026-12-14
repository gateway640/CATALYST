import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Pure white #FFFFFF container with 12px radius, 1px #E2E8F0 border, subtle semantic color accents.
class CleanCard extends StatelessWidget {
  const CleanCard({
    required this.child,
    this.title,
    this.subtitle,
    this.trailing,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
    this.accentBorderColor,
    this.accentColor,
    this.leadingIcon,
    super.key,
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? accentBorderColor;
  final Color? accentColor;
  final IconData? leadingIcon;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final hasHeader = title != null || subtitle != null || trailing != null;
    final headerTint = accentColor ?? c.primary;

    final inner = Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasHeader) ...[
            LayoutBuilder(
              builder: (_, box) {
                final titleColumn = Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (leadingIcon != null) ...[
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: headerTint.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: headerTint.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Icon(leadingIcon, size: 17, color: headerTint),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Column(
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
                      ),
                    ),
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
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: accentBorderColor ??
              (accentColor != null
                  ? accentColor!.withValues(alpha: 0.35)
                  : c.borderLight),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (accentColor != null)
            Container(height: 3, color: accentColor),
          if (onTap == null)
            inner
          else
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                child: inner,
              ),
            ),
        ],
      ),
    );
  }
}

/// FinScope KPI Metric Tile with pastel tinted icon container & crisp numeric tabular display.
class KpiMetricCard extends StatelessWidget {
  const KpiMetricCard({
    required this.icon,
    required this.value,
    required this.label,
    this.trendText,
    this.trendPositive,
    this.comparisonText,
    this.accentColor,
    this.onTap,
    super.key,
  });

  final IconData icon;
  final String value;
  final String label;
  final String? trendText;
  final bool? trendPositive;
  final String? comparisonText;
  final Color? accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final trendColor = trendPositive == true
        ? c.success
        : trendPositive == false
            ? c.destructive
            : c.accentBlue;
    final tileColor = accentColor ?? trendColor;

    return CleanCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      accentBorderColor: tileColor.withValues(alpha: 0.24),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tileColor.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: tileColor.withValues(alpha: 0.22),
                  ),
                ),
                child: Icon(
                  icon,
                  size: 16,
                  color: tileColor,
                ),
              ),
              const Spacer(),
              if (onTap != null)
                Icon(
                  LucideIcons.arrowUpRight,
                  size: 14,
                  color: tileColor.withValues(alpha: 0.75),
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
