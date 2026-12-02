import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/profile_directory_filter.dart';

export '../../domain/profile_directory_filter.dart' show ProfileDirectoryFilter;
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/features/profiles/data/models/directory_profile_model.dart';
import 'package:horus/features/profiles/data/repositories/profile_directory_repository.dart';

final profileDirectoryProvider =
    FutureProvider.family<List<DirectoryProfileModel>, ProfileDirectoryFilter>((
      ref,
      filter,
    ) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.hasPermission(RolePermission.viewProfile)) return const [];
      return ref
          .watch(profileDirectoryRepositoryProvider)
          .watchProfiles(
            category: filter.category,
            role: filter.role,
            profileId: filter.profileId,
            collegeId: filter.collegeId,
            roles: filter.roles,
          );
    });
