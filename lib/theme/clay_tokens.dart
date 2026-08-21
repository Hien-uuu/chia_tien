import 'package:flutter/material.dart';

/// Token Claymorphism — đọc qua [ClayTokens.of] / ThemeExtension.
class ClayTokens extends ThemeExtension<ClayTokens> {
  const ClayTokens({
    required this.bgGradient,
    required this.surface,
    required this.surfacePressed,
    required this.surfaceRecessed,
    required this.primary,
    required this.primaryDark,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.debt,
    required this.credit,
    required this.shadowOuter,
    required this.shadowHighlight,
    required this.shadowInnerDark,
    required this.shadowInnerLight,
    required this.navDock,
    required this.activeTabBg,
  });

  final Gradient bgGradient;
  final Color surface;
  final Color surfacePressed;
  final Color surfaceRecessed;
  final Color primary;
  final Color primaryDark;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color debt;
  final Color credit;
  final Color shadowOuter;
  final Color shadowHighlight;
  final Color shadowInnerDark;
  final Color shadowInnerLight;
  final Color navDock;
  final Color activeTabBg;

  static const ClayTokens light = ClayTokens(
    bgGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFE3EEFF),
        Color(0xFFF0E8FF),
        Color(0xFFFFF6E8),
      ],
    ),
    surface: Color(0xFFF7F8FC),
    surfacePressed: Color(0xFFECEEF4),
    surfaceRecessed: Color(0xFFE8EBF2),
    primary: Color(0xFF6B5CE7),
    primaryDark: Color(0xFF5243D9),
    textPrimary: Color(0xFF2D3142),
    textSecondary: Color(0xFF6B7280),
    textMuted: Color(0xFF9CA3AF),
    debt: Color(0xFFE11D48),
    credit: Color(0xFF059669),
    shadowOuter: Color(0x296B5CE7),
    shadowHighlight: Color(0x99FFFFFF),
    shadowInnerDark: Color(0x33A3B1C6),
    shadowInnerLight: Color(0xB3FFFFFF),
    navDock: Color(0xFFF7F8FC),
    activeTabBg: Color(0xFFE8E4FF),
  );

  static const ClayTokens dark = ClayTokens(
    bgGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFF141824),
        Color(0xFF1E2235),
        Color(0xFF252A3D),
      ],
    ),
    surface: Color(0xFF2A2F45),
    surfacePressed: Color(0xFF353B55),
    surfaceRecessed: Color(0xFF232838),
    primary: Color(0xFF8B7CF6),
    primaryDark: Color(0xFF6D5CE8),
    textPrimary: Color(0xFFF3F4F8),
    textSecondary: Color(0xFF9CA3B8),
    textMuted: Color(0xFF6B7280),
    debt: Color(0xFFFB7185),
    credit: Color(0xFF34D399),
    shadowOuter: Color(0x66000000),
    shadowHighlight: Color(0x1AFFFFFF),
    shadowInnerDark: Color(0x80000000),
    shadowInnerLight: Color(0x15FFFFFF),
    navDock: Color(0xFF2A2F45),
    activeTabBg: Color(0xFF3D3566),
  );

  static ClayTokens of(BuildContext context) {
    return Theme.of(context).extension<ClayTokens>() ?? ClayTokens.light;
  }

  LinearGradient get primaryGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primary, primaryDark],
      );

  @override
  ClayTokens copyWith({
    Gradient? bgGradient,
    Color? surface,
    Color? surfacePressed,
    Color? surfaceRecessed,
    Color? primary,
    Color? primaryDark,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? debt,
    Color? credit,
    Color? shadowOuter,
    Color? shadowHighlight,
    Color? shadowInnerDark,
    Color? shadowInnerLight,
    Color? navDock,
    Color? activeTabBg,
  }) {
    return ClayTokens(
      bgGradient: bgGradient ?? this.bgGradient,
      surface: surface ?? this.surface,
      surfacePressed: surfacePressed ?? this.surfacePressed,
      surfaceRecessed: surfaceRecessed ?? this.surfaceRecessed,
      primary: primary ?? this.primary,
      primaryDark: primaryDark ?? this.primaryDark,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      debt: debt ?? this.debt,
      credit: credit ?? this.credit,
      shadowOuter: shadowOuter ?? this.shadowOuter,
      shadowHighlight: shadowHighlight ?? this.shadowHighlight,
      shadowInnerDark: shadowInnerDark ?? this.shadowInnerDark,
      shadowInnerLight: shadowInnerLight ?? this.shadowInnerLight,
      navDock: navDock ?? this.navDock,
      activeTabBg: activeTabBg ?? this.activeTabBg,
    );
  }

  @override
  ClayTokens lerp(ThemeExtension<ClayTokens>? other, double t) {
    if (other is! ClayTokens) return this;
    return t < 0.5 ? this : other;
  }
}
