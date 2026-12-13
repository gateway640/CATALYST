import 'package:flutter/material.dart';

/// Base-4 spacing tokens for Catalyst Clean SaaS UI.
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

/// Consistent Clean SaaS border radii tokens.
abstract final class CatalystRadius {
  static const double chip = 6;
  static const double control = 8;
  static const double card = 12;
  static const double sheet = 16;

  static double inner(double outer, double padding) {
    final value = outer - padding;
    return value < 4 ? 4 : value;
  }
}

/// Single easing curve and restrained durations.
abstract final class CatalystMotion {
  static const Curve easeOut = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Duration fast = Duration(milliseconds: 140);
  static const Duration medium = Duration(milliseconds: 220);
  static const Duration entrance = Duration(milliseconds: 300);
}

/// Responsive layout breakpoints (360, 600, 900, 1280 reference widths).
abstract final class CatalystBreakpoints {
  static const double phone = 600;
  static const double desktop = 900;
  static const double tablet = 1024;
  static const double maxContentWidth = 1280;
}

/// Semantic pastel & brand slate colors used cleanly without harsh neon gradients.
abstract final class ShadcnColors {
  static const Color blue = Color(0xFF2563EB);
  static const Color indigo = Color(0xFF4F46E5);
  static const Color violet = Color(0xFF7C3AED);
  static const Color pink = Color(0xFFDB2777);
  static const Color emerald = Color(0xFF059669);
  static const Color cyan = Color(0xFF0891B2);
  static const Color teal = Color(0xFF0D9488);
  static const Color amber = Color(0xFFD97706);
  static const Color orange = Color(0xFFEA580C);
  static const Color rose = Color(0xFFDC2626);
  static const Color slate = Color(0xFF475569);

  static const List<Color> purpleGradient = [Color(0xFF475569), Color(0xFF0F172A)];
  static const List<Color> blueGradient = [Color(0xFF2563EB), Color(0xFF1D4ED8)];
  static const List<Color> amberGradient = [Color(0xFFD97706), Color(0xFFB45309)];
  static const List<Color> pinkGradient = [Color(0xFFDC2626), Color(0xFFB91C1C)];
  static const List<Color> emeraldGradient = [Color(0xFF059669), Color(0xFF047857)];
  static const List<Color> cyanGradient = [Color(0xFF0891B2), Color(0xFF0E7490)];
}

/// FinScope / Clean SaaS surface ramp + crisp hairline border tokens.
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
    surfaceDeep: Color(0xFF09090B),
    surfaceCanvas: Color(0xFF09090B),
    surfaceCard: Color(0xFF121215),
    surfaceRaised: Color(0xFF18181B),
    borderHairline: Color(0xFF27272A),
    textPrimary: Color(0xFFFAFAFA),
    textSecondary: Color(0xFFA1A1AA),
    textMuted: Color(0xFF71717A),
    accent: Color(0xFFFAFAFA),
    onAccent: Color(0xFF09090B),
    success: Color(0xFF22C55E),
    danger: Color(0xFFEF4444),
    warning: Color(0xFFF59E0B),
  );

  static const CatalystColors light = CatalystColors(
    surfaceDeep: Color(0xFFFFFFFF),
    surfaceCanvas: Color(0xFFF8FAFC),
    surfaceCard: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFF1F5F9),
    borderHairline: Color(0xFFE2E8F0),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF94A3B8),
    accent: Color(0xFF0F172A),
    onAccent: Color(0xFFFFFFFF),
    success: Color(0xFF059669),
    danger: Color(0xFFDC2626),
    warning: Color(0xFFD97706),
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
