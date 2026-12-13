import 'package:flutter/material.dart';

import '../catalyst_tokens.dart';

enum CatalystBadgeTone { neutral, accent, success, warning, danger }

/// Pastel pill status badge matching the FinScope aesthetic.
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
    final (bg, fg, border) = switch (tone) {
      CatalystBadgeTone.neutral => (
          const Color(0xFFF1F5F9),
          const Color(0xFF475569),
          const Color(0xFFE2E8F0),
        ),
      CatalystBadgeTone.accent => (
          const Color(0xFFEFF6FF),
          const Color(0xFF2563EB),
          const Color(0xFFBFDBFE),
        ),
      CatalystBadgeTone.success => (
          const Color(0xFFECFDF5),
          const Color(0xFF059669),
          const Color(0xFFA7F3D0),
        ),
      CatalystBadgeTone.warning => (
          const Color(0xFFFFFBEB),
          const Color(0xFFD97706),
          const Color(0xFFFDE68A),
        ),
      CatalystBadgeTone.danger => (
          const Color(0xFFFEF2F2),
          const Color(0xFFDC2626),
          const Color(0xFFFECACA),
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(CatalystRadius.chip),
        border: Border.all(color: border, width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: fg,
          height: 1.15,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// Clean initials or image circular avatar.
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
        border: Border.all(color: c.borderHairline, width: 1),
        image: imageUrl != null && imageUrl!.isNotEmpty
            ? DecorationImage(image: NetworkImage(imageUrl!), fit: BoxFit.cover)
            : null,
      ),
      child: imageUrl == null || imageUrl!.isEmpty
          ? Text(
              _initials,
              style: TextStyle(
                fontSize: size * 0.36,
                fontWeight: FontWeight.w600,
                color: c.textSecondary,
              ),
            )
          : null,
    );
  }
}
