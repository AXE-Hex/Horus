import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/shared/widgets/app_section_header.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('section action remains usable with large text $direction', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: direction,
            child: MediaQuery(
              data: const MediaQueryData(
                size: Size(320, 640),
                textScaler: TextScaler.linear(2),
              ),
              child: Scaffold(
                body: SizedBox(
                  width: 240,
                  child: HorusSectionHeader(
                    title: 'Upcoming academic deadlines',
                    seeAllText: 'View all activities',
                    onSeeAll: () => presses++,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('View all activities'));
      expect(presses, 1);
    });
  }
}
