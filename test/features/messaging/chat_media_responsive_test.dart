import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/messaging/presentation/providers/chat_media_provider.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_media_composer.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

class _Identity extends AuthController {
  @override
  AuthState build() => AuthState(
    user: User(
      id: 'actor',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-11-01T00:00:00Z',
    ),
    profile: ProfileModel(
      id: 'actor',
      email: 'synthetic@horus.local',
      fullName: 'Synthetic actor',
      collegeId: 'college',
      roles: const [UserRole.regularStudent],
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: const {'messaging.access'},
  );
}

void main() {
  for (final (width, height, locale, scale, dark) in [
    (320.0, 568.0, AppLocale.ar, 2.0, true),
    (390.0, 844.0, AppLocale.en, 2.0, false),
    (768.0, 1024.0, AppLocale.ar, 2.0, false),
    (1440.0, 900.0, AppLocale.en, 1.0, true),
  ]) {
    testWidgets(
      'media composer remains navigable at $width px $locale scale $scale',
      (tester) async {
        tester.view.physicalSize = Size(width, height);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.runAsync(() => LocaleSettings.setLocale(locale));
        addTearDown(() => LocaleSettings.setLocale(AppLocale.en));
        await tester.pumpWidget(
          TranslationProvider(
            child: ProviderScope(
              overrides: [
                authControllerProvider.overrideWith(_Identity.new),
                chatMediaSupportedProvider.overrideWith((ref) async => true),
              ],
              child: MaterialApp(
                theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
                locale: locale.flutterLocale,
                supportedLocales: AppLocaleUtils.supportedLocales,
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!,
                ),
                home: const Scaffold(
                  body: ChatMediaComposerButton(conversationId: 'conversation'),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(t.messaging.media.attach));
        await tester.pumpAndSettle();
        final choices = [
          t.messaging.media.document,
          t.messaging.media.photos_videos,
          t.messaging.media.camera,
          t.messaging.media.audio,
          t.messaging.media.contact,
          t.messaging.media.poll,
          t.messaging.media.event,
          t.messaging.media.new_sticker,
        ];
        for (final label in choices) {
          expect(find.text(label), findsOneWidget);
        }
        expect(find.byType(MenuItemButton), findsNWidgets(8));
        expect(find.text(t.messaging.media.record_voice), findsNothing);
        expect(
          find.widgetWithText(FilledButton, t.academic.send_message),
          findsNothing,
          reason: 'No send or empty preview until selection',
        );
        expect(tester.takeException(), isNull);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('chat-attach-document')),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
