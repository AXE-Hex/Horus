import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/providers/student_grades_provider.dart';

class AcademicSummary {
  const AcademicSummary({
    required this.publishedCourseCount,
    required this.recordedCredits,
    required this.gpa,
  });

  final int publishedCourseCount;
  final int recordedCredits;
  final double? gpa;

  bool get hasPublishedGrades => publishedCourseCount > 0;

  factory AcademicSummary.fromGrades(List<GradeRecord> grades) {
    double totalPoints = 0;
    var totalCredits = 0;
    var publishedCourses = 0;

    for (final grade in grades) {
      if (!grade.isPublished) continue;
      publishedCourses++;
      final credits = grade.course?.creditHours;
      final points = grade.gpaPoints;
      if (credits == null || points == null) continue;
      totalPoints += points * credits;
      totalCredits += credits;
    }

    return AcademicSummary(
      publishedCourseCount: publishedCourses,
      recordedCredits: totalCredits,
      gpa: totalCredits == 0 ? null : totalPoints / totalCredits,
    );
  }
}

final academicSummaryProvider = FutureProvider<AcademicSummary>((ref) async {
  final grades = await ref.watch(studentGradesProvider.future);
  return AcademicSummary.fromGrades(grades);
});
