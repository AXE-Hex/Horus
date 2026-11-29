import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/shared/layout/horus_auth_layout.dart';
import 'package:horus/shared/widgets/app_button.dart';

void main() {
  testWidgets('authentication title is exposed as a navigable heading', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: HorusAuthLayout(
              title: 'Sign in',
              description: 'Account access',
              child: const SizedBox(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .getSemantics(find.text('Sign in'))
            .getSemanticsData()
            .flagsCollection
            .isHeader,
        isTrue,
      );
    } finally {
      handle.dispose();
    }
  });

  testWidgets(
    'busy action retains its accessible name and prevents repeat submission',
    (tester) async {
      final handle = tester.ensureSemantics();
      try {
        var submissions = 0;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AppButton(
                text: 'Submit request',
                isLoading: true,
                onPressed: () => submissions++,
              ),
            ),
          ),
        );
        expect(find.bySemanticsLabel('Submit request'), findsOneWidget);
        await tester.tap(find.byType(ElevatedButton));
        expect(submissions, 0);
      } finally {
        handle.dispose();
      }
    },
  );
}
