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
            color: Color(0x0D0F172A),
            blurRadius: 16,
            offset: Offset(0, 4),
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

/// Jiron-inspired colorful gradient hero summary card with progress bar.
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(CatalystSpacing.s20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradient,
          ),
          borderRadius: BorderRadius.circular(CatalystRadius.card),
          boxShadow: [
            BoxShadow(
              color: gradient.first.withValues(alpha: 0.30),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.24),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 15, color: Colors.white),
                      if (chipLabel != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          chipLabel!,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: gradient.last,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: CatalystSpacing.s16),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: CatalystSpacing.s4),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                color: Colors.white.withValues(alpha: 0.90),
              ),
            ),
            const SizedBox(height: CatalystSpacing.s16),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress.clamp(0.08, 1.0),
                minHeight: 5,
                backgroundColor: Colors.white.withValues(alpha: 0.26),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ],
        ),
      ),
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

/// Jiron-inspired clean white workflow pipeline card (`Pending`, `In Progress`, `Completed`, etc.).
class CatalystPipelineCard extends StatelessWidget {
  const CatalystPipelineCard({
    required this.title,
    required this.items,
    required this.footerLabel,
    this.accentColor = ShadcnColors.blue,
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
    final c = context.colors;
    return CatalystCard(
      padding: const EdgeInsets.all(CatalystSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              if (actionLabel != null && onAction != null)
                TextButton(
                  onPressed: onAction,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Text(
                    actionLabel!,
                    style: TextStyle(fontSize: 12, color: accentColor),
                  ),
                ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s12),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: CatalystSpacing.s12),
              child: Text(
                'All clear — nothing pending.',
                style: TextStyle(fontSize: 12.5, color: c.textMuted),
              ),
            )
          else
            for (final item in items.take(3))
              InkWell(
                onTap: item.onTap,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: item.badgeColor,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          item.badgeCode,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: c.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (item.trailingText != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            item.trailingText!,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: accentColor,
                            ),
                          ),
                        )
                      else if (item.completed)
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: ShadcnColors.emerald,
                        ),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: CatalystSpacing.s8),
          Divider(color: c.borderHairline),
          const SizedBox(height: CatalystSpacing.s8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  footerLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: c.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
