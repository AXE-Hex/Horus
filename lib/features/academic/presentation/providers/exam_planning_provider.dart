import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/features/academic/data/models/exam_planning_models.dart';
import 'package:horus/features/academic/data/repositories/exam_planning_repository.dart';

bool canManageExamPlanning(AuthState auth) =>
    auth.isReady &&
    auth.hasPermission(RolePermission.manageSchedules) &&
    auth.profile?.collegeId != null &&
    auth.profile!.roles.any(
      (role) =>
          role == UserRole.dean ||
          role == UserRole.departmentHead ||
          role == UserRole.professor,
    );

final examPlanningTermsProvider =
    FutureProvider.autoDispose<List<ExamPlanningTerm>>((ref) {
      ref.watch(authenticatedUiScopeProvider);
      if (!canManageExamPlanning(ref.watch(authControllerProvider))) {
        return Future.value(const <ExamPlanningTerm>[]);
      }
      return ref.watch(examPlanningRepositoryProvider).terms();
    });

final examPlanningWorkspaceProvider = FutureProvider.autoDispose
    .family<ExamPlanningWorkspace, ExamPlanningScope>((ref, scope) {
      ref.watch(authenticatedUiScopeProvider);
      final auth = ref.watch(authControllerProvider);
      if (!canManageExamPlanning(auth) ||
          auth.profile!.collegeId != scope.collegeId) {
        throw StateError('Exam planning scope unavailable');
      }
      return ref.watch(examPlanningRepositoryProvider).workspace(scope);
    }, retry: (attempt, error) => null);
