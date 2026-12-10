import 'package:horus/features/academic/presentation/providers/student_schedule_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';
import 'package:horus/features/academic/presentation/providers/semester_provider.dart';
import 'package:horus/features/academic/domain/course.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:horus/features/shared/data/repositories/shared_repository.dart';

final courseWorkspaceCourseProvider = FutureProvider.autoDispose
    .family<Course?, String>((ref, courseId) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady) return null;
      return ref
          .watch(academicRepositoryProvider)
          .getCourseForWorkspace(courseId);
    });

final courseWorkspaceAnnouncementsProvider = FutureProvider.autoDispose
    .family<List<AnnouncementRecord>, String>((ref, courseId) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady) return const [];
      return ref
          .watch(sharedRepositoryProvider)
          .getAnnouncements(courseId: courseId);
    });

final courseWorkspaceEnrollmentCountProvider = FutureProvider.autoDispose
    .family<int?, String>((ref, courseId) async {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady ||
          !(auth.hasPermission(RolePermission.manageCourses) ||
              auth.hasPermission(RolePermission.manageGrades))) {
        return null;
      }
      final scope = ref.watch(authenticatedUiScopeProvider);
      final count = await ref
          .watch(academicRepositoryProvider)
          .getCourseWorkspaceEnrollmentCount(courseId);
      return ref.mounted && ref.read(authenticatedUiScopeProvider) == scope
          ? count
          : null;
    }, retry: (_, _) => null);

final courseWorkspaceMaterialsProvider = FutureProvider.autoDispose
    .family<List<SharedFileRecord>, String>((ref, courseId) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady) return const [];
      return ref
          .watch(sharedRepositoryProvider)
          .getSharedFiles(courseId: courseId);
    });

final courseWorkspaceScheduleProvider = FutureProvider.autoDispose
    .family<List<StudentScheduleRecord>, String>((ref, courseId) async {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady) return const [];
      if (auth.hasPermission(RolePermission.enrollCourses)) {
        final studentSchedule = await ref.watch(studentScheduleProvider.future);
        return studentSchedule
            .where((item) => item.courseId == courseId)
            .toList(growable: false);
      }
      final semester = await ref.watch(currentSemesterProvider.future);
      if (semester == null) return const [];
      return ref
          .watch(academicRepositoryProvider)
          .getSchedule(
            semester: semester.code,
            semesterId: semester.id,
            courseId: courseId,
          );
    });

final courseWorkspaceExamsProvider = FutureProvider.autoDispose
    .family<List<ExamScheduleRecord>, String>((ref, courseId) async {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady) return const [];
      final semester = await ref.watch(currentSemesterProvider.future);
      if (semester == null) return const [];
      return ref
          .watch(academicRepositoryProvider)
          .getExamSchedule(semester: semester.code, courseId: courseId);
    });
