import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/settings/presentation/screens/profile_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

class _ProfileIdentity extends AuthController {
  @override
  AuthState build() => AuthState(
    user: User(
      id: 'visual-profile',
      email: 'student@example.invalid',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-10-26T00:00:00Z',
    ),
    profile: ProfileModel(
      id: 'visual-profile',
      email: 'student@example.invalid',
      fullName: 'Test Student',
      studentId: 'TEST-2026',
      phone: '+20 000 000 0000',
      bio: 'Synthetic non-production profile',
      roles: const [UserRole.student],
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: const {'profiles.self_edit'},
  );
}

void main() {
  setUpAll(() async {
    for (final font in [
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
      ('Cairo', 'assets/fonts/Cairo-Regular.ttf'),
      ('Inter', 'assets/fonts/Inter-Regular.ttf'),
    ]) {
      await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
    }
  });
  for (final scenario in [
    (390.0, 844.0, AppLocale.en, false, 1.0),
    (768.0, 1024.0, AppLocale.en, false, 1.0),
    (1366.0, 900.0, AppLocale.en, false, 1.0),
    (390.0, 844.0, AppLocale.en, true, 1.0),
    (320.0, 900.0, AppLocale.ar, false, 2.0),
  ]) {
    testWidgets(
      'profile reference keeps editor and avatar actions at $scenario',
      (tester) async {
        tester.view.physicalSize = Size(scenario.$1, scenario.$2);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.runAsync(() => LocaleSettings.setLocale(scenario.$3));
        addTearDown(
          () => tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en)),
        );
        await tester.pumpWidget(
          TranslationProvider(
            child: ProviderScope(
              overrides: [
                authControllerProvider.overrideWith(_ProfileIdentity.new),
              ],
              child: MaterialApp(
                theme: scenario.$4
                    ? AppTheme.lightThemeFor(scenario.$3.flutterLocale)
                    : AppTheme.darkThemeFor(scenario.$3.flutterLocale),
                locale: scenario.$3.flutterLocale,
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                supportedLocales: AppLocaleUtils.supportedLocales,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scenario.$5)),
                  child: child!,
                ),
                home: const RepaintBoundary(
                  key: ValueKey('profile-reference'),
                  child: ProfileScreen(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final avatar = find.byKey(const ValueKey('profile-reference-avatar'));
        expect(tester.getCenter(avatar).dx, closeTo(scenario.$1 / 2, 1));
        expect(
          tester.widget<CircleAvatar>(avatar).backgroundColor,
          AppColors.gold500,
        );
        expect(find.text('Test Student'), findsWidgets);
        expect(
          find.text(t.ui.formats.student_identifier(value: 'TEST-2026')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        const output = String.fromEnvironment('HORUS_PROFILE_VISUAL_OUTPUT');
        if (output.isNotEmpty) {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey('profile-reference')),
          );
          await tester.runAsync(() async {
            final image = await boundary.toImage();
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final file = File(
              '$output/profile-${scenario.$1.toInt()}-${scenario.$3.languageCode}-${scenario.$4 ? 'light' : 'dark'}.png',
            );
            await file.parent.create(recursive: true);
            await file.writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }
        final name = find.byType(TextFormField).first;
        await tester.ensureVisible(name);
        await tester.enterText(name, '');
        await tester.tap(find.text(t.extracted.save).first);
        await tester.pumpAndSettle();
        expect(find.text(t.extracted.required), findsOneWidget);
        await tester.drag(find.byType(ListView).first, const Offset(0, 1500));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(t.extracted.change_profile_photo));
        await tester.pumpAndSettle();
        expect(find.text(t.extracted.choose_from_gallery), findsOneWidget);
        expect(find.text(t.extracted.take_photo), findsOneWidget);
        expect(
          tester.getSize(find.byType(BottomSheet).last).height,
          lessThan(scenario.$2 / 2),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
