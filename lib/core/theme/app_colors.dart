import 'package:flutter/material.dart';

/// Shadcn-inspired color tokens for Light & Dark modes.
/// Crisp Zinc neutrals, 1px hairline borders, zero drop-shadow clutter.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surfaceSubtle,
    required this.card,
    required this.border,
    required this.borderStrong,
    required this.foreground,
    required this.mutedForeground,
    required this.primary,
    required this.primaryForeground,
    required this.secondary,
    required this.secondaryForeground,
    required this.destructive,
    required this.destructiveForeground,
    required this.success,
    required this.warning,
    required this.info,
    required this.ring,
  });

  final Color background;
  final Color surfaceSubtle;
  final Color card;
  final Color border;
  final Color borderStrong;
  final Color foreground;
  final Color mutedForeground;
  final Color primary;
  final Color primaryForeground;
  final Color secondary;
  final Color secondaryForeground;
  final Color destructive;
  final Color destructiveForeground;
  final Color success;
  final Color warning;
  final Color info;
  final Color ring;

  static const light = AppColors(
    background: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFFAFAFA),
    card: Color(0xFFFFFFFF),
    border: Color(0xFFE4E4E7),
    borderStrong: Color(0xFFD4D4D8),
    foreground: Color(0xFF09090B),
    mutedForeground: Color(0xFF71717A),
    primary: Color(0xFF18181B),
    primaryForeground: Color(0xFFFAFAFA),
    secondary: Color(0xFFF4F4F5),
    secondaryForeground: Color(0xFF18181B),
    destructive: Color(0xFFEF4444),
    destructiveForeground: Color(0xFFFAFAFA),
    success: Color(0xFF16A34A),
    warning: Color(0xFFD97706),
    info: Color(0xFF2563EB),
    ring: Color(0xFF18181B),
  );

  static const dark = AppColors(
    background: Color(0xFF09090B),
    surfaceSubtle: Color(0xFF18181B),
    card: Color(0xFF121215),
    border: Color(0xFF27272A),
    borderStrong: Color(0xFF3F3F46),
    foreground: Color(0xFFFAFAFA),
    mutedForeground: Color(0xFFA1A1AA),
    primary: Color(0xFFFAFAFA),
    primaryForeground: Color(0xFF09090B),
    secondary: Color(0xFF27272A),
    secondaryForeground: Color(0xFFFAFAFA),
    destructive: Color(0xFFEF4444),
    destructiveForeground: Color(0xFFFAFAFA),
    success: Color(0xFF22C55E),
    warning: Color(0xFFF59E0B),
    info: Color(0xFF3B82F6),
    ring: Color(0xFFD4D4D8),
  );

  @override
  AppColors copyWith({
    Color? background,
    Color? surfaceSubtle,
    Color? card,
    Color? border,
    Color? borderStrong,
    Color? foreground,
    Color? mutedForeground,
    Color? primary,
    Color? primaryForeground,
    Color? secondary,
    Color? secondaryForeground,
    Color? destructive,
    Color? destructiveForeground,
    Color? success,
    Color? warning,
    Color? info,
    Color? ring,
  }) {
    return AppColors(
      background: background ?? this.background,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      card: card ?? this.card,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      foreground: foreground ?? this.foreground,
      mutedForeground: mutedForeground ?? this.mutedForeground,
      primary: primary ?? this.primary,
      primaryForeground: primaryForeground ?? this.primaryForeground,
      secondary: secondary ?? this.secondary,
      secondaryForeground: secondaryForeground ?? this.secondaryForeground,
      destructive: destructive ?? this.destructive,
      destructiveForeground:
          destructiveForeground ?? this.destructiveForeground,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      ring: ring ?? this.ring,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      card: Color.lerp(card, other.card, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      foreground: Color.lerp(foreground, other.foreground, t)!,
      mutedForeground: Color.lerp(mutedForeground, other.mutedForeground, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryForeground:
          Color.lerp(primaryForeground, other.primaryForeground, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondaryForeground:
          Color.lerp(secondaryForeground, other.secondaryForeground, t)!,
      destructive: Color.lerp(destructive, other.destructive, t)!,
      destructiveForeground:
          Color.lerp(destructiveForeground, other.destructiveForeground, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      ring: Color.lerp(ring, other.ring, t)!,
    );
  }
}

extension AppColorsBuildContext on BuildContext {
  AppColors get shad =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;
}
