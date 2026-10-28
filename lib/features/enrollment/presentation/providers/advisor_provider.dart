import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:horus/features/enrollment/data/repositories/advisor_repository.dart';

final advisorRequestsProvider =
    AsyncNotifierProvider<AdvisorRequestsNotifier, List<RegistrationRequest>>(
      AdvisorRequestsNotifier.new,
    );

class AdvisorRequestsNotifier extends AsyncNotifier<List<RegistrationRequest>> {
  @override
  Future<List<RegistrationRequest>> build() async {
    final auth = ref.watch(authControllerProvider);
    if (!auth.hasPermission(RolePermission.approveEnrollments)) return const [];
    return ref.watch(advisorRepositoryProvider).getAdvisorRequests();
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> approve(String requestId, {String? notes}) async {
    final scope = ref.read(authControllerProvider);
    await ref
        .read(advisorRepositoryProvider)
        .approveRequest(requestId, notes: notes);
    if (ref.mounted && identical(scope, ref.read(authControllerProvider))) {
      await refresh();
    }
  }

  Future<void> reject(String requestId, {String? notes}) async {
    final scope = ref.read(authControllerProvider);
    await ref
        .read(advisorRepositoryProvider)
        .rejectRequest(requestId, notes: notes);
    if (ref.mounted && identical(scope, ref.read(authControllerProvider))) {
      await refresh();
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
  if (!auth.hasPermission(RolePermission.approveEnrollments)) return 0;
  return ref.watch(advisorRepositoryProvider).getPendingRequestCount();
});

final advisorStudentsProvider = FutureProvider<List<AdvisorStudent>>((ref) {
  final auth = ref.watch(authControllerProvider);
  if (!auth.hasPermission(RolePermission.adviseStudents)) return const [];
  return ref.watch(advisorRepositoryProvider).getAdvisorStudents();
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
