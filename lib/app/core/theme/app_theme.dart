import 'package:flutter/material.dart';

import './game_radar_palette.dart';

class AppTheme {
  AppTheme._();

  static final light = _build(GameRadarPalette.light, Brightness.light);
  static final dark = _build(GameRadarPalette.dark, Brightness.dark);

  static ThemeData _build(GameRadarPalette palette, Brightness brightness) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.accent,
      onPrimary: palette.accentForeground,
      secondary: palette.accent,
      onSecondary: palette.accentForeground,
      error: palette.error,
      onError: palette.accentForeground,
      surface: palette.surface,
      onSurface: palette.primaryText,
      onSurfaceVariant: palette.secondaryText,
      outline: palette.border,
      outlineVariant: palette.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.background,
      dividerColor: palette.border,
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.primaryText,
      ),
      extensions: [palette],
    );
  }
}
