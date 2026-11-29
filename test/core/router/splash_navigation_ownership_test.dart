import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/splash/presentation/screens/splash_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

class _RestoringAuth extends AuthController {
  final _restoredUser = const User(
    id: 'owner',
    appMetadata: {},
    userMetadata: {},
    aud: 'authenticated',
    createdAt: '2026-01-01',
  );

  @override
  AuthState build() => AuthState(user: _restoredUser, isLoading: true);

  void restore() {
    state = AuthState(
      user: _restoredUser,
      profile: ProfileModel(
        id: _restoredUser.id,
        email: 'owner@example.invalid',
        fullName: 'Synthetic owner',
        roles: const [UserRole.student],
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      ),
      permissionCodes: {
        RolePermission.viewProfile.code,
        RolePermission.accessMessaging.code,
      },
    );
  }
}

void main() {
  testWidgets(
    'splash cannot replace a deep link while the router is restoring it',
    (tester) async {
      GoogleFonts.config.allowRuntimeFetching = false;
      final auth = _RestoringAuth();
      final container = ProviderContainer(
        overrides: [authControllerProvider.overrideWith(() => auth)],
      );
      addTearDown(container.dispose);
      container.read(authControllerProvider);
      const route = '/conversations/private-fixture';
      final initial = Uri(
        path: '/splash',
        queryParameters: {'returnTo': route},
      ).toString();
      final router = GoRouter(
        initialLocation: initial,
        routes: [
          GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
          GoRoute(path: '/feed', builder: (_, _) => const SizedBox.shrink()),
          GoRoute(
            path: route,
            builder: (_, _) => const Text('Protected conversation'),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        TranslationProvider(
          child: UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(routerConfig: router),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 4));
      auth.restore();
      await tester.pump();
      expect(
        router.routeInformationProvider.value.uri.queryParameters['returnTo'],
        route,
      );
      router.go(route);
      await tester.pumpAndSettle();
      expect(find.text('Protected conversation'), findsOneWidget);
    },
  );
}
