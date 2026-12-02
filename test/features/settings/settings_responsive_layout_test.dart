import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/onboarding/presentation/screens/language_screen.dart';
import 'package:horus/features/settings/presentation/screens/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _EmptyAuthController extends AuthController {
  @override
  AuthState build() => AuthState();
}

void main() {
  setUpAll(() async {
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf')))
        .load();
    await (FontLoader('Cairo')
          ..addFont(rootBundle.load('assets/fonts/Cairo-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Cairo-Bold.ttf')))
        .load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    await (FontLoader('packages/lucide_icons_flutter/Lucide')..addFont(
          rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'),
        ))
        .load();
  });
  for (final width in [320, 390, 768, 1440]) {
    testWidgets('settings has no layout errors at ${width}px', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.runAsync(
        () => LocaleSettings.setLocale(
          width == 320 ? AppLocale.ar : AppLocale.en,
        ),
      );
      tester.view.physicalSize = Size(width.toDouble(), 960);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(_EmptyAuthController.new),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: ThemeMode.dark,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(width == 320 ? 2 : 1)),
                child: Directionality(
                  textDirection: width == 320
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  child: child!,
                ),
              ),
              home: const RepaintBoundary(
                key: ValueKey('settings-reference'),
                child: SettingsScreen(),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));

      expect(find.byType(SettingsScreen), findsOneWidget);
      const output = String.fromEnvironment('HORUS_SETTINGS_VISUAL_OUTPUT');
      if (output.isNotEmpty) {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('settings-reference')),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage();
          try {
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final file = File('$output/settings-$width.png');
            await file.parent.create(recursive: true);
            await file.writeAsBytes(bytes!.buffer.asUint8List());
          } finally {
            image.dispose();
          }
        });
      }
      await tester.tap(find.byKey(ValueKey(t.extracted.account)));
      await tester.pumpAndSettle();
      expect(find.text(t.auth.login.forgot_password), findsOneWidget);
      expect(tester.takeException(), isNull);
      final scroll = tester.renderObject<RenderBox>(
        find.byType(ListView).first,
      );
      expect(scroll.size.width, lessThanOrEqualTo(width.toDouble()));
    });
  }
  for (final inSettings in [true, false]) {
    testWidgets(
      'Chinese is named in the language picker (settings: $inSettings)',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        await tester.runAsync(
          () => LocaleSettings.setLocale(
            AppLocale.en,
            listenToDeviceLocale: false,
          ),
        );
        await tester.pumpWidget(
          TranslationProvider(
            child: ProviderScope(
              overrides: [
                authControllerProvider.overrideWith(_EmptyAuthController.new),
              ],
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                home: inSettings
                    ? const SettingsScreen()
                    : const LanguageScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        if (inSettings) {
          await tester.tap(find.byKey(ValueKey(t.extracted.language_region)));
          await tester.pumpAndSettle();
          final appLanguage = find.text(t.extracted.app_language);
          await tester.ensureVisible(appLanguage);
          await tester.tap(appLanguage);
          await tester.pumpAndSettle();
        }
        expect(find.text(t.ui.languages.chinese), findsOneWidget);
        expect(find.text(t.ui.languages.german), findsOneWidget);
      },
    );
  }
}
