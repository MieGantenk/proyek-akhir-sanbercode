import 'package:flutter/material.dart';

@immutable
class GameRadarPalette extends ThemeExtension<GameRadarPalette> {
  const GameRadarPalette({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.border,
    required this.accent,
    required this.accentForeground,
    required this.primaryText,
    required this.secondaryText,
    required this.error,
    required this.errorSurface,
    required this.accentSurface,
    required this.accentBorder,
    required this.overlay,
  });

  static const dark = GameRadarPalette(
    background: Color(0xFF0B0E0F),
    surface: Color(0xFF191D24),
    surfaceRaised: Color(0xFF232832),
    border: Color(0xFF2A3039),
    accent: Color(0xFFC8FF00),
    accentForeground: Color(0xFF000000),
    primaryText: Color(0xFFF0F2F5),
    secondaryText: Color(0xFF9BA3AF),
    error: Color(0xFFFF8B8B),
    errorSurface: Color(0xFF351B20),
    accentSurface: Color(0xFF263300),
    accentBorder: Color(0xFF3B5000),
    overlay: Color(0xBB11151A),
  );

  static const light = GameRadarPalette(
    background: Color(0xFFF6F7F9),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFE9EDF2),
    border: Color(0xFFD4DAE2),
    accent: Color(0xFF658000),
    accentForeground: Color(0xFFFFFFFF),
    primaryText: Color(0xFF1A1F24),
    secondaryText: Color(0xFF626D78),
    error: Color(0xFFB3261E),
    errorSurface: Color(0xFFF9DEDC),
    accentSurface: Color(0xFFEAF2D4),
    accentBorder: Color(0xFFBCCB93),
    overlay: Color(0xCCFFFFFF),
  );

  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color border;
  final Color accent;
  final Color accentForeground;
  final Color primaryText;
  final Color secondaryText;
  final Color error;
  final Color errorSurface;
  final Color accentSurface;
  final Color accentBorder;
  final Color overlay;

  @override
  GameRadarPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceRaised,
    Color? border,
    Color? accent,
    Color? accentForeground,
    Color? primaryText,
    Color? secondaryText,
    Color? error,
    Color? errorSurface,
    Color? accentSurface,
    Color? accentBorder,
    Color? overlay,
  }) => GameRadarPalette(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    surfaceRaised: surfaceRaised ?? this.surfaceRaised,
    border: border ?? this.border,
    accent: accent ?? this.accent,
    accentForeground: accentForeground ?? this.accentForeground,
    primaryText: primaryText ?? this.primaryText,
    secondaryText: secondaryText ?? this.secondaryText,
    error: error ?? this.error,
    errorSurface: errorSurface ?? this.errorSurface,
    accentSurface: accentSurface ?? this.accentSurface,
    accentBorder: accentBorder ?? this.accentBorder,
    overlay: overlay ?? this.overlay,
  );

  @override
  GameRadarPalette lerp(
    covariant ThemeExtension<GameRadarPalette>? other,
    double t,
  ) {
    if (other is! GameRadarPalette) return this;
    return GameRadarPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      border: Color.lerp(border, other.border, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentForeground: Color.lerp(
        accentForeground,
        other.accentForeground,
        t,
      )!,
      primaryText: Color.lerp(primaryText, other.primaryText, t)!,
      secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorSurface: Color.lerp(errorSurface, other.errorSurface, t)!,
      accentSurface: Color.lerp(accentSurface, other.accentSurface, t)!,
      accentBorder: Color.lerp(accentBorder, other.accentBorder, t)!,
      overlay: Color.lerp(overlay, other.overlay, t)!,
    );
  }
}
