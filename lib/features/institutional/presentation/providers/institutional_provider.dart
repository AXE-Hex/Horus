import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/features/institutional/data/models/institutional_models.dart';
import 'package:horus/features/institutional/data/repositories/institutional_repository.dart';
import 'package:horus/features/profiles/profiles.dart';

final collegeDepartmentsProvider = FutureProvider.autoDispose
    .family<List<DepartmentModel>, String>((ref, collegeId) async {
      final actor = ref.watch(authControllerProvider);
      if (!actor.isReady) return const [];
      final departments = await ref
          .watch(institutionalRepositoryProvider)
          .getDepartments(collegeId: collegeId);
      return List.unmodifiable(departments);
    });

final departmentByIdProvider = FutureProvider.autoDispose
    .family<DepartmentModel?, String>((ref, departmentId) async {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady) return null;
      return ref
          .watch(institutionalRepositoryProvider)
          .getDepartmentById(departmentId);
    });

final collegeRealTimeStatsProvider =
    FutureProvider.family<Map<String, int>, String>((ref, collegeId) async {
      final auth = ref.watch(authControllerProvider);
      if (!auth.hasPermission(RolePermission.viewProfile)) return const {};
      return ref
          .watch(institutionalRepositoryProvider)
          .getCollegeRealTimeStats(collegeId);
    });

final collegeStaffListProvider =
    FutureProvider.family<List<DirectoryProfileModel>, String>((
      ref,
      collegeId,
    ) async {
      final auth = ref.watch(authControllerProvider);
      if (!auth.hasPermission(RolePermission.viewProfile)) return const [];
      return ref
          .watch(institutionalRepositoryProvider)
          .getCollegeStaffList(collegeId);
    });
