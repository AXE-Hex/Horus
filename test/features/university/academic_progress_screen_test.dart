import 'package:horus/features/academic/presentation/providers/academic_summary_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/presentation/screens/academic_progress_screen.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/providers/student_grades_provider.dart';
import 'package:horus/features/academic/presentation/screens/grades_screen.dart';
import 'package:horus/shared/widgets/app_card.dart';

Future<void> _pumpProgress(
  WidgetTester tester, {
  AppLocale locale = AppLocale.en,
  bool dark = false,
}) async {
  LocaleSettings.setLocale(locale);
  await tester.pumpWidget(
    TranslationProvider(
      child: ProviderScope(
        overrides: [
          academicSummaryProvider.overrideWith(
            (ref) async => const AcademicSummary(
              publishedCourseCount: 0,
              recordedCredits: 12,
              gpa: null,
            ),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          locale: locale.flutterLocale,
          home: const AcademicProgressScreen(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'academic progress presents current credits and honest unknown totals',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final width in [
        320.0,
        390.0,
        600.0,
        768.0,
        1024.0,
        1440.0,
        1920.0,
      ]) {
        tester.view.physicalSize = Size(width, 900);
        await _pumpProgress(tester);

        expect(find.text('12'), findsOneWidget, reason: 'width=$width');
        expect(find.text('University Requirements'), findsOneWidget);
        expect(find.text('— / —'), findsNWidgets(4));
        expect(tester.takeException(), isNull, reason: 'width=$width');
      }
      addTearDown(tester.view.resetPhysicalSize);
    },
  );

  testWidgets('academic progress uses theme surfaces in dark mode', (
    tester,
  ) async {
    await _pumpProgress(tester, dark: true);

    expect(find.text('12'), findsOneWidget);
    expect(find.byType(AppCard), findsNWidgets(5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('academic progress supports Arabic RTL', (tester) async {
    await _pumpProgress(tester, locale: AppLocale.ar);

    expect(
      find.text('١٢').evaluate().isNotEmpty ||
          find.text('12').evaluate().isNotEmpty,
      isTrue,
    );
    expect(find.text('متطلبات الجامعة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('grades use themed cards and preserve missing grade values', (
    tester,
  ) async {
    LocaleSettings.setLocale(AppLocale.en);
    final now = DateTime.utc(2026, 1, 1);
    tester.view.physicalSize = const Size(768, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            studentGradesProvider.overrideWith(
              (ref) async => [
                GradeRecord(
                  id: 'grade-1',
                  studentId: 'student-1',
                  courseId: 'BIO101',
                  semester: '2025-Fall',
                  isPublished: true,
                  createdAt: now,
                  updatedAt: now,
                  course: const GradeCourseSummary(
                    creditHours: 3,
                    code: 'BIO101',
                    nameEn: 'Biology',
                  ),
                ),
              ],
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: const GradesScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Biology'), findsOneWidget);
    expect(find.text('BIO101'), findsOneWidget);
    expect(find.text(t.academic.cumulative_gpa), findsOneWidget);
    expect(find.text(t.academic.credits_1), findsNWidgets(2));
    expect(find.text(t.academic.rank), findsNothing);
    expect(
      tester.getTopLeft(find.text(t.academic.cumulative_gpa)).dy,
      tester.getTopLeft(find.text(t.academic.credits_1).first).dy,
    );
    expect(find.text('—'), findsWidgets);
    expect(find.text('0.0'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
