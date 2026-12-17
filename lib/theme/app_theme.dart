import 'package:flutter/material.dart';

import 'palettes.dart';

/// The room: white, pine green, and four voices of type.
class AppColors {
  const AppColors._();

  static Palette _palette = meadow;

  /// Called once when the app starts, and again whenever the room changes.
  static void apply(Palette palette) => _palette = palette;

  static Palette get palette => _palette;

  static Color get canvas => _palette.canvas;
  static Color get panel => _palette.panel;
  static Color get panel2 => _palette.panel2;
  static Color get panel3 => _palette.panel3;
  static Color get line => _palette.border;
  static Color get lineStrong => _palette.borderStrong;
  static Color get ink => _palette.ink;
  static Color get inkSoft => _palette.inkSoft;
  static Color get inkFaint => _palette.inkFaint;
  static Color get accent => _palette.accent;
  static Color get pine => _palette.pine;
  static Color get ok => _palette.ok;
  static Color get warn => _palette.warn;
  static Color get danger => _palette.danger;
}

class AppType {
  const AppType._();

  static TextStyle get display => TextStyle(
    fontFamily: 'Clash',
    fontWeight: FontWeight.w600,
    letterSpacing: -0.6,
    color: AppColors.ink,
  );

  static TextStyle get title => TextStyle(
    fontFamily: 'Montserrat',
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static TextStyle get body => TextStyle(
    fontFamily: 'Quicksand',
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );

  static TextStyle get small => TextStyle(
    fontFamily: 'Inter',
    fontWeight: FontWeight.w400,
    color: AppColors.inkSoft,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static TextStyle get wordmark => TextStyle(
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
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      dividerTheme: DividerThemeData(color: AppColors.line, thickness: 1, space: 1),
    );
  }
}

/// The page curve used everywhere: quick out, soft landing.
const pageCurve = Curves.easeOutCubic;
const pageDuration = Duration(milliseconds: 260);
