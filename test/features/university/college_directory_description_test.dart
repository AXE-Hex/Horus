import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/onboarding/presentation/screens/colleges_screen.dart';

void main() {
  for (final spotlight in [false, true]) {
    testWidgets(
      'directory description appears once with spotlight $spotlight',
      (tester) async {
        await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
        await tester.pumpWidget(
          TranslationProvider(
            child: MaterialApp(
              home: CollegesScreen(
                isOnboarding: false,
                showSpotlight: spotlight,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text(t.onboarding.faculties_directory.subtitle),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('college-search')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
