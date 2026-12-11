import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palette: roughly 80% white / neutral, 20% red accent.
class AppColors {
  static const primary = Color(0xFFC62828);
  static const tint = Color(0xFFFDECEA);
  static const background = Color(0xFFFFFFFF);
  static const ink = Color(0xFF1F1B1B);
  static const muted = Color(0xFF6E6A6A);
  static const border = Color(0xFFECE8E8);
  static const success = Color(0xFF2E7D32);
  static const warning = Color(0xFFEF6C00);
}

const appGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFE53935), Color(0xFFB71C1C)],
);

ThemeData buildTheme() {
  OutlineInputBorder outline(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c, width: w),
      );
  // Latin text in Inter, Bangla glyphs fall back to Noto Sans Bengali.
  // Only family names are used, so this works with any google_fonts version.
  final latinFont = GoogleFonts.inter().fontFamily;
  final bengaliFont = GoogleFonts.notoSansBengali().fontFamily;
  return ThemeData(
    useMaterial3: true,
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: ZoomPageTransitionsBuilder(),
      TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
      TargetPlatform.windows: ZoomPageTransitionsBuilder(),
      TargetPlatform.linux: ZoomPageTransitionsBuilder(),
      TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
    }),
    fontFamily: latinFont,
    fontFamilyFallback: [if (bengaliFont != null) bengaliFont],
    colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary, primary: AppColors.primary),
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
          color: AppColors.ink, fontSize: 20, fontWeight: FontWeight.w800),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: outline(const Color(0xFFE0DADA)),
      enabledBorder: outline(const Color(0xFFE0DADA)),
      focusedBorder: outline(AppColors.primary, 1.6),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.tint,
    ),
    snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink),
  );
}
