import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/roles.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:horus/features/enrollment/data/repositories/enrollment_repository.dart';

class CourseCatalogState {
  const CourseCatalogState({
    required this.courses,
    required this.enrolledCourseIds,
    required this.workspaceCourseIds,
    required this.showCatalog,
  });

  final List<Course> courses;
  final Set<String> enrolledCourseIds;
  final Set<String> workspaceCourseIds;
  final bool showCatalog;

  List<Course> get enrolledCourses => courses
      .where((course) => enrolledCourseIds.contains(course.id))
      .toList(growable: false);

  List<Course> get availableCourses => courses
      .where((course) => !enrolledCourseIds.contains(course.id))
      .toList(growable: false);
}

final courseCatalogProvider = FutureProvider.family<CourseCatalogState, String>(
  (ref, profileId) async {
    final auth = ref.watch(authControllerProvider);
    final academic = ref.watch(academicRepositoryProvider);
    final canEnroll = auth.hasPermission(RolePermission.enrollCourses);
    final canManageCourses = auth.hasPermission(RolePermission.manageCourses);

    if (canEnroll) {
      final coursesFuture = academic.getCourses(limit: 100);
      final enrollmentsFuture = ref
          .watch(enrollmentRepositoryProvider)
          .getStudentEnrollments(profileId, limit: 100);
      final courses = await coursesFuture;
      final enrollments = await enrollmentsFuture;
      final enrolledIds = enrollments
          .where(
            (record) =>
                record.status == EnrollmentStatus.approved ||
                record.status == EnrollmentStatus.pending,
          )
          .map((record) => record.courseId)
          .toSet();
      final workspaceIds = enrollments
          .where((record) => record.status == EnrollmentStatus.approved)
          .map((record) => record.courseId)
          .toSet();
      if (auth.profile?.roles.containsAcademicStaff == true) {
        final assigned = await academic.getCoursesByProfessor(profileId);
        workspaceIds.addAll(assigned.map((course) => course.id));
      }
      if (auth.profile?.roles.contains(UserRole.teachingAssistant) == true) {
        final assigned = await academic.getCoursesForTeachingAssistant(
          profileId,
        );
        workspaceIds.addAll(assigned.map((course) => course.id));
      }
      if (canManageCourses) {
        final profile = auth.profile;
        if (profile?.departmentId case final departmentId?) {
          if (auth.hasPermission(RolePermission.manageDepartments)) {
            final scoped = await academic.getCoursesByDepartment(departmentId);
            workspaceIds.addAll(scoped.map((course) => course.id));
          }
        }
        if (profile?.collegeId case final collegeId?) {
          if (auth.hasPermission(RolePermission.manageDepartments)) {
            final departments = await academic.getDepartments(
              collegeId: collegeId,
            );
            for (final department in departments) {
              final departmentId = department['id'] as String?;
              if (departmentId != null) {
                final scoped = await academic.getCoursesByDepartment(
                  departmentId,
                );
                workspaceIds.addAll(scoped.map((course) => course.id));
              }
            }
          }
        }
      }
      return CourseCatalogState(
        courses: courses,
        enrolledCourseIds: enrolledIds,
        workspaceCourseIds: workspaceIds,
        showCatalog: true,
      );
    }

    if (!canManageCourses) {
      return const CourseCatalogState(
        courses: [],
        enrolledCourseIds: {},
        workspaceCourseIds: {},
        showCatalog: false,
      );
    }

    final profile = auth.profile;
    final assignedCourses = <Course>[];
    if (profile?.roles.contains(UserRole.teachingAssistant) == true) {
      assignedCourses.addAll(
        await academic.getCoursesForTeachingAssistant(profileId),
      );
    }
    if (profile?.roles.containsAcademicStaff == true) {
      assignedCourses.addAll(await academic.getCoursesByProfessor(profileId));
    }
    if (profile?.departmentId case final departmentId?) {
      if (auth.hasPermission(RolePermission.manageDepartments)) {
        assignedCourses.addAll(
          await academic.getCoursesByDepartment(departmentId),
        );
      }
    }
    if (profile?.collegeId case final collegeId?) {
      if (auth.hasPermission(RolePermission.manageDepartments)) {
        final departments = await academic.getDepartments(collegeId: collegeId);
        for (final department in departments) {
          final departmentId = department['id'] as String?;
          if (departmentId != null) {
            assignedCourses.addAll(
              await academic.getCoursesByDepartment(departmentId),
            );
          }
        }
      }
    }

    final uniqueCourses = {
      for (final course in assignedCourses) course.id: course,
    }.values.toList()..sort((a, b) => a.code.compareTo(b.code));
    return CourseCatalogState(
      courses: uniqueCourses,
      enrolledCourseIds: const {},
      workspaceCourseIds: uniqueCourses.map((course) => course.id).toSet(),
      showCatalog: false,
    );
  },
);
