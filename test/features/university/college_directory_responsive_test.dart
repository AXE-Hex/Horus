import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/colleges/presentation/legacy_college_data.dart';
import 'package:horus/features/onboarding/presentation/screens/college_details_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/colleges_screen.dart';

void main() {
  testWidgets(
    'institutional directory remains usable across widths, themes, and directions',
    (tester) async {
      for (final width in <double>[320, 390, 600, 768, 1024, 1440, 1920]) {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;

        for (final isDark in [false, true]) {
          for (final direction in [TextDirection.ltr, TextDirection.rtl]) {
            await tester.pumpWidget(
              ProviderScope(
                child: MaterialApp(
                  theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
                  home: Directionality(
                    textDirection: direction,
                    child: const CollegesScreen(isOnboarding: false),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(find.byType(CollegesScreen), findsOneWidget);
            expect(
              tester.takeException(),
              isNull,
              reason: '$width px, $direction',
            );
          }
        }
      }

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    },
  );

  testWidgets(
    'college detail content adapts across widths, themes, and directions',
    (tester) async {
      const college = <String, dynamic>{
        'id': 'test-college',
        'title': _collegeTitle,
        'image': 'assets/not-present.png',
      };
      for (final width in <double>[320, 390, 600, 768, 1024, 1440, 1920]) {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;

        for (final isDark in [false, true]) {
          for (final direction in [TextDirection.ltr, TextDirection.rtl]) {
            await tester.pumpWidget(
              ProviderScope(
                overrides: [
                  legacyCollegeStaffProvider(
                    'test-college',
                  ).overrideWith((ref) async => const []),
                ],
                child: MaterialApp(
                  theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
                  home: Directionality(
                    textDirection: direction,
                    child: const CollegeDetailsScreen(collegeData: college),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(find.byType(CollegeDetailsScreen), findsOneWidget);
            expect(
              tester.takeException(),
              isNull,
              reason: '$width px, $direction',
            );
          }
        }
      }

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    },
  );
}

String _collegeTitle(Translations translations) => 'Test College';
