import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/navigation/horus_primary_destination.dart';
import 'package:horus/core/navigation/route_domain_map.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/settings/presentation/widgets/profile_more_workspace_shell.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

class _FixtureAuth extends AuthController {
  _FixtureAuth(this.fixture);
  final AuthState fixture;

  @override
  AuthState build() => fixture;
}

AuthState _auth({
  Set<String> permissions = const {'profiles.self_edit'},
  String? studentId,
}) {
  final user = User(
    id: 'arch2-profile-user',
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  );
  return AuthState(
    user: user,
    profile: ProfileModel(
      id: user.id,
      email: 'arch2@example.invalid',
      fullName: 'ARCH-2 Profile User',
      roles: const [UserRole.student],
      studentId: studentId,
      isActive: true,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: permissions,
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required double width,
  String location = '/sessions',
  Set<String> permissions = const {'profiles.self_edit'},
  String? studentId,
  AppLocale locale = AppLocale.en,
  ThemeMode themeMode = ThemeMode.light,
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  LocaleSettings.setLocale(locale);
  await tester.pumpWidget(
    TranslationProvider(
      child: ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(
            () => _FixtureAuth(
              _auth(permissions: permissions, studentId: studentId),
            ),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeMode,
          home: Directionality(
            textDirection: locale == AppLocale.ar
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: ProfileMoreWorkspaceShell(
              location: location,
              child: const Scaffold(body: Text('Profile detail surface')),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('medium Profile / More surfaces contextual navigation', (
    tester,
  ) async {
    await _pump(tester, width: 800);
    expect(find.text('More'), findsWidgets);
    expect(find.text('ARCH-2 Profile User'), findsOneWidget);
    expect(find.text('Security'), findsWidgets);
    expect(find.text('Active Sessions'), findsOneWidget);
    expect(find.text('Profile detail surface'), findsOneWidget);
  });

  testWidgets('compact Profile / More keeps the destination full width', (
    tester,
  ) async {
    await _pump(tester, width: 400);
    expect(find.text('Profile detail surface'), findsOneWidget);
    expect(find.text('ARCH-2 Profile User'), findsNothing);
  });

  testWidgets('expanded Profile / More provides the wide context pane', (
    tester,
  ) async {
    await _pump(tester, width: 1440);
    expect(find.text('ARCH-2 Profile User'), findsOneWidget);
    expect(find.text('Profile detail surface'), findsOneWidget);
  });

  testWidgets('context entries follow permission visibility', (tester) async {
    await _pump(tester, width: 800, permissions: const {});
    expect(find.text('More'), findsWidgets);
    expect(find.text('Active Sessions'), findsNothing);
    expect(find.text('Support & Help'), findsWidgets);
  });

  testWidgets('Digital ID entry requires issued student ID and profile grant', (
    tester,
  ) async {
    await _pump(tester, width: 800, permissions: {'profiles.read'});
    expect(find.text('Digital ID'), findsNothing);
    await _pump(
      tester,
      width: 800,
      permissions: {'profiles.read'},
      studentId: 'ST-1',
    );
    expect(find.text('Digital ID'), findsOneWidget);
    await _pump(
      tester,
      width: 800,
      permissions: {'courses.enroll'},
      studentId: 'ST-1',
    );
    expect(find.text('Digital ID'), findsNothing);
  });

  testWidgets('informational Support remains visible without ticket grant', (
    tester,
  ) async {
    await _pump(tester, width: 800, permissions: {});
    expect(find.text('Support & Help'), findsWidgets);
  });

  testWidgets('Arabic context pane follows RTL direction', (tester) async {
    await _pump(tester, width: 800, locale: AppLocale.ar);
    expect(
      Directionality.of(tester.element(find.text('ARCH-2 Profile User'))),
      TextDirection.rtl,
    );
  });

  testWidgets('Profile / More context shell uses the dark theme', (
    tester,
  ) async {
    await _pump(tester, width: 800, themeMode: ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.text('More').first)).brightness,
      Brightness.dark,
    );
  });

  test('all Profile / More routes select the More primary domain', () {
    for (final route in [
      '/about',
      '/biometrics',
      '/change-password',
      '/digital-id',
      '/language-selection',
      '/notifications',
      '/privacy-policy',
      '/professor-profile',
      '/profile',
      '/sessions',
      '/settings',
      '/support',
      '/theme-selection',
      '/tutorials',
      '/ui-style-selection',
    ]) {
      expect(
        primaryDestinationForLocation(route),
        HorusPrimaryDestination.more,
        reason: route,
      );
    }
  });
}
