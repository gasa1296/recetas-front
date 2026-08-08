import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color brandPrimary = Color(0xFF1E293B);
  static const Color brandPrimaryLight = Color(0xFF334155);
  static const Color brandAccent = Color(0xFF6366F1);
  static const Color brandAccentLight = Color(0xFF818CF8);
  static const Color brandSecondary = Color(0xFF64748B);
  static const Color brandBackground = Color(0xFFF8FAFC);
  static const Color brandSurface = Colors.white;
  static const Color brandBorder = Color(0xFFE2E8F0);
  static const Color brandText = Color(0xFF1E293B);
  static const Color brandTextSecondary = Color(0xFF64748B);
  static const Color brandSuccess = Color(0xFF22C55E);
  static const Color brandWarning = Color(0xFFEAB308);
  static const Color brandError = Color(0xFFEF4444);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: brandAccent,
        primary: brandPrimary,
        secondary: brandAccent,
        surface: brandSurface,
        error: brandError,
      ),
      scaffoldBackgroundColor: brandBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: brandSurface,
        foregroundColor: brandPrimary,
        elevation: 0,
        shadowColor: Color(0x0A000000),
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: brandSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: brandBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brandSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: brandAccent, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: brandPrimary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: brandPrimary,
        ),
      ),
    );
  }
}
