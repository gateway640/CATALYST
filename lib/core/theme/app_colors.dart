import 'package:flutter/material.dart';

/// Clean SaaS / FinScope color tokens for Light & Dark modes.
/// Soft cool canvas (#F8FAFC), pure white cards (#FFFFFF), 1px slate borders (#E2E8F0),
/// high-contrast slate ink (#0F172A), and pastel semantic pills.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvasBackground,
    required this.surfaceWhite,
    required this.surfaceMuted,
    required this.borderLight,
    required this.borderSubtle,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primary,
    required this.primaryForeground,
    required this.accentBlue,
    required this.secondary,
    required this.secondaryForeground,
    required this.destructive,
    required this.destructiveBg,
    required this.destructiveBorder,
    required this.destructiveForeground,
    required this.success,
    required this.successBg,
    required this.successBorder,
    required this.warning,
    required this.warningBg,
    required this.warningBorder,
    required this.info,
    required this.infoBg,
    required this.infoBorder,
    required this.ring,
  });

  final Color canvasBackground;
  final Color surfaceWhite;
  final Color surfaceMuted;
  final Color borderLight;
  final Color borderSubtle;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color primary;
  final Color primaryForeground;
  final Color accentBlue;
  final Color secondary;
  final Color secondaryForeground;
  final Color destructive;
  final Color destructiveBg;
  final Color destructiveBorder;
  final Color destructiveForeground;
  final Color success;
  final Color successBg;
  final Color successBorder;
  final Color warning;
  final Color warningBg;
  final Color warningBorder;
  final Color info;
  final Color infoBg;
  final Color infoBorder;
  final Color ring;

  // Backward-compatible aliases so both Clean* and Shad* primitives share one palette.
  Color get background => canvasBackground;
  Color get surfaceSubtle => surfaceMuted;
  Color get card => surfaceWhite;
  Color get border => borderLight;
  Color get foreground => textPrimary;
  Color get mutedForeground => textMuted;

  static const light = AppColors(
    canvasBackground: Color(0xFFF5F7FC),
    surfaceWhite: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFEFF4FF),
    borderLight: Color(0xFFE2E8F0),
    borderSubtle: Color(0xFFEDF2F7),
    borderStrong: Color(0xFFCBD5E1),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
    primary: Color(0xFF2563EB),
    primaryForeground: Color(0xFFFFFFFF),
    accentBlue: Color(0xFF2563EB),
    secondary: Color(0xFFEFF6FF),
    secondaryForeground: Color(0xFF1D4ED8),
    destructive: Color(0xFFDC2626),
    destructiveBg: Color(0xFFFEF2F2),
    destructiveBorder: Color(0xFFFECACA),
    destructiveForeground: Color(0xFFFFFFFF),
    success: Color(0xFF059669),
    successBg: Color(0xFFECFDF5),
    successBorder: Color(0xFFA7F3D0),
    warning: Color(0xFFD97706),
    warningBg: Color(0xFFFFFBEB),
    warningBorder: Color(0xFFFDE68A),
    info: Color(0xFF2563EB),
    infoBg: Color(0xFFEFF6FF),
    infoBorder: Color(0xFFBFDBFE),
    ring: Color(0xFF2563EB),
  );

  static const dark = AppColors(
    canvasBackground: Color(0xFF09090B),
    surfaceWhite: Color(0xFF121215),
    surfaceMuted: Color(0xFF18181B),
    borderLight: Color(0xFF27272A),
    borderSubtle: Color(0xFF1E1E22),
    borderStrong: Color(0xFF3F3F46),
    textPrimary: Color(0xFFFAFAFA),
    textSecondary: Color(0xFFA1A1AA),
    textMuted: Color(0xFF71717A),
    primary: Color(0xFF3B82F6),
    primaryForeground: Color(0xFFFFFFFF),
    accentBlue: Color(0xFF60A5FA),
    secondary: Color(0xFF1E293B),
    secondaryForeground: Color(0xFF93C5FD),
    destructive: Color(0xFFEF4444),
    destructiveBg: Color(0xFF3B1214),
    destructiveBorder: Color(0xFF7F1D1D),
    destructiveForeground: Color(0xFFFAFAFA),
    success: Color(0xFF22C55E),
    successBg: Color(0xFF0D2E1B),
    successBorder: Color(0xFF166534),
    warning: Color(0xFFF59E0B),
    warningBg: Color(0xFF2E1E09),
    warningBorder: Color(0xFF92400E),
    info: Color(0xFF60A5FA),
    infoBg: Color(0xFF172554),
    infoBorder: Color(0xFF1E3A8A),
    ring: Color(0xFFD4D4D8),
  );

  @override
  AppColors copyWith({
    Color? canvasBackground,
    Color? surfaceWhite,
    Color? surfaceMuted,
    Color? borderLight,
    Color? borderSubtle,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? primary,
    Color? primaryForeground,
    Color? accentBlue,
    Color? secondary,
    Color? secondaryForeground,
    Color? destructive,
    Color? destructiveBg,
    Color? destructiveBorder,
    Color? destructiveForeground,
    Color? success,
    Color? successBg,
    Color? successBorder,
    Color? warning,
    Color? warningBg,
    Color? warningBorder,
    Color? info,
    Color? infoBg,
    Color? infoBorder,
    Color? ring,
  }) {
    return AppColors(
      canvasBackground: canvasBackground ?? this.canvasBackground,
      surfaceWhite: surfaceWhite ?? this.surfaceWhite,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      borderLight: borderLight ?? this.borderLight,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderStrong: borderStrong ?? this.borderStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      primary: primary ?? this.primary,
      primaryForeground: primaryForeground ?? this.primaryForeground,
      accentBlue: accentBlue ?? this.accentBlue,
      secondary: secondary ?? this.secondary,
      secondaryForeground: secondaryForeground ?? this.secondaryForeground,
      destructive: destructive ?? this.destructive,
      destructiveBg: destructiveBg ?? this.destructiveBg,
      destructiveBorder: destructiveBorder ?? this.destructiveBorder,
      destructiveForeground:
          destructiveForeground ?? this.destructiveForeground,
      success: success ?? this.success,
      successBg: successBg ?? this.successBg,
      successBorder: successBorder ?? this.successBorder,
      warning: warning ?? this.warning,
      warningBg: warningBg ?? this.warningBg,
      warningBorder: warningBorder ?? this.warningBorder,
      info: info ?? this.info,
      infoBg: infoBg ?? this.infoBg,
      infoBorder: infoBorder ?? this.infoBorder,
      ring: ring ?? this.ring,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      canvasBackground:
          Color.lerp(canvasBackground, other.canvasBackground, t)!,
      surfaceWhite: Color.lerp(surfaceWhite, other.surfaceWhite, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      borderLight: Color.lerp(borderLight, other.borderLight, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryForeground:
          Color.lerp(primaryForeground, other.primaryForeground, t)!,
      accentBlue: Color.lerp(accentBlue, other.accentBlue, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondaryForeground:
          Color.lerp(secondaryForeground, other.secondaryForeground, t)!,
      destructive: Color.lerp(destructive, other.destructive, t)!,
      destructiveBg: Color.lerp(destructiveBg, other.destructiveBg, t)!,
      destructiveBorder:
          Color.lerp(destructiveBorder, other.destructiveBorder, t)!,
      destructiveForeground:
          Color.lerp(destructiveForeground, other.destructiveForeground, t)!,
      success: Color.lerp(success, other.success, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      successBorder: Color.lerp(successBorder, other.successBorder, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      warningBorder: Color.lerp(warningBorder, other.warningBorder, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoBg: Color.lerp(infoBg, other.infoBg, t)!,
      infoBorder: Color.lerp(infoBorder, other.infoBorder, t)!,
      ring: Color.lerp(ring, other.ring, t)!,
    );
  }
}

extension AppColorsBuildContext on BuildContext {
  AppColors get clean =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;

  AppColors get shad => clean;
}
