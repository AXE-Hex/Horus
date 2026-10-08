import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/shared/layout/horus_app_shell.dart';
import 'package:horus/shared/layout/horus_destination.dart';

void main() {
  const destinations = [
    HorusDestination(route: '/feed', label: 'Feed', icon: Icons.dynamic_feed),
    HorusDestination(route: '/messages', label: 'Messages', icon: Icons.mail),
    HorusDestination(route: '/courses', label: 'Courses', icon: Icons.school),
    HorusDestination(
      route: '/university',
      label: 'University',
      icon: Icons.account_balance,
    ),
    HorusDestination(route: '/more', label: 'More', icon: Icons.person),
  ];

  for (final (width, expectedMode) in [
    (320.0, 'compact'),
    (390.0, 'compact'),
    (600.0, 'medium'),
    (768.0, 'medium'),
    (1024.0, 'expanded'),
    (1440.0, 'large'),
    (1920.0, 'large'),
  ]) {
    testWidgets(
      'active shell uses $expectedMode layout at ${width.toInt()}px',
      (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            home: HorusAppShell(
              workspace: const Scaffold(body: Text('Domain workspace')),
              destinations: destinations,
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              navigationLabel: 'Primary navigation',
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Domain workspace'), findsOneWidget);
        expect(tester.takeException(), isNull);
        switch (expectedMode) {
          case 'compact':
            expect(find.byType(NavigationBar), findsOneWidget);
            expect(find.byType(NavigationDestination), findsNWidgets(5));
            for (final destination in destinations) {
              expect(find.text(destination.label), findsOneWidget);
            }
            expect(find.byType(NavigationRail), findsNothing);
          case 'medium':
            expect(find.byType(NavigationRail), findsOneWidget);
            expect(find.byType(NavigationBar), findsNothing);
          case 'expanded' || 'large':
            expect(find.byType(NavigationRail), findsNothing);
            for (final destination in destinations) {
              expect(find.text(destination.label), findsOneWidget);
            }
        }
      },
    );
  }
}
