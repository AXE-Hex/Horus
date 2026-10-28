import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/router/back_navigation.dart';

void main() {
  for (final (path, fallback) in [
    ('/invoices', '/university'),
    ('/notifications', '/more'),
    ('/manage-groups', '/courses'),
    ('/department-detail', '/colleges-selection'),
    ('/conversations/fixture', '/conversations'),
    ('/create-post', '/feed'),
    ('/unknown-fixture', '/feed'),
  ]) {
    testWidgets('unstacked $path returns to its current domain $fallback', (
      tester,
    ) async {
      final router = GoRouter(
        initialLocation: path,
        overridePlatformDefaultLocation: true,
        routes: [
          GoRoute(
            path: path,
            builder: (context, _) => Scaffold(
              body: TextButton(
                onPressed: context.backToHorus,
                child: const Text('Return to workspace'),
              ),
            ),
          ),
          GoRoute(
            path: fallback,
            builder: (_, _) => const Scaffold(body: Text('Workspace')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(router.canPop(), isFalse, reason: 'Exercise the fallback branch');
      await tester.tap(find.text('Return to workspace'));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, fallback);
      expect(find.text('Workspace'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
