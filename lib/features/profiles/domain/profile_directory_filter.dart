import 'package:horus/core/auth/role_types.dart';

class ProfileDirectoryFilter {
  final RoleCategory? category;
  final UserRole? role;
  final String? profileId;
  final String? collegeId;
  final Set<UserRole>? roles;

  ProfileDirectoryFilter({
    this.category,
    this.role,
    this.profileId,
    this.collegeId,
    Set<UserRole>? roles,
  }) : roles = roles == null ? null : Set.unmodifiable(roles);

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
