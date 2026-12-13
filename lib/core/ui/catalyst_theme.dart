import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';
import 'catalyst_tokens.dart';

/// Builds Catalyst Material 3 ThemeData adhering strictly to the Clean SaaS / FinScope
/// design language (#F8FAFC canvas, #FFFFFF cards, 1px #E2E8F0 borders, elevation 0).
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
  final cleanColors =
      brightness == Brightness.dark ? AppColors.dark : AppColors.light;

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
      fontSize: 28,
      height: 1.2,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.5,
      color: palette.textPrimary,
    ),
    headlineLarge: baseText.headlineLarge?.copyWith(
      fontSize: 22,
      height: 1.25,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.4,
      color: palette.textPrimary,
    ),
    headlineMedium: baseText.headlineMedium?.copyWith(
      fontSize: 20,
      height: 1.3,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.4,
      color: palette.textPrimary,
    ),
    headlineSmall: baseText.headlineSmall?.copyWith(
      fontSize: 16,
      height: 1.35,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
      color: palette.textPrimary,
    ),
    titleLarge: baseText.titleLarge?.copyWith(
      fontSize: 16,
      height: 1.35,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
      color: palette.textPrimary,
    ),
    titleMedium: baseText.titleMedium?.copyWith(
      fontSize: 14,
      height: 1.4,
      fontWeight: FontWeight.w600,
      color: palette.textPrimary,
    ),
    titleSmall: baseText.titleSmall?.copyWith(
      fontSize: 13.5,
      height: 1.35,
      fontWeight: FontWeight.w500,
      color: palette.textPrimary,
    ),
    bodyLarge: baseText.bodyLarge?.copyWith(
      fontSize: 14,
      height: 1.45,
      fontWeight: FontWeight.w400,
      color: palette.textPrimary,
    ),
    bodyMedium: baseText.bodyMedium?.copyWith(
      fontSize: 13.5,
      height: 1.45,
      fontWeight: FontWeight.w400,
      color: palette.textSecondary,
    ),
    bodySmall: baseText.bodySmall?.copyWith(
      fontSize: 12.5,
      height: 1.4,
      fontWeight: FontWeight.w400,
      color: palette.textMuted,
    ),
    labelMedium: GoogleFonts.jetBrainsMono(
      fontSize: 12,
      height: 1.33,
      fontWeight: FontWeight.w500,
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
    extensions: [palette, cleanColors],
    iconTheme: IconThemeData(size: 18, color: palette.textSecondary),
    dividerTheme: const DividerThemeData(
      color: Color(0xFFF1F5F9),
      thickness: 1,
      space: 1,
    ),
    cardTheme: CardThemeData(
      color: palette.surfaceCard,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CatalystRadius.card),
        side: BorderSide(color: palette.borderHairline, width: 1),
      ),
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: palette.surfaceDeep,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: palette.surfaceDeep,
      foregroundColor: palette.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: 56,
      shape: Border(bottom: BorderSide(color: palette.borderHairline, width: 1)),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: palette.textPrimary,
      unselectedLabelColor: palette.textSecondary,
      indicatorColor: palette.textPrimary,
      dividerColor: palette.borderHairline,
      labelStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
      unselectedLabelStyle:
          const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: palette.surfaceCard,
      selectedColor: palette.surfaceRaised,
      side: BorderSide(color: palette.borderHairline),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CatalystRadius.control),
      ),
      labelStyle: TextStyle(fontSize: 13, color: palette.textPrimary),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: palette.surfaceCard,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CatalystRadius.card),
        side: BorderSide(color: palette.borderHairline, width: 1),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: palette.surfaceCard,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CatalystRadius.sheet),
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      elevation: 0,
      height: 64,
      backgroundColor: palette.surfaceCard,
      surfaceTintColor: Colors.transparent,
      indicatorColor: palette.surfaceRaised,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        elevation: 0,
        backgroundColor: palette.accent,
        foregroundColor: palette.onAccent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CatalystRadius.control),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        elevation: 0,
        backgroundColor: palette.surfaceCard,
        foregroundColor: palette.textPrimary,
        side: BorderSide(color: palette.borderHairline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CatalystRadius.control),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: palette.textPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CatalystRadius.control),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.surfaceCard,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: CatalystSpacing.s12,
        vertical: 11,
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
      hintStyle: TextStyle(color: palette.textMuted, fontSize: 13.5),
      labelStyle: TextStyle(color: palette.textSecondary, fontSize: 13),
    ),
  );
}

/// Tabular monospace numeral helper for serials, PINs, IDs, and logs.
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
