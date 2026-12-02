import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:horus/features/enrollment/data/repositories/advisor_repository.dart';

bool _canReviewAssignedRequests(AuthState auth) =>
    auth.hasPermission(RolePermission.adviseStudents) ||
    auth.hasPermission(RolePermission.approveEnrollments);

final advisorRequestsProvider =
    AsyncNotifierProvider<AdvisorRequestsNotifier, List<RegistrationRequest>>(
      AdvisorRequestsNotifier.new,
    );

class AdvisorRequestsNotifier extends AsyncNotifier<List<RegistrationRequest>> {
  @override
  Future<List<RegistrationRequest>> build() async {
    final auth = ref.watch(authControllerProvider);
    if (!_canReviewAssignedRequests(auth)) return const [];
    return ref.watch(advisorRepositoryProvider).getAdvisorRequests();
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> approve(String requestId, {String? notes}) => _review(
    (repository) => repository.approveRequest(requestId, notes: notes),
  );

  Future<void> reject(String requestId, {String? notes}) => _review(
    (repository) => repository.rejectRequest(requestId, notes: notes),
  );

  Future<void> _review(Future<void> Function(AdvisorRepository) apply) async {
    final actor = ref.read(authControllerProvider);
    if (!_canReviewAssignedRequests(actor)) {
      throw const RegistrationAppException(
        failure: RegistrationFailure.forbidden,
        kind: AppErrorKind.forbidden,
        message: null,
        code: 'REGISTRATION_REVIEW_DENIED',
      );
    }
    try {
      await apply(ref.read(advisorRepositoryProvider));
    } on AppException catch (error) {
      if (error.kind == AppErrorKind.conflict) _refreshReviewQueue(actor);
      rethrow;
    }
    _refreshReviewQueue(actor);
  }

  void _refreshReviewQueue(AuthState actor) {
    if (ref.mounted && identical(actor, ref.read(authControllerProvider))) {
      ref.invalidate(pendingRequestCountProvider);
      ref.invalidateSelf();
    }
  }
}

final myRegistrationRequestProvider =
    FutureProvider.family<RegistrationRequest?, String>((ref, semester) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady) return null;
      return ref
          .watch(advisorRepositoryProvider)
          .getMyRegistrationRequest(semester);
    });

final myAdvisorProvider = FutureProvider<AdvisorInfo?>((ref) {
  final auth = ref.watch(authControllerProvider);
  if (!auth.isReady) return null;
  return ref.watch(advisorRepositoryProvider).getMyAdvisor();
});

final pendingRequestCountProvider = FutureProvider<int>((ref) {
  final auth = ref.watch(authControllerProvider);
  if (!_canReviewAssignedRequests(auth)) return 0;
  return ref.watch(advisorRepositoryProvider).getPendingRequestCount();
});

final advisorStudentsProvider =
    FutureProvider.autoDispose<List<AdvisorStudent>>((ref) {
      final auth = ref.watch(authControllerProvider);
      final collegeId = auth.profile?.collegeId;
      if (collegeId == null ||
          !auth.hasPermission(RolePermission.adviseStudents)) {
        return const [];
      }
      return ref.watch(advisorRepositoryProvider).getAdvisorStudents(collegeId);
    });

final assignedAdvisorActionPlanProvider = FutureProvider.autoDispose
    .family<List<ActionPlanItemRecord>, String>((ref, studentId) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.hasPermission(RolePermission.adviseStudents)) return const [];
      return ref
          .watch(advisorRepositoryProvider)
          .getAssignedActionPlan(studentId);
    });

final collegeAdvisorsProvider =
    FutureProvider.family<List<AdvisorInfo>, String>((ref, collegeId) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.hasPermission(RolePermission.assignAdvisors)) return const [];
      return ref.watch(advisorRepositoryProvider).getCollegeAdvisors(collegeId);
    });

final collegeStudentsProvider =
    FutureProvider.family<List<AdvisorStudent>, String>((ref, collegeId) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.hasPermission(RolePermission.assignAdvisors)) return const [];
      return ref.watch(advisorRepositoryProvider).getCollegeStudents(collegeId);
    });

final unassignedStudentsCountProvider = FutureProvider.family<int, String>((
  ref,
  collegeId,
) async {
  final auth = ref.watch(authControllerProvider);
  if (!auth.hasPermission(RolePermission.assignAdvisors)) return 0;
  final students = await ref
      .watch(advisorRepositoryProvider)
      .getCollegeStudents(collegeId, unassignedOnly: true);
  return students.length;
});
