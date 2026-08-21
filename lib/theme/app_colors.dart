import 'package:flutter/material.dart';

/// Bảng màu thống nhất cho Chia tiền (gradient tím–indigo, nền xám, accent xanh/đỏ).
abstract final class AppColors {
  AppColors._();

  static const Color background = Color(0xFFF8F9FA);
  static const Color surface = Colors.white;
  static const Color surfaceMuted = Color(0xFFF3F4F5);

  static const Color purple = Color(0xFF3525CD);
  static const Color indigo = Color(0xFF4F46E5);

  static const Color textPrimary = Color(0xFF191C1D);
  static const Color textSecondary = Color(0xFF464555);
  static const Color textMuted = Color(0xFF777587);

  static const Color border = Color(0xFFC7C4D8);
  static const Color borderLight = Color(0xFFE1E3E4);

  static const Color green = Color(0xFF006E2F);
  static const Color greenSoft = Color(0xFF6BFF8F);
  static const Color red = Color(0xFFBA1A1A);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment(0.2, -0.2),
    end: Alignment(0.8, 1.2),
    colors: [purple, indigo],
  );

  static List<Color> get categoryGradient => const [purple, indigo];
}
