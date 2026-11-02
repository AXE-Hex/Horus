import 'package:horus/core/data/db_row.dart';
import 'package:horus/features/academic/domain/course.dart';

abstract final class CourseMapper {
  static Course fromJson(Map<String, dynamic> json) {
    final row = DbRow(json, context: 'courses');
    return Course(
      id: row.requiredString('id'),
      code: row.requiredString('code'),
      name: row.requiredString('name_en'),
      nameAr: row.optionalString('name_ar'),
      description: row.optionalString('description'),
      credits: row.requiredInt('credit_hours'),
      departmentId: row.requiredString('department_id'),
      prerequisites: row
          .rowsOrEmpty('course_prerequisites')
          .map((prerequisite) => prerequisiteFromJson(prerequisite.values))
          .toList(),
      isActive: row.boolOr('is_active', true),
    );
  }

  static CoursePrerequisite prerequisiteFromJson(Map<String, dynamic> json) {
    final row = DbRow(json, context: 'course_prerequisites');
    final course = row.optionalRow('prerequisite_course');
    if (course == null) {
      throw const FormatException(
        'course_prerequisites.prerequisite_course is required',
      );
    }
    return CoursePrerequisite(
      courseId: course.requiredString('id'),
      code: course.requiredString('code'),
      nameEn: course.requiredString('name_en'),
      nameAr: course.optionalString('name_ar'),
      minimumGrade: row.requiredDouble('minimum_grade'),
    );
  }
}
