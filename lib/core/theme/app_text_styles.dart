import 'package:flutter/material.dart';

class AppTextStyles {
  // Compatibility style getters retained for existing feature screens.
  static TextStyle get displayLarge => TextStyle(
    fontFamily: 'Cairo',
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.25,
  );

  static TextStyle get displayMedium => TextStyle(
    fontFamily: 'Cairo',
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.25,
  );

  static TextStyle get displaySmall => TextStyle(
    fontFamily: 'Cairo',
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );

  static TextStyle get headlineLarge => TextStyle(
    fontFamily: 'Cairo',
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );

  static TextStyle get headlineMedium => TextStyle(
    fontFamily: 'Cairo',
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  static TextStyle get headlineSmall => TextStyle(
    fontFamily: 'Cairo',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  static TextStyle get titleLarge => TextStyle(
    fontFamily: 'Cairo',
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  static TextStyle get titleMedium => TextStyle(
    fontFamily: 'Cairo',
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  static TextStyle get titleSmall => TextStyle(
    fontFamily: 'Cairo',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  // ━━ Body Texts ━━
  static TextStyle get bodyLarge => TextStyle(
    fontFamily: 'Cairo',
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.6,
  );

  static TextStyle get bodyMedium => TextStyle(
    fontFamily: 'Cairo',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.6,
  );

  static TextStyle get bodySmall => TextStyle(
    fontFamily: 'Cairo',
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  // ━━ Labels and Badges ━━
  static TextStyle get labelLarge => TextStyle(
    fontFamily: 'Cairo',
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.4,
  );

  static TextStyle get labelMedium => TextStyle(
    fontFamily: 'Cairo',
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.4,
  );

  static TextStyle get labelSmall => TextStyle(
    fontFamily: 'Cairo',
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 1.3,
  );

  // Academic values use tabular figures so aligned values do not jump widths.
  static TextStyle get numericLarge => TextStyle(
    fontFamily: 'Inter',
    fontSize: 32,
    fontWeight: FontWeight.w700,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle get numericMedium => TextStyle(
    fontFamily: 'Inter',
    fontSize: 20,
    fontWeight: FontWeight.w600,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle get numericSmall => TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  /// TextTheme factory: Arabic receives Cairo and English receives Inter.
  /// Flutter's ambient text scaler remains responsible for user text scaling.
  static TextTheme forLocale(Locale locale) {
    final arabic = locale.languageCode.toLowerCase().startsWith('ar');
    TextStyle make(double size, FontWeight weight, double height) => arabic
        ? TextStyle(
            fontFamily: 'Cairo',
            fontSize: size,
            fontWeight: weight,
            height: height,
          )
        : TextStyle(
            fontFamily: 'Inter',
            fontSize: size,
            fontWeight: weight,
            height: height,
          );

    return TextTheme(
      displayLarge: make(32, FontWeight.w700, 1.25),
      displayMedium: make(28, FontWeight.w700, 1.25),
      displaySmall: make(24, FontWeight.w700, 1.3),
      headlineLarge: make(22, FontWeight.w700, 1.3),
      headlineMedium: make(18, FontWeight.w600, 1.35),
      headlineSmall: make(16, FontWeight.w600, 1.4),
      titleLarge: make(20, FontWeight.w600, 1.35),
      titleMedium: make(18, FontWeight.w600, 1.4),
      titleSmall: make(16, FontWeight.w600, 1.4),
      bodyLarge: make(16, FontWeight.w400, 1.55),
      bodyMedium: make(14, FontWeight.w400, 1.55),
      bodySmall: make(12, FontWeight.w400, 1.5),
      labelLarge: make(14, FontWeight.w600, 1.4),
      labelMedium: make(12, FontWeight.w600, 1.4),
      labelSmall: make(11, FontWeight.w600, 1.35),
    );
  }

  // Legacy Inter numeric aliases retain their historical size and weight.
  static TextStyle get monoLarge => TextStyle(
    fontFamily: 'Inter',
    fontSize: 28,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.5,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle get monoMedium => TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w500,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle get monoSmall => TextStyle(
    fontFamily: 'Inter',
    fontSize: 13,
    fontWeight: FontWeight.w400,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
