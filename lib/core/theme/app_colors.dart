import 'package:flutter/material.dart';

/// Canonical Horus palette. Feature screens should use theme roles first and
/// these scale values only for branded or semantic accents.
abstract final class AppColors {
  static List<Color> referenceSurface(bool dark) =>
      dark ? [darkSurface, darkBackground] : [lightSurface, lightBackground];
  static Color referenceLine(bool dark) =>
      gold500.withValues(alpha: dark ? .18 : .12);
  static List<Color> surfaceDepth(Color surface) => [
    surface,
    surface.withValues(alpha: .82),
  ];

  static const transparent = Color(0x00FFFFFF);
  static const onMedia70 = Color(0xB3FFFFFF);
  static const onMedia24 = Color(0x3DFFFFFF);
  static const onMedia38 = Color(0x61FFFFFF);
  static const onMedia10 = Color(0x1AFFFFFF);
  static const scrim87 = Color(0xDD071626);
  static const scrim54 = Color(0x8A071626);
  static const navy900Alpha40 = Color(0x40081C3B);
  static const navy900Alpha0A = Color(0x0A081C3B);
  static const navy900Alpha10 = Color(0x10081C3B);
  static const navy900Alpha14 = Color(0x14081C3B);
  static const navy900Alpha1A = Color(0x1A081C3B);
  static const navy900Alpha66 = Color(0x66081C3B);
  static const navy950AlphaF0 = Color(0xF0071626);

  static const navy950 = Color(0xFF071626);
  static const navy900 = Color(0xFF081C3B);
  static const navy800 = Color(0xFF11253D);
  static const navy700 = Color(0xFF10375F);
  static const navy600 = navy700;
  static const navy500 = navy700;
  static const navy400 = gold500;
  static const navy300 = neutral100;
  static const navy200 = neutral100;
  static const navy100 = lightBackground;

  static const gold900 = Color(0xFF90651E);
  static const gold700 = gold900;
  static const gold600 = gold900;
  static const gold500 = Color(0xFFD4A849);
  static const gold400 = gold500;
  static const gold300 = gold500;

  static const white = Color(0xFFFFFFFF);
  static const warmWhite = white;
  static const neutral050 = lightBackground;
  static const neutral100 = Color(0xFFEDF4FB);
  static const neutral200 = neutral100;
  static const neutral300 = neutral100;
  static const neutral400 = neutral100;
  static const neutral500 = neutral900;
  static const neutral600 = neutral900;
  static const neutral700 = neutral900;
  static const neutral800 = navy800;
  static const neutral900 = Color(0xFF142943);

  static const success = navy700;
  static const successContainer = lightBackground;
  static const warning = gold900;
  static const warningContainer = lightBackground;
  static const danger = gold900;
  static const dangerContainer = lightBackground;
  static const info = navy700;
  static const infoContainer = lightBackground;

  static const lightBackground = Color(0xFFF5F7FB);
  static const lightSurface = white;
  static const darkBackground = navy950;
  static const darkSurface = navy800;
  static const darkSurfaceElevated = navy800;

  // Compatibility gradients for legacy surfaces while they are migrated.
  static const goldGradient = LinearGradient(
    colors: [gold400, gold600],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const universityCardGradient = LinearGradient(
    colors: [navy700, navy900],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const navy050 = lightBackground;
  static const gold100 = lightBackground;
  static const gold050 = lightBackground;
  static const successBg = lightBackground;
  static const warningBg = lightBackground;
  static const dangerBg = lightBackground;
  static const infoBg = lightBackground;
  static const onSuccessBg = navy700;
  static const onWarningBg = gold700;
  static const onDangerBg = gold700;
  static const onInfoBg = navy700;
  static const successDark = neutral100;
  static const onSuccessDark = navy950;
  static const successContainerDark = navy800;
  static const onSuccessContainerDark = neutral100;
  static const warningDark = gold500;
  static const onWarningDark = navy950;
  static const warningContainerDark = navy800;
  static const onWarningContainerDark = neutral100;
  static const dangerDark = gold500;
  static const onDangerDark = navy950;
  static const dangerContainerDark = navy800;
  static const onDangerContainerDark = neutral100;
  static const infoDark = neutral100;
  static const onInfoDark = navy950;
  static const infoContainerDark = navy800;
  static const onInfoContainerDark = neutral100;
  static const lightHover = neutral100;
  static const lightPressed = neutral100;
  static const lightSelected = neutral100;
  static const lightFocus = navy700;
  static const darkHover = navy700;
  static const darkPressed = navy700;
  static const darkSelected = navy700;
  static const darkFocus = gold500;
  static const disabledLight = neutral600;
  static const disabledDark = neutral100;
  static const goldTextGradient = goldGradient;
}
