import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Dark Mode Colors
  static const Color background = Color(0xFF121c2a);
  static const Color surface = Color(0xFF1e293b);
  static const Color surfaceLow = Color(0xFF1a2333);
  static const Color surfaceHigh = Color(0xFF27313f);
  static const Color primary = Color(0xFF15157d);
  static const Color primaryEnd = Color(0xFF2e3192);
  static const Color accent = Color(0xFF68dba9);
  static const Color accentDim = Color(0xFF4edea3);
  static const Color onSurface = Color(0xFFEAF1FF);
  static const Color onSurfaceMuted = Color(0xFF94A3B8);
  static const Color errorRed = Color(0xFFBA1A1A);
  static const Color divider = Color(0x0DFFFFFF);
  static const Color surfaceContainerLow = Color(0xFF161f2e);
  static const Color surfaceContainerHighest = Color(0xFF2a3544);
  static const Color indigo400 = Color(0xFF818cf8);
  static const Color slate500 = Color(0xFF64748b);

  // Light Mode Colors
  static const Color backgroundLight = Color(0xFFF8F9FF);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color primaryLight = Color(0xFF15157d);
  static const Color accentLight = Color(0xFF006C49);
  static const Color onSurfaceLight = Color(0xFF121c2a);
  static const Color onSurfaceMutedLight = Color(0xFF464652);

  // Text Styles
  static TextStyle manropeExtraBold(double size, {Color? color}) {
    return GoogleFonts.manrope(
      fontSize: size,
      fontWeight: FontWeight.w800,
      color: color ?? onSurface,
    );
  }

  static TextStyle manropeBold(double size, {Color? color}) {
    return GoogleFonts.manrope(
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: color ?? onSurface,
    );
  }

  static TextStyle manropeSemiBold(double size, {Color? color}) {
    return GoogleFonts.manrope(
      fontSize: size,
      fontWeight: FontWeight.w600,
      color: color ?? onSurface,
    );
  }

  static TextStyle interRegular(double size, {Color? color}) {
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: FontWeight.w400,
      color: color ?? onSurface,
    );
  }

  static TextStyle interMedium(double size, {Color? color}) {
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: FontWeight.w500,
      color: color ?? onSurface,
    );
  }

  static TextStyle interBold(double size, {Color? color}) {
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: color ?? onSurface,
    );
  }

  static TextStyle cookieRegular(double size, {Color? color}) {
    return GoogleFonts.cookie(
      fontSize: size,
      fontWeight: FontWeight.w400,
      color: color ?? indigo400,
    );
  }

  static ThemeData dark() => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: primary,
          secondary: accent,
          surface: surface,
          error: errorRed,
          onPrimary: Colors.white,
          onSecondary: background,
          onSurface: onSurface,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: background,
          elevation: 0,
          scrolledUnderElevation: 0,
          titleTextStyle: manropeExtraBold(18, color: onSurface),
          iconTheme: const IconThemeData(color: onSurface),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          hintStyle: interRegular(14, color: onSurfaceMuted),
          prefixIconColor: slate500,
        ),
        cardTheme: const CardThemeData(
          color: surface,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 64),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            textStyle: manropeBold(16),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: onSurface,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            side: const BorderSide(color: Colors.white24),
            textStyle: manropeBold(14),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: onSurfaceMuted,
            textStyle: interMedium(14),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: divider,
          thickness: 1,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: background,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: accent,
          unselectedItemColor: onSurfaceMuted,
        ),
      );

  static ThemeData light() => ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: backgroundLight,
        colorScheme: const ColorScheme.light(
          primary: primaryLight,
          secondary: accentLight,
          surface: surfaceLight,
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: onSurfaceLight,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: backgroundLight,
          elevation: 0,
          scrolledUnderElevation: 0,
          titleTextStyle: manropeExtraBold(18, color: onSurfaceLight),
          iconTheme: const IconThemeData(color: onSurfaceLight),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surfaceLight,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          hintStyle: interRegular(14, color: onSurfaceMutedLight),
          prefixIconColor: onSurfaceMutedLight,
        ),
        cardTheme: const CardThemeData(
          color: surfaceLight,
          elevation: 2,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryLight,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 64),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            textStyle: manropeBold(16, color: Colors.white),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: onSurfaceLight,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            side: const BorderSide(color: Colors.black12),
            textStyle: manropeBold(14, color: onSurfaceLight),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: onSurfaceMutedLight,
            textStyle: interMedium(14, color: onSurfaceMutedLight),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: Colors.black12,
          thickness: 1,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: backgroundLight,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: accentLight,
          unselectedItemColor: onSurfaceMutedLight,
        ),
      );
}
