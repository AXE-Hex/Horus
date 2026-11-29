import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/shared/widgets/app_button.dart';

void main() {
  testWidgets(
    'button variants invoke the provided action and loading disables it',
    (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                AppButton(
                  text: 'Continue',
                  onPressed: () => calls++,
                  variant: AppButtonVariant.primary,
                ),
                AppButton(
                  text: 'Working',
                  onPressed: () => calls++,
                  isLoading: true,
                  variant: AppButtonVariant.secondary,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Continue'));
      await tester.tap(find.byType(OutlinedButton));
      expect(calls, 1);
    },
  );

  for (final (theme, direction) in [
    (AppTheme.lightTheme, TextDirection.ltr),
    (AppTheme.darkTheme, TextDirection.rtl),
  ]) {
    testWidgets('button state colors and reflow in ${theme.brightness}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const label = 'A longer localized action';
      const loadingLabel = 'Submitting request';
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: Directionality(
                textDirection: direction,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AppButton(text: label, onPressed: null),
                      const AppButton(
                        text: loadingLabel,
                        onPressed: null,
                        isLoading: true,
                      ),
                      AppButton(text: 'Continue', onPressed: () {}),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      Color? visibleColor(String value) {
        final finder = find.text(value);
        final style = tester.widget<Text>(finder).style;
        return style?.color ??
            DefaultTextStyle.of(tester.element(finder)).style.color;
      }

      expect(visibleColor(label), theme.disabledColor);
      expect(visibleColor('Continue'), theme.colorScheme.onPrimary);
      expect(find.bySemanticsLabel(loadingLabel), findsOneWidget);
      final indicator = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      final fill = theme.elevatedButtonTheme.style!.backgroundColor!.resolve({
        WidgetState.disabled,
      })!;
      final luminances = [
        indicator.color!.computeLuminance(),
        fill.computeLuminance(),
      ]..sort();
      expect(
        (luminances.last + 0.05) / (luminances.first + 0.05),
        greaterThanOrEqualTo(3),
      );
      expect(tester.getSize(find.text(label)).height, greaterThan(40));
      expect(tester.takeException(), isNull);
    });
  }
}
