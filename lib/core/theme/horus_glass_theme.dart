import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Legacy surface API resolved to the solid palette from commit 1e002ea.
/// Kept for existing consumers; no transparency or ambient effects remain.
@immutable
class HorusGlassTheme extends ThemeExtension<HorusGlassTheme> {
  const HorusGlassTheme({
    required this.background,
    required this.surface,
    required this.strongSurface,
    required this.border,
    required this.tealGlow,
    required this.goldGlow,
    required this.blueGlow,
  });

  final Color background;
  final Color surface;
  final Color strongSurface;
  final Color border;
  final Color tealGlow;
  final Color goldGlow;
  final Color blueGlow;

  static const light = HorusGlassTheme(
    background: AppColors.lightBackground,
    surface: AppColors.white,
    strongSurface: AppColors.white,
    border: AppColors.neutral100,
    tealGlow: AppColors.transparent,
    goldGlow: AppColors.transparent,
    blueGlow: AppColors.transparent,
  );
  static const dark = HorusGlassTheme(
    background: AppColors.darkBackground,
    surface: AppColors.darkSurface,
    strongSurface: AppColors.darkSurface,
    border: AppColors.navy700,
    tealGlow: AppColors.transparent,
    goldGlow: AppColors.transparent,
    blueGlow: AppColors.transparent,
  );

  static HorusGlassTheme of(BuildContext context) =>
      Theme.of(context).extension<HorusGlassTheme>() ??
      (Theme.of(context).brightness == Brightness.dark ? dark : light);

  Color get opaqueSurface => Color.alphaBlend(surface, background);

  List<BoxShadow> get shadows => [
    BoxShadow(
      color: AppColors.navy900.withValues(alpha: .04),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];

  @override
  HorusGlassTheme copyWith({
    Color? background,
    Color? surface,
    Color? strongSurface,
    Color? border,
    Color? tealGlow,
    Color? goldGlow,
    Color? blueGlow,
  }) => HorusGlassTheme(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    strongSurface: strongSurface ?? this.strongSurface,
    border: border ?? this.border,
    tealGlow: tealGlow ?? this.tealGlow,
    goldGlow: goldGlow ?? this.goldGlow,
    blueGlow: blueGlow ?? this.blueGlow,
  );

  @override
  HorusGlassTheme lerp(covariant HorusGlassTheme? other, double t) {
    if (other == null) return this;
    return HorusGlassTheme(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      strongSurface: Color.lerp(strongSurface, other.strongSurface, t)!,
      border: Color.lerp(border, other.border, t)!,
      tealGlow: Color.lerp(tealGlow, other.tealGlow, t)!,
      goldGlow: Color.lerp(goldGlow, other.goldGlow, t)!,
      blueGlow: Color.lerp(blueGlow, other.blueGlow, t)!,
    );
  }
}
