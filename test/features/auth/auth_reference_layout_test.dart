import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/auth/presentation/screens/login_screen.dart';

class _SignedOut extends AuthController {
  @override
  AuthState build() => const AuthState();
}

void main() {
  for (final width in [390.0, 768.0, 1366.0]) {
    testWidgets(
      'reference login stays centered and uses gold primary at $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
        await tester.pumpWidget(
          TranslationProvider(
            child: ProviderScope(
              overrides: [authControllerProvider.overrideWith(_SignedOut.new)],
              child: MaterialApp(
                theme: AppTheme.darkThemeFor(const Locale('en')),
                locale: const Locale('en'),
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                home: const LoginScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final panel = find.byKey(const ValueKey('horus-auth-panel'));
        expect(tester.getSize(panel).width, lessThanOrEqualTo(440));
        expect(tester.getCenter(panel).dx, closeTo(width / 2, 1));
        final logo = find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName ==
                  'assets/images/Logo_dark.png',
        );
        expect(logo, findsOneWidget);
        expect(tester.getCenter(logo).dx, closeTo(width / 2, 1));
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is Image &&
                widget.image is AssetImage &&
                (widget.image as AssetImage).assetName ==
                    'assets/images/HUE1.jpg',
          ),
          findsNothing,
        );
        final submit = find.byType(ElevatedButton);
        await tester.ensureVisible(submit);
        final buttonSurface = find.descendant(
          of: submit,
          matching: find.byType(Material),
        );
        expect(
          tester.widget<Material>(buttonSurface.first).color,
          AppColors.gold500,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
