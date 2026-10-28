import 'package:flutter_riverpod/flutter_riverpod.dart';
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

class ProfileDirectoryFilter {
  final RoleCategory? category;
  final UserRole? role;
  final String? profileId;
  final String? collegeId;
  final Set<UserRole>? roles;

  const ProfileDirectoryFilter({
    this.category,
    this.role,
    this.profileId,
    this.collegeId,
    this.roles,
  });

  @override
  bool operator ==(Object other) {
    return other is ProfileDirectoryFilter &&
        other.category == category &&
        other.role == role &&
        other.profileId == profileId &&
        other.collegeId == collegeId &&
        (roles == null
            ? other.roles == null
            : other.roles != null &&
                  roles!.length == other.roles!.length &&
                  roles!.containsAll(other.roles!));
  }

  @override
  int get hashCode => Object.hash(
    category,
    role,
    profileId,
    collegeId,
    roles == null ? null : Object.hashAllUnordered(roles!),
  );
}
