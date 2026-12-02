import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';

void main() {
  test('page gutters follow available workspace width', () {
    expect(AppSpacing.pageGutterFor(320), 8);
    expect(AppSpacing.pageGutterFor(390), 12);
    expect(AppSpacing.pageGutterFor(768), 16);
    expect(AppSpacing.pageGutterFor(1440), 24);
    expect(AppSpacing.cardPadding, 12);
    expect(AppSpacing.sectionSpacing, 16);
  });

  testWidgets('bounded content uses its own gutter on a wide monitor', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const key = ValueKey('bounded-content');
    await tester.pumpWidget(const MaterialApp(
      home: HorusPageScaffold(
        maxContentWidth: 480,
        body: SizedBox(key: key, width: double.infinity, height: 40),
      ),
    ));
    expect(tester.getSize(find.byKey(key)).width, 456);
    expect(tester.takeException(), isNull);
  });
}
