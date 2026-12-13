import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';
import 'catalyst_tokens.dart';

/// Builds Catalyst Material 3 ThemeData adhering to Graphite tokens and
/// typography discipline (weights 400-600, tabular figures for metrics).
ThemeData buildCatalystTheme(
  Brightness brightness, {
  Color? brandAccent,
}) {
  final base = brightness == Brightness.dark
      ? CatalystColors.dark
      : CatalystColors.light;
  final palette = brandAccent != null
      ? base.copyWith(accent: brandAccent)
      : base;

  final colorScheme = ColorScheme(
    brightness: brightness,
    primary: palette.accent,
    onPrimary: palette.onAccent,
    secondary: palette.surfaceRaised,
    onSecondary: palette.textPrimary,
    error: palette.danger,
    onError: Colors.white,
    surface: palette.surfaceCard,
    onSurface: palette.textPrimary,
    outline: palette.borderHairline,
    surfaceContainerLowest: palette.surfaceDeep,
    surfaceContainerLow: palette.surfaceCanvas,
    surfaceContainer: palette.surfaceCard,
    surfaceContainerHigh: palette.surfaceRaised,
  );

  final baseText = GoogleFonts.interTextTheme(
    brightness == Brightness.dark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme,
  );

  final textTheme = baseText.copyWith(
    displaySmall: baseText.displaySmall?.copyWith(
      fontSize: 32,
      height: 1.18,
      fontWeight: FontWeight.w500,
      letterSpacing: -0.02 * 32,
      color: palette.textPrimary,
    ),
    headlineMedium: baseText.headlineMedium?.copyWith(
      fontSize: 24,
      height: 1.25,
      fontWeight: FontWeight.w500,
      letterSpacing: -0.01 * 24,
      color: palette.textPrimary,
    ),
    titleLarge: baseText.titleLarge?.copyWith(
      fontSize: 18,
      height: 1.33,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
      color: palette.textPrimary,
    ),
    titleMedium: baseText.titleMedium?.copyWith(
      fontSize: 15,
      height: 1.4,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
      color: palette.textPrimary,
    ),
    bodyLarge: baseText.bodyLarge?.copyWith(
      fontSize: 14,
      height: 1.43,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      color: palette.textPrimary,
    ),
    bodyMedium: baseText.bodyMedium?.copyWith(
      fontSize: 14,
      height: 1.43,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      color: palette.textSecondary,
    ),
    bodySmall: baseText.bodySmall?.copyWith(
      fontSize: 13,
      height: 1.38,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      color: palette.textMuted,
    ),
    labelMedium: GoogleFonts.jetBrainsMono(
      fontSize: 12,
      height: 1.33,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.01 * 12,
      color: palette.textMuted,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: palette.surfaceCanvas,
    canvasColor: palette.surfaceCanvas,
    cardColor: palette.surfaceCard,
    dividerColor: palette.borderHairline,
    textTheme: textTheme,
    extensions: [
      palette,
      brightness == Brightness.dark ? AppColors.dark : AppColors.light,
    ],
    iconTheme: IconThemeData(
      size: 18,
      color: palette.textSecondary,
    ),
    dividerTheme: DividerThemeData(
      color: palette.borderHairline,
      thickness: 1,
      space: 1,
    ),
    cardTheme: CardThemeData(
      color: palette.surfaceCard,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CatalystRadius.card),
        side: BorderSide(color: palette.borderHairline),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: palette.surfaceCard,
      foregroundColor: palette.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: Border(bottom: BorderSide(color: palette.borderHairline)),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: palette.accent,
      unselectedLabelColor: palette.textSecondary,
      indicatorColor: palette.accent,
      dividerColor: palette.borderHairline,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: palette.surfaceCard,
      selectedColor: palette.accent.withValues(alpha: 0.12),
      side: BorderSide(color: palette.borderHairline),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CatalystRadius.control),
      ),
      labelStyle: TextStyle(fontSize: 13, color: palette.textPrimary),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: palette.surfaceCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CatalystRadius.sheet),
        side: BorderSide(color: palette.borderHairline),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: palette.surfaceCard,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CatalystRadius.sheet),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.surfaceCard,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: CatalystSpacing.s12,
        vertical: CatalystSpacing.s12,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(CatalystRadius.control),
        borderSide: BorderSide(color: palette.borderHairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(CatalystRadius.control),
        borderSide: BorderSide(color: palette.borderHairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(CatalystRadius.control),
        borderSide: BorderSide(color: palette.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(CatalystRadius.control),
        borderSide: BorderSide(color: palette.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(CatalystRadius.control),
        borderSide: BorderSide(color: palette.danger, width: 1.5),
      ),
      hintStyle: TextStyle(color: palette.textMuted, fontSize: 14),
      labelStyle: TextStyle(color: palette.textSecondary, fontSize: 13),
    ),
  );
}

/// Monospace tabular numeral helper for metrics, PINs, marks, and counts.
TextStyle catalystMonoStyle(
  BuildContext context, {
  double fontSize = 13,
  FontWeight fontWeight = FontWeight.w500,
  Color? color,
}) {
  return GoogleFonts.jetBrainsMono(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color ?? context.colors.textPrimary,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
