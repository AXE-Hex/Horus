import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';
import 'package:horus/features/institutional/institutional.dart';

final departmentProjectsProvider = FutureProvider.autoDispose
    .family<
      List<DepartmentProjectModel>,
      ({String userId, String departmentId})
    >((ref, identity) async {
      final auth = ref.watch(authControllerProvider);
      if (!canAccessRouteForState('/specialization-projects', auth) ||
          auth.user?.id != identity.userId ||
          auth.profile?.departmentId != identity.departmentId) {
        return [];
      }
      return await ref
          .read(academicRepositoryProvider)
          .getDepartmentProjects(identity.departmentId);
    });
