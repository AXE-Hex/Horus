import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/core/theme/horus_theme_extensions.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('light and dark Material 3 themes expose semantic tokens', () {
    final light = AppTheme.lightTheme;
    final dark = AppTheme.darkTheme;

    expect(light.useMaterial3, isTrue);
    expect(light.scaffoldBackgroundColor, AppColors.lightBackground);
    expect(light.cardTheme.color, AppColors.white);
    expect(dark.useMaterial3, isTrue);
    expect(dark.scaffoldBackgroundColor, AppColors.darkBackground);
    expect(dark.colorScheme.surface, AppColors.navy900);
    expect(dark.colorScheme.secondary, AppColors.navy300);
    expect(light.extension<HorusSemanticColors>()?.danger, isNotNull);
    expect(dark.extension<HorusSemanticColors>()?.danger, isNotNull);
    expect(light.tabBarTheme.indicatorColor, light.colorScheme.primary);
    expect(dark.tabBarTheme.indicatorColor, dark.colorScheme.primary);
  });

  test('locale selects Arabic and English typography families', () {
    expect(
      AppTheme.lightThemeFor(
        const Locale('ar'),
      ).textTheme.bodyMedium?.fontFamily,
      'Cairo',
    );
    expect(
      AppTheme.lightThemeFor(
        const Locale('en'),
      ).textTheme.bodyMedium?.fontFamily,
      'Inter',
    );
  });

  test('semantic container text meets 4.5:1 contrast in both themes', () {
    for (final palette in [
      HorusSemanticColors.light,
      HorusSemanticColors.dark,
    ]) {
      expect(
        _contrast(palette.onSuccessContainer, palette.successContainer),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(palette.onWarningContainer, palette.warningContainer),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(palette.onDangerContainer, palette.dangerContainer),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(palette.onInfoContainer, palette.infoContainer),
        greaterThanOrEqualTo(4.5),
      );
    }
  });
}

double _contrast(Color foreground, Color background) {
  final a = foreground.computeLuminance();
  final b = background.computeLuminance();
  final lighter = a > b ? a : b;
  final darker = a > b ? b : a;
  return (lighter + 0.05) / (darker + 0.05);
}
