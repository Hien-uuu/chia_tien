import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'clay_tokens.dart';

/// ThemeData dùng chung — Claymorphism + font Inter.
class AppTheme {
  AppTheme._();

  static ThemeData light() => _build(ClayTokens.light, Brightness.light);

  static ThemeData dark() => _build(ClayTokens.dark, Brightness.dark);

  static ThemeData _build(ClayTokens clay, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      fontFamily: 'Inter',
      useMaterial3: false,
      brightness: brightness,
      scaffoldBackgroundColor: Colors.transparent,
      primaryColor: clay.primary,
      extensions: [clay],
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: clay.primary,
        onPrimary: Colors.white,
        secondary: clay.primaryDark,
        onSecondary: Colors.white,
        error: clay.debt,
        onError: Colors.white,
        surface: clay.surface,
        onSurface: clay.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: clay.primary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: clay.primary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          fontFamily: 'Inter',
        ),
      ),
      dividerColor: clay.textMuted.withValues(alpha: 0.25),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: clay.surfaceRecessed,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        hintStyle: TextStyle(
          color: clay.textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? clay.surfacePressed : AppColors.textPrimary,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
