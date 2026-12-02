class Course {
  final String id;
  final String code;
  final String name;
  final String? nameAr;
  final String? description;
  final int credits;
  final String departmentId;
  final List<CoursePrerequisite> prerequisites;
  final bool isActive;

  Course({
    required this.id,
    required this.code,
    required this.name,
    this.nameAr,
    this.description,
    required this.credits,
    required this.departmentId,
    List<CoursePrerequisite> prerequisites = const [],
    this.isActive = true,
  }) : prerequisites = List.unmodifiable(prerequisites);
}

class CoursePrerequisite {
  final String courseId;
  final String code;
  final String nameEn;
  final String? nameAr;
  final double minimumGrade;

  const CoursePrerequisite({
    required this.courseId,
    required this.code,
    required this.nameEn,
    this.nameAr,
    required this.minimumGrade,
  });
}
