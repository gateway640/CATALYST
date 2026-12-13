import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

enum ShadBadgeTone { neutral, primary, success, warning, destructive, info }

class ShadBadge extends StatelessWidget {
  const ShadBadge({
    required this.label,
    this.tone = ShadBadgeTone.neutral,
    this.icon,
    this.pill = true,
    super.key,
  });

  final String label;
  final ShadBadgeTone tone;
  final IconData? icon;
  final bool pill;

  @override
  Widget build(BuildContext context) {
    final c = context.shad;
    final (bg, fg, border) = switch (tone) {
      ShadBadgeTone.neutral => (c.surfaceSubtle, c.mutedForeground, c.border),
      ShadBadgeTone.primary => (
          c.primary.withValues(alpha: 0.08),
          c.primary,
          c.primary.withValues(alpha: 0.2),
        ),
      ShadBadgeTone.success => (
          c.success.withValues(alpha: 0.10),
          c.success,
          c.success.withValues(alpha: 0.25),
        ),
      ShadBadgeTone.warning => (
          c.warning.withValues(alpha: 0.10),
          c.warning,
          c.warning.withValues(alpha: 0.25),
        ),
      ShadBadgeTone.destructive => (
          c.destructive.withValues(alpha: 0.10),
          c.destructive,
          c.destructive.withValues(alpha: 0.25),
        ),
      ShadBadgeTone.info => (
          c.info.withValues(alpha: 0.10),
          c.info,
          c.info.withValues(alpha: 0.25),
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(pill ? 999 : AppTheme.radiusSm),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: fg,
              height: 1.2,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
