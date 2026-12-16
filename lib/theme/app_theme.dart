import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

/// The room: white, pine green, and four voices of type.
class AppColors {
  const AppColors._();

  static const canvas = Color(0xFFFFFFFF);
  static const panel = Color(0xFFFFFFFF);
  static const panel2 = Color(0xFFF4F9F3);
  static const panel3 = Color(0xFFE8F2E6);
  static const line = Color(0x1F1A4A2C);
  static const lineStrong = Color(0x421A4A2C);
  static const ink = Color(0xFF10261A);
  static const inkSoft = Color(0xFF41624E);
  static const inkFaint = Color(0xFF78917F);
  static const accent = Color(0xFF2C8A4E);
  static const pine = Color(0xFF3F7D5A);
  static const ok = Color(0xFF2F9D5C);
  static const warn = Color(0xFFB07A24);
  static const danger = Color(0xFFBB4740);
}

class AppType {
  const AppType._();

  static const display = TextStyle(
    fontFamily: 'Clash',
    fontWeight: FontWeight.w600,
    letterSpacing: -0.6,
    color: AppColors.ink,
  );

  static const title = TextStyle(
    fontFamily: 'Montserrat',
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static const body = TextStyle(
    fontFamily: 'Quicksand',
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );

  static const small = TextStyle(
    fontFamily: 'Inter',
    fontWeight: FontWeight.w400,
    color: AppColors.inkSoft,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const wordmark = TextStyle(
    fontFamily: 'Michroma',
    letterSpacing: 2.4,
    color: AppColors.ink,
  );
}

class AppTheme {
  const AppTheme._();

  /// One theme, built once: no inherited animation on every frame.
  static ThemeData build() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.canvas,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.accent,
        brightness: Brightness.light,
        surface: AppColors.canvas,
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: 'Quicksand',
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1, space: 1),
    );
  }
}

/// The page curve used everywhere: quick out, soft landing.
const pageCurve = Curves.easeOutCubic;
const pageDuration = Duration(milliseconds: 260);
