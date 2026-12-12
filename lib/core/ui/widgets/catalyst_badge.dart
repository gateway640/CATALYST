import 'package:flutter/material.dart';

import '../catalyst_theme.dart';
import '../catalyst_tokens.dart';

enum CatalystBadgeTone { neutral, accent, success, warning, danger }

/// Quiet monospace status badge without neon glows or emojis.
class CatalystBadge extends StatelessWidget {
  const CatalystBadge({
    required this.label,
    this.tone = CatalystBadgeTone.neutral,
    super.key,
  });

  final String label;
  final CatalystBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = switch (tone) {
      CatalystBadgeTone.neutral => (c.surfaceRaised, c.textSecondary),
      CatalystBadgeTone.accent => (
          c.accent.withValues(alpha: 0.14),
          c.accent,
        ),
      CatalystBadgeTone.success => (
          c.success.withValues(alpha: 0.14),
          c.success,
        ),
      CatalystBadgeTone.warning => (
          c.warning.withValues(alpha: 0.14),
          c.warning,
        ),
      CatalystBadgeTone.danger => (
          c.danger.withValues(alpha: 0.14),
          c.danger,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: CatalystSpacing.s8,
        vertical: CatalystSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(CatalystRadius.chip),
        border: Border.all(color: fg.withValues(alpha: 0.22)),
      ),
      child: Text(
        label,
        style: catalystMonoStyle(
          context,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: fg,
        ),
      ),
    );
  }
}

/// Clean initials or image avatar.
class CatalystAvatar extends StatelessWidget {
  const CatalystAvatar({
    required this.name,
    this.imageUrl,
    this.size = 36,
    super.key,
  });

  final String name;
  final String? imageUrl;
  final double size;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        shape: BoxShape.circle,
        border: Border.all(color: c.borderHairline),
        image: imageUrl != null && imageUrl!.isNotEmpty
            ? DecorationImage(image: NetworkImage(imageUrl!), fit: BoxFit.cover)
            : null,
      ),
      child: imageUrl == null || imageUrl!.isEmpty
          ? Text(
              _initials,
              style: catalystMonoStyle(
                context,
                fontSize: size * 0.36,
                fontWeight: FontWeight.w500,
                color: c.textSecondary,
              ),
            )
          : null,
    );
  }
}
