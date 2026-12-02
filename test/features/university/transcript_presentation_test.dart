import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/providers/student_grades_provider.dart';
import 'package:horus/features/academic/presentation/screens/transcript_screen.dart';

void main() {
  testWidgets('transcript presents recorded values without invented standing', (
    tester,
  ) async {
    final now = DateTime.utc(2026, 10, 1);
    final grade = GradeRecord(
      id: 'grade-1',
      studentId: 'student-1',
      courseId: 'course-1',
      semester: '2026-Fall',
      isPublished: true,
      createdAt: now,
      updatedAt: now,
      gradeLetter: 'A',
      gpaPoints: 4,
      course: const GradeCourseSummary(
        code: 'CS101',
        nameEn: 'Introduction to Computing',
        creditHours: 3,
      ),
    );

    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            studentGradesProvider.overrideWith((ref) async => [grade]),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const TranscriptScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, t.transcript.title), findsOneWidget);
    expect(find.text('CS101'), findsOneWidget);
    expect(find.text('Introduction to Computing'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(find.text('4.00'), findsNWidgets(2));
    expect(find.text('Excellent'), findsNothing);
    expect(find.text('Active'), findsNothing);
    expect(find.text('— / —'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
