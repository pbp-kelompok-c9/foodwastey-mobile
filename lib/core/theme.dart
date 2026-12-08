import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Warna mengikuti token CSS situs web FoodWastey (docs/color-palette.md).
class AppColors {
  static const paper = Color(0xFFFDECD8);
  static const ink = Color(0xFF6D3510);
  static const inkDarker = Color(0xFF261306); // Black Alternative
  static const accent = Color(0xFFa5b17c);
  static const accentDark = Color(0xFF597828);
  static const accentDarkDeep = Color(0xFF435A1E);
  static const accentDarkActive = Color(0xFF283612);
  static const accentLight = Color(0xFFEEF2EA);
  static const accentLightActive = Color(0xFFCCD5BC);
  static const white = Color(0xFFEEF2EA); // White Alternative
  static const semanticRed = Color(0xFF973838);
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.accentDark,
    primary: AppColors.accentDark,
    onPrimary: AppColors.accentLight,
    secondary: AppColors.ink,
    surface: AppColors.paper,
    onSurface: AppColors.inkDarker, // Text color
    error: AppColors.semanticRed,
  );
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.accentLightActive),
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.paper,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.accentDark,
      foregroundColor: AppColors.accentLight,
    ),
    fontFamily: GoogleFonts.dmSans().fontFamily,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.white,
      border: border,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      floatingLabelStyle: TextStyle(
        fontWeight: FontWeight(900),
        color: AppColors.inkDarker,
      ),
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.accentDark, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.accentDark, width: 2),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: AppColors.accentDark, width: 2),
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: AppColors.accentDark,
        foregroundColor: AppColors.white,
      ),
    ),
  );
}
