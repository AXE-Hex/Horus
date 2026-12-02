import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/shared/widgets/app_section_header.dart';

void main() {
  setUpAll(() async {
    await (FontLoader(
      'Inter',
    )..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))).load();
  });
  for (final hasAction in [false, true]) {
    testWidgets(
      'enlarged heading uses the available width with action $hasAction',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          var activations = 0;
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.lightThemeFor(const Locale('de')),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(2)),
                child: child!,
              ),
              home: Scaffold(
                body: Center(
                  child: SizedBox(
                    width: hasAction ? 400 : 280,
                    child: HorusSectionHeader(
                      title: 'Kontorollen',
                      onSeeAll: hasAction ? () => activations++ : null,
                      seeAllText: hasAction ? 'Alle' : null,
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final paragraph = tester.renderObject<RenderParagraph>(
            find.text('Kontorollen'),
          );
          final lines = paragraph
              .getBoxesForSelection(
                const TextSelection(baseOffset: 0, extentOffset: 11),
              )
              .map((box) => box.top)
              .toSet();
          expect(
            lines.length,
            1,
            reason:
                'The heading fits the real remaining row width without an empty spacer.',
          );
          expect(
            tester
                .getSemantics(find.text('Kontorollen'))
                .getSemanticsData()
                .flagsCollection
                .isHeader,
            isTrue,
          );
          if (hasAction) {
            await tester.tap(find.text('Alle'));
            expect(activations, 1);
          }
          expect(tester.takeException(), isNull);
        } finally {
          semantics.dispose();
        }
      },
    );
  }
}
