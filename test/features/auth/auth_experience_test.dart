import 'package:flutter/services.dart';
import 'package:horus/shared/layout/horus_auth_layout.dart';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/auth/presentation/screens/login_screen.dart';
import 'package:horus/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:horus/features/auth/presentation/screens/guest_registration_screen.dart';
import 'package:horus/features/welcome/presentation/screens/welcome_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

class _SessionFixture extends AuthController {
  _SessionFixture(this.initial);
  final AuthState initial;
  @override
  AuthState build() => initial;
}

Future<void> _host(WidgetTester tester, Widget screen, AuthState auth) async {
  await tester.pumpWidget(
    TranslationProvider(
      child: ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(() => _SessionFixture(auth)),
        ],
        child: RepaintBoundary(
          key: const ValueKey('auth-visual'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            locale: LocaleSettings.currentLocale.flutterLocale,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            supportedLocales: AppLocaleUtils.supportedLocales,
            home: screen,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.runAsync(
    () => precacheImage(
      const AssetImage('assets/images/HUE1.jpg'),
      tester.element(find.byType(HorusAuthLayout)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    await (FontLoader('Cairo')
          ..addFont(rootBundle.load('assets/fonts/Cairo-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Cairo-Bold.ttf')))
        .load();
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf')))
        .load();
  });
  for (final scenario in [
    (320.0, 1000.0, AppLocale.ar, Brightness.dark, 2.0),
    (390.0, 844.0, AppLocale.en, Brightness.light, 1.0),
    (568.0, 320.0, AppLocale.en, Brightness.dark, 1.0),
    (768.0, 1024.0, AppLocale.ar, Brightness.light, 1.0),
    (1366.0, 900.0, AppLocale.en, Brightness.dark, 1.0),
  ]) {
    for (final screen in <String, Widget>{
      'welcome': const WelcomeScreen(),
      'login': const LoginScreen(),
      'registration': const GuestRegistrationScreen(),
      'recovery': const ForgotPasswordScreen(),
    }.entries) {
      testWidgets(
        '${screen.key} adapts at ${scenario.$1} with scale ${scenario.$5}',
        (tester) async {
          tester.view.physicalSize = Size(scenario.$1, scenario.$2);
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.platformBrightnessTestValue = scenario.$4;
          tester.platformDispatcher.textScaleFactorTestValue = scenario.$5;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(
            tester.platformDispatcher.clearPlatformBrightnessTestValue,
          );
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await tester.runAsync(() => LocaleSettings.setLocale(scenario.$3));
          addTearDown(
            () => tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en)),
          );
          await _host(tester, screen.value, const AuthState());
          expect(tester.takeException(), isNull);
          const output = String.fromEnvironment('HORUS_AUTH_VISUAL_OUTPUT');
          if (output.isNotEmpty) {
            final boundary = tester.renderObject<RenderRepaintBoundary>(
              find.byKey(const ValueKey('auth-visual')),
            );
            await tester.runAsync(() async {
              final image = await boundary.toImage();
              final bytes = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              final file = File(
                '$output/${screen.key}-${scenario.$1.toInt()}.png',
              );
              await file.parent.create(recursive: true);
              await file.writeAsBytes(bytes!.buffer.asUint8List());
              image.dispose();
            });
          }

          expect(find.byType(SingleChildScrollView), findsOneWidget);
        },
      );
    }
  }

  final profile = ProfileModel(
    id: 'current-user',
    email: 'current@horus.edu.eg',
    fullName: 'Current Person',
    roles: const [UserRole.student],
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
  );
  User user(String id) => User(
    id: id,
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: '2026-10-25T00:00:00Z',
  );
  for (final scenario in [
    ('signed out', AuthState(profile: profile), false),
    (
      'mismatched identity',
      AuthState(user: user('other-user'), profile: profile),
      false,
    ),
    (
      'loading identity',
      AuthState(user: user('current-user'), profile: profile, isLoading: true),
      false,
    ),
    (
      'ready identity',
      AuthState(user: user('current-user'), profile: profile),
      true,
    ),
  ]) {
    testWidgets('welcome exposes the name only for ${scenario.$1}', (
      tester,
    ) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      await _host(tester, const WelcomeScreen(), scenario.$2);
      expect(
        find.text(t.auth.experience.greeting(name: profile.fullName)),
        scenario.$3 ? findsOneWidget : findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
