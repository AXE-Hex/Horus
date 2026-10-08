import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/router/route_arguments.dart';
import 'package:horus/core/router/routes/academic_routes.dart';
import 'package:horus/core/router/routes/home_routes.dart';
import 'package:horus/core/router/routes/onboarding_routes.dart';

class _SignedOutAuth extends AuthController {
  @override
  AuthState build() => const AuthState();
}

Future<void> _expectRecovery(
  WidgetTester tester,
  String path,
  List<RouteBase> routes, {
  Object? extra,
}) async {
  final router = GoRouter(
    initialLocation: path,
    initialExtra: extra,
    routes: routes,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [authControllerProvider.overrideWith(_SignedOutAuth.new)],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.byType(RouteArgumentRecoveryScreen), findsOneWidget);
  router.dispose();
}

void main() {
  testWidgets('required professor route arguments fail recoverably', (
    tester,
  ) async {
    for (final path in [
      '/professor-profile',
      '/manage-tas',
      '/manage-groups',
      '/professor-chat',
    ]) {
      await _expectRecovery(tester, path, academicRoutes);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    await _expectRecovery(
      tester,
      '/professor-profile',
      academicRoutes,
      extra: 'wrong-type',
    );
  });

  testWidgets('institution and onboarding extras fail recoverably', (
    tester,
  ) async {
    await _expectRecovery(tester, '/college-portal', homeRoutes);
    await tester.pumpWidget(const SizedBox.shrink());

    for (final path in [
      '/staff-rating-detail',
      '/submit-rating',
      '/department-detail',
      '/academic-staff',
      '/college-details',
      '/college-departments',
    ]) {
      await _expectRecovery(tester, path, onboardingRoutes);
      await tester.pumpWidget(const SizedBox.shrink());
    }

    await _expectRecovery(
      tester,
      '/department-detail',
      onboardingRoutes,
      extra: {'department': 4, 'color': 'blue'},
    );
  });
}
