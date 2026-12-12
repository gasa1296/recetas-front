import 'package:flutter/material.dart';

@immutable
class CreaMedPalette extends ThemeExtension<CreaMedPalette> {
  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color primary;
  final Color accent;
  final Color success;
  final Color warning;
  final Color error;
  final Color successBg;
  final Color warningBg;
  final Color errorBg;

  const CreaMedPalette({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.primary,
    required this.accent,
    required this.success,
    required this.warning,
    required this.error,
    required this.successBg,
    required this.warningBg,
    required this.errorBg,
  });

  static const CreaMedPalette light = CreaMedPalette(
    background: Color(0xFFF8FAFC),
    surface: Colors.white,
    surfaceMuted: Color(0xFFF1F5F9),
    border: Color(0xFFE2E8F0),
    textPrimary: Color(0xFF1E293B),
    textSecondary: Color(0xFF64748B),
    primary: Color(0xFF1E293B),
    accent: Color(0xFF6366F1),
    success: Color(0xFF16A34A),
    warning: Color(0xFFD97706),
    error: Color(0xFFDC2626),
    successBg: Color(0xFFF0FDF4),
    warningBg: Color(0xFFFFFBEB),
    errorBg: Color(0xFFFEF2F2),
  );

  static const CreaMedPalette dark = CreaMedPalette(
    background: Color(0xFF0B1120),
    surface: Color(0xFF111827),
    surfaceMuted: Color(0xFF1E293B),
    border: Color(0xFF334155),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFF94A3B8),
    primary: Color(0xFF818CF8),
    accent: Color(0xFF818CF8),
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFBBF24),
    error: Color(0xFFF87171),
    successBg: Color(0xFF052E16),
    warningBg: Color(0xFF451A03),
    errorBg: Color(0xFF450A0A),
  );

  @override
  CreaMedPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? primary,
    Color? accent,
    Color? success,
    Color? warning,
    Color? error,
    Color? successBg,
    Color? warningBg,
    Color? errorBg,
  }) {
    return CreaMedPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      primary: primary ?? this.primary,
      accent: accent ?? this.accent,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      successBg: successBg ?? this.successBg,
      warningBg: warningBg ?? this.warningBg,
      errorBg: errorBg ?? this.errorBg,
    );
  }

  @override
  CreaMedPalette lerp(covariant ThemeExtension<CreaMedPalette>? other, double t) {
    if (other is! CreaMedPalette) return this;
    return CreaMedPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      errorBg: Color.lerp(errorBg, other.errorBg, t)!,
    );
  }
}

extension CreaMedThemeContext on BuildContext {
  CreaMedPalette get palette {
    final theme = Theme.of(this);
    return theme.extension<CreaMedPalette>() ??
        (theme.brightness == Brightness.dark ? CreaMedPalette.dark : CreaMedPalette.light);
  }
}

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

  static const Color darkBackground = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF111827);
  static const Color darkBorder = Color(0xFF1E293B);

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
      extensions: const [CreaMedPalette.light],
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

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: brandAccentLight,
        brightness: Brightness.dark,
        primary: brandAccentLight,
        secondary: brandAccent,
        surface: darkSurface,
        error: brandError,
      ),
      scaffoldBackgroundColor: darkBackground,
      extensions: const [CreaMedPalette.dark],
      appBarTheme: const AppBarTheme(
        backgroundColor: darkSurface,
        foregroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFF334155)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF0F172A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFF334155)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFF334155)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: brandAccentLight, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: brandAccent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: brandAccentLight,
        ),
      ),
    );
  }
}
