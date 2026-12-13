import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

enum CleanStatusTone { success, warning, danger, neutral, blue }

/// Compact semantic pill using FinScope soft pastel backgrounds & hairline borders.
class CleanStatusBadge extends StatelessWidget {
  const CleanStatusBadge({
    required this.label,
    this.tone = CleanStatusTone.neutral,
    this.icon,
    super.key,
  });

  final String label;
  final CleanStatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final (bg, fg, border) = switch (tone) {
      CleanStatusTone.success => (c.successBg, c.success, c.successBorder),
      CleanStatusTone.warning => (c.warningBg, c.warning, c.warningBorder),
      CleanStatusTone.danger => (
          c.destructiveBg,
          c.destructive,
          c.destructiveBorder,
        ),
      CleanStatusTone.blue => (
          const Color(0xFFEFF6FF),
          c.accentBlue,
          const Color(0xFFBFDBFE),
        ),
      CleanStatusTone.neutral => (c.infoBg, c.info, c.infoBorder),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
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
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: fg,
              height: 1.15,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
