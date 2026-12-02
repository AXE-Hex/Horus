import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/shared/layout/horus_destination.dart';
import 'package:horus/shared/layout/horus_sidebar.dart';

void main() {
  testWidgets('sidebar destination exposes an actionable accessible name', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      var selected = -1;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.centerLeft,
              child: HorusSidebar(
                initiallyExpanded: true,
                showBrand: false,
                navigationLabel: 'Navigation',
                selectedIndex: 0,
                onSelected: (value) => selected = value,
                destinations: const [
                  HorusDestination(
                    route: '/courses',
                    label: 'Courses',
                    icon: Icons.book,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final node = tester.getSemantics(
        find.byKey(const ValueKey('sidebar-/courses')),
      );
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      expect(node.getSemanticsData().label, contains('Courses'));
      await tester.tap(find.byKey(const ValueKey('sidebar-/courses')));
      await tester.pump();
      expect(selected, 0);
    } finally {
      handle.dispose();
    }
  });
}
