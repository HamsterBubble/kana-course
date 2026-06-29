import 'package:flutter/material.dart';

/// Japanese editorial-inspired theme: warm paper, vermillion accent, generous ma.
class AppTheme {
  static const paper = Color(0xFFFAF8F5);
  static const vermillion = Color(0xFFC45C4A);
  static const moss = Color(0xFF6B8F71);
  static const ink = Color(0xFF2C2C2C);
  static const hairline = Color(0xFFE8E4DF);

  static ThemeData light() {
    final base = ColorScheme.fromSeed(
      seedColor: vermillion,
      brightness: Brightness.light,
      surface: paper,
    );
    return ThemeData(
      colorScheme: base.copyWith(
        primary: vermillion,
        onPrimary: Colors.white,
        secondary: moss,
        surface: paper,
        onSurface: ink,
        outline: hairline,
      ),
      scaffoldBackgroundColor: paper,
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: paper,
        foregroundColor: ink,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: hairline),
        ),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
          color: ink,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
        bodyLarge: TextStyle(fontSize: 16, height: 1.6, color: ink),
        bodyMedium: TextStyle(fontSize: 14, height: 1.5, color: ink),
        bodySmall: TextStyle(fontSize: 12, color: Color(0xFF6B6560)),
      ),
    );
  }
}
