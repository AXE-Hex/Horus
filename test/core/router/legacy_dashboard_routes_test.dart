import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/router/routes/academic_routes.dart';
import 'package:horus/core/router/routes/home_routes.dart';

void main() {
  for (final (legacyPath, destination, label) in <(String, String, String)>[
    ('/dashboard', '/university', 'University destination'),
    ('/professor-dashboard', '/courses', 'Courses destination'),
    ('/control', '/university', 'University destination'),
    ('/home', '/feed', 'Feed destination'),
  ]) {
    testWidgets('$legacyPath redirects to $destination', (tester) async {
      final router = GoRouter(
        initialLocation: legacyPath,
        routes: [
          ...homeRoutes,
          ...academicRoutes,
          for (final path in ['/feed', '/courses', '/university'])
            GoRoute(
              path: path,
              builder: (context, state) => Scaffold(body: Text(label)),
            ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, destination);
      expect(find.text(label), findsOneWidget);
    });
  }
}
