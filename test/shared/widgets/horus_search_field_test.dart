import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/shared/widgets/horus_search_field.dart';

void main() {
  testWidgets('search field clears text and notifies with an empty query', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final changes = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: HorusSearchField(
              controller: controller,
              label: 'بحث',
              hintText: 'ابحث عن مقرر',
              clearLabel: 'مسح البحث',
              onChanged: changes.add,
            ),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'CS101');
    await tester.pump();
    expect(controller.text, 'CS101');
    final clearControl = find.byTooltip('مسح البحث');
    expect(tester.getSize(clearControl).width, greaterThanOrEqualTo(44));
    expect(tester.getSize(clearControl).height, greaterThanOrEqualTo(44));
    await tester.tap(clearControl);
    await tester.pump();
    expect(controller.text, isEmpty);
    expect(changes.last, isEmpty);
  });
}
