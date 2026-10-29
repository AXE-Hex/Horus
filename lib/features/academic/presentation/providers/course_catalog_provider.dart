import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';
import 'package:horus/features/academic/presentation/providers/semester_provider.dart';
import 'package:horus/features/academic/domain/course.dart';
import 'package:horus/features/enrollment/enrollment.dart';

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
    final canManageGrades = auth.hasPermission(RolePermission.manageGrades);
    final isTeachingAssistant =
        auth.profile?.roles.contains(UserRole.teachingAssistant) == true;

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
      if (canManageGrades) {
        // The course owner is a valid teaching assignment even when the
        // current semester has not been configured for the demo environment.
        final owned = await academic.getCoursesByProfessor(profileId);
        workspaceIds.addAll(owned.map((course) => course.id));
        final semester = await ref.watch(currentSemesterProvider.future);
        if (semester != null) {
          final assigned = await academic.getCoursesForAssignedProfessor(
            profileId,
            semester.id,
          );
          workspaceIds.addAll(assigned.map((course) => course.id));
        }
      }
      if (isTeachingAssistant) {
        final assigned = await academic.getCoursesForTeachingAssistant(
          profileId,
        );
        workspaceIds.addAll(assigned.map((course) => course.id));
      }
      if (canManageCourses) {
        final profile = auth.profile;
        if (profile?.departmentId case final departmentId?) {
          final scoped = await academic.getCoursesByDepartment(departmentId);
          workspaceIds.addAll(scoped.map((course) => course.id));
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

    if (!canManageCourses && !canManageGrades && !isTeachingAssistant) {
      return const CourseCatalogState(
        courses: [],
        enrolledCourseIds: {},
        workspaceCourseIds: {},
        showCatalog: false,
      );
    }

    final profile = auth.profile;
    final assignedCourses = <Course>[];
    if (isTeachingAssistant) {
      assignedCourses.addAll(
        await academic.getCoursesForTeachingAssistant(profileId),
      );
    }
    if (canManageGrades) {
      assignedCourses.addAll(await academic.getCoursesByProfessor(profileId));
      final semester = await ref.watch(currentSemesterProvider.future);
      if (semester != null) {
        assignedCourses.addAll(
          await academic.getCoursesForAssignedProfessor(profileId, semester.id),
        );
      }
    }
    final managedDepartmentId = profile?.departmentId;
    if (canManageCourses && managedDepartmentId != null) {
      assignedCourses.addAll(
        await academic.getCoursesByDepartment(managedDepartmentId),
      );
    }
    final managedCollegeId = profile?.collegeId;
    if (canManageCourses &&
        auth.hasPermission(RolePermission.manageDepartments) &&
        managedCollegeId != null) {
      final departments = await academic.getDepartments(
        collegeId: managedCollegeId,
      );
      for (final department in departments) {
        final departmentId = department['id'] as String?;
        if (departmentId != null) {
          assignedCourses.addAll(
            await academic.getCoursesByDepartment(departmentId),
          );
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
