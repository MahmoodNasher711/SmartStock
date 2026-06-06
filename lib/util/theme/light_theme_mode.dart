import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppLightTheme {
  static ThemeData get theme {
    // Generate color scheme from the brand color (Electric Blue)
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF2962FF),
      brightness: Brightness.light,
    );

    // Get default text theme
    final baseTextTheme = ThemeData.light().textTheme;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      // Apply Google Fonts Cairo
      textTheme: GoogleFonts.cairoTextTheme(baseTextTheme).copyWith(
        displayLarge: GoogleFonts.cairo(
          textStyle: baseTextTheme.displayLarge?.copyWith(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        // Remove hardcoded colors/elevations and rely on M3 defaults
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        // Rely on M3 defaults
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
          // M3 ElevatedButton handles shape and color automatically
        ),
      ),
      cardTheme: const CardThemeData(
        // Rely on M3 defaults
        margin: EdgeInsets.all(16),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: colorScheme.primary,
            width: 2.0,
          ),
        ),
        contentPadding: const EdgeInsets.all(20),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: const DividerThemeData(
        thickness: 1.0,
        space: 16,
      ),
    );
  }
}
