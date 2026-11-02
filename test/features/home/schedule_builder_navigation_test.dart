import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/features/university/presentation/screens/university_home_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

class _FixtureAuth extends AuthController {
  _FixtureAuth(this.fixture);
  final AuthState fixture;
  @override
  AuthState build() => fixture;
}

AuthState _identity(UserRole role, Set<String> permissions) {
  final user = User(
    id: 'local-test',
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: '2026-10-02T00:00:00Z',
  );
  return AuthState(
    user: user,
    profile: ProfileModel(
      id: user.id,
      email: 'local@example.invalid',
      fullName: 'Local test',
      roles: [role],
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: permissions,
  );
}

void main() {
  for (final role in [
    UserRole.dean,
    UserRole.departmentHead,
    UserRole.professor,
  ]) {
    testWidgets('${role.name} can reach existing schedule builder', (
      tester,
    ) async {
      final state = _identity(role, {'schedules.manage'});
      expect(canAccessRouteForState('/control', state), isTrue);
      expect(canAccessRouteForState('/schedule-builder', state), isTrue);
      final router = GoRouter(
        initialLocation: '/university',
        routes: [
          GoRoute(
            path: '/university',
            builder: (_, _) => const UniversityHomeScreen(),
          ),
          GoRoute(
            path: '/schedule-builder',
            builder: (_, _) => const Scaffold(
              body: Text('Existing schedule builder destination'),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(() => _FixtureAuth(state)),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final operations = find.byKey(const ValueKey('university-operations'));
      expect(operations, findsOneWidget);
      await tester.ensureVisible(operations);
      await tester.pumpAndSettle();
      final entry = find.byKey(const ValueKey('/schedule-builder'));
      await tester.ensureVisible(entry);
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(
        find.text('Existing schedule builder destination'),
        findsOneWidget,
      );
    });
  }

  testWidgets('course management alone does not expose schedule builder', (
    tester,
  ) async {
    final state = _identity(UserRole.professor, {'courses.manage'});
    expect(canAccessRouteForState('/schedule-builder', state), isFalse);
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(() => _FixtureAuth(state)),
          ],
          child: const MaterialApp(home: UniversityHomeScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('university-operations')), findsNothing);
    expect(find.byKey(const ValueKey('/schedule-builder')), findsNothing);
  });
}
