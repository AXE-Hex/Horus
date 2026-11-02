import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/settings/presentation/screens/settings_screen.dart';
import 'package:horus/features/shared/presentation/screens/support_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SettingsTestAuth extends AuthController {
  @override
  AuthState build() => const AuthState();
}

class _SettingsReadyAuth extends AuthController {
  void revoke() => state = state.copyWith(permissionCodes: {});

  @override
  AuthState build() => AuthState(
    user: User(
      id: 'settings-user',
      appMetadata: {},
      userMetadata: {},
      aud: 'authenticated',
      createdAt: '2026-01-01T00:00:00Z',
    ),
    profile: ProfileModel(
      id: 'settings-user',
      email: 'fixture@example.invalid',
      fullName: 'Fixture',
      studentId: 'S123',
      roles: [UserRole.student],
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: {
      RolePermission.viewProfile.code,
      RolePermission.editOwnProfile.code,
    },
  );
}

void main() {
  testWidgets(
    'relocated account tools remain available and react to revocation',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      GoogleFonts.config.allowRuntimeFetching = false;
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(_SettingsReadyAuth.new),
        ],
      );
      final router = GoRouter(
        initialLocation: '/settings',
        routes: [
          GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
          GoRoute(
            path: '/sessions',
            builder: (_, _) =>
                const Scaffold(body: Text('Sessions destination')),
          ),
        ],
      );
      await tester.pumpWidget(
        TranslationProvider(
          child: UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              theme: AppTheme.lightTheme,
              routerConfig: router,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey(t.extracted.account)));
      await tester.pumpAndSettle();
      expect(find.text(t.navigation.digital_id), findsWidgets);
      await tester.ensureVisible(find.text(t.shared.sessions_title));
      await tester.tap(find.text(t.shared.sessions_title));
      await tester.pumpAndSettle();
      expect(find.text('Sessions destination'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      (container.read(authControllerProvider.notifier) as _SettingsReadyAuth)
          .revoke();
      await tester.pumpAndSettle();
      expect(find.text(t.shared.sessions_title), findsNothing);
      expect(find.text(t.navigation.digital_id), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      router.dispose();
      container.dispose();
    },
  );
  testWidgets(
    'feedback stays truthful and support uses the existing destination',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      GoogleFonts.config.allowRuntimeFetching = false;
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final router = GoRouter(
        initialLocation: '/settings',
        routes: [
          GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
          GoRoute(path: '/support', builder: (_, _) => const SupportScreen()),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(_SettingsTestAuth.new),
            ],
            child: MaterialApp.router(
              routerConfig: router,
              theme: AppTheme.lightTheme,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey(t.extracted.notifications)));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(t.extracted.test_notification),
        300,
      );
      await tester.ensureVisible(find.text(t.extracted.test_notification));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.extracted.test_notification));
      await tester.pumpAndSettle();
      expect(find.text(t.extracted.test_notification_sent), findsNothing);
      expect(
        find.widgetWithText(SnackBar, t.shared.coming_soon),
        findsOneWidget,
      );
      ScaffoldMessenger.of(
        tester.element(find.byType(SettingsScreen)),
      ).hideCurrentSnackBar();
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(ValueKey(t.extracted.support_feedback)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey(t.extracted.support_feedback)));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(t.extracted.send_feedback),
        300,
      );
      expect(
        find.descendant(
          of: find.ancestor(
            of: find.text(t.extracted.send_feedback),
            matching: find.byType(ListTile),
          ),
          matching: find.text(t.shared.coming_soon),
        ),
        findsOneWidget,
      );
      expect(find.text(t.extracted.support_center), findsNothing);
      await tester.tap(find.text(t.extracted.send_feedback));
      await tester.pumpAndSettle();
      expect(find.text(t.shared.coming_soon), findsWidgets);
      expect(find.byType(TextField), findsNothing);
      expect(find.text(t.extracted.submit_feedback), findsNothing);
      expect(find.text(t.extracted.thank_you_feedback_submitted), findsNothing);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(t.support.title));
      await tester.tap(find.text(t.support.title));
      await tester.pumpAndSettle();
      expect(find.byType(SupportScreen), findsOneWidget);
      expect(find.text('20 10 0000 0000'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
