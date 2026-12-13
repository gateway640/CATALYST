import 'package:flutter/material.dart';

/// Base-4 spacing tokens derived from unslop & Catalyst Design System.
abstract final class CatalystSpacing {
  static const double s2 = 2;
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;
  static const double s48 = 48;
  static const double s64 = 64;
}

/// Nested corner radii tokens.
abstract final class CatalystRadius {
  static const double chip = 8;
  static const double control = 10;
  static const double card = 16;
  static const double sheet = 20;

  static double inner(double outer, double padding) {
    final value = outer - padding;
    return value < 4 ? 4 : value;
  }
}

/// Single easing curve and restrained durations.
abstract final class CatalystMotion {
  static const Curve easeOut = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 220);
  static const Duration entrance = Duration(milliseconds: 320);
}

/// Responsive layout breakpoints (360, 768, 1024, 1440 reference widths).
abstract final class CatalystBreakpoints {
  static const double phone = 600;
  static const double tablet = 1024;
  static const double maxContentWidth = 1440;
}

/// Shadcn & Jiron-inspired multi-color accents & soft gradients.
abstract final class ShadcnColors {
  static const Color blue = Color(0xFF3B82F6);
  static const Color indigo = Color(0xFF6366F1);
  static const Color violet = Color(0xFF8B5CF6);
  static const Color pink = Color(0xFFEC4899);
  static const Color emerald = Color(0xFF10B981);
  static const Color cyan = Color(0xFF06B6D4);
  static const Color teal = Color(0xFF14B8A6);
  static const Color amber = Color(0xFFF59E0B);
  static const Color orange = Color(0xFFF97316);
  static const Color rose = Color(0xFFF43F5E);
  static const Color slate = Color(0xFF64748B);

  static const List<Color> purpleGradient = [Color(0xFF9F7AEA), Color(0xFF8B5CF6)];
  static const List<Color> blueGradient = [Color(0xFF6384FF), Color(0xFF4F6BFF)];
  static const List<Color> amberGradient = [Color(0xFFFBBF24), Color(0xFFF59E0B)];
  static const List<Color> pinkGradient = [Color(0xFFF472B6), Color(0xFFEC4899)];
  static const List<Color> emeraldGradient = [Color(0xFF34D399), Color(0xFF10B981)];
  static const List<Color> cyanGradient = [Color(0xFF38BDF8), Color(0xFF0EA5E9)];
}

/// Graphite + shadcn/ui Light surface ramp + multi-color semantic tokens.
@immutable
class CatalystColors extends ThemeExtension<CatalystColors> {
  const CatalystColors({
    required this.surfaceDeep,
    required this.surfaceCanvas,
    required this.surfaceCard,
    required this.surfaceRaised,
    required this.borderHairline,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.onAccent,
    required this.success,
    required this.danger,
    required this.warning,
  });

  final Color surfaceDeep;
  final Color surfaceCanvas;
  final Color surfaceCard;
  final Color surfaceRaised;
  final Color borderHairline;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color onAccent;
  final Color success;
  final Color danger;
  final Color warning;

  static const CatalystColors dark = CatalystColors(
    surfaceDeep: Color(0xFF0F0F10),
    surfaceCanvas: Color(0xFF141415),
    surfaceCard: Color(0xFF19191B),
    surfaceRaised: Color(0xFF232325),
    borderHairline: Color(0x14EDEDED), // #ededed at ~8%
    textPrimary: Color(0xFFEDEDED),
    textSecondary: Color(0xFFA1A1A6),
    textMuted: Color(0xFF85858B),
    accent: Color(0xFF3B82F6),
    onAccent: Color(0xFFFFFFFF),
    success: Color(0xFF4CC38A),
    danger: Color(0xFFE5484D),
    warning: Color(0xFFF59E0B),
  );

  static const CatalystColors light = CatalystColors(
    surfaceDeep: Color(0xFFFFFFFF),
    surfaceCanvas: Color(0xFFF6F8FC),
    surfaceCard: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFF1F5F9),
    borderHairline: Color(0xFFE8ECF4),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF94A3B8),
    accent: Color(0xFF3B82F6),
    onAccent: Color(0xFFFFFFFF),
    success: Color(0xFF10B981),
    danger: Color(0xFFF43F5E),
    warning: Color(0xFFF59E0B),
  );

  @override
  CatalystColors copyWith({
    Color? surfaceDeep,
    Color? surfaceCanvas,
    Color? surfaceCard,
    Color? surfaceRaised,
    Color? borderHairline,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? onAccent,
    Color? success,
    Color? danger,
    Color? warning,
  }) {
    return CatalystColors(
      surfaceDeep: surfaceDeep ?? this.surfaceDeep,
      surfaceCanvas: surfaceCanvas ?? this.surfaceCanvas,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      borderHairline: borderHairline ?? this.borderHairline,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      success: success ?? this.success,
      danger: danger ?? this.danger,
      warning: warning ?? this.warning,
    );
  }

  @override
  CatalystColors lerp(ThemeExtension<CatalystColors>? other, double t) {
    if (other is! CatalystColors) return this;
    return CatalystColors(
      surfaceDeep: Color.lerp(surfaceDeep, other.surfaceDeep, t)!,
      surfaceCanvas: Color.lerp(surfaceCanvas, other.surfaceCanvas, t)!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      borderHairline: Color.lerp(borderHairline, other.borderHairline, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      success: Color.lerp(success, other.success, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}

extension CatalystThemeX on BuildContext {
  CatalystColors get colors =>
      Theme.of(this).extension<CatalystColors>() ?? CatalystColors.light;
}
