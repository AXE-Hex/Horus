import 'package:flutter/foundation.dart';
import 'package:horus/core/models/profile_model.dart';

/// A short, bounded reuse of verified same-account identity during routine
/// resume/token/reconnect checks. Explicit security events remain fail closed.
const authorizationFreshness = Duration(minutes: 5);

bool canRefreshAuthorizationSilently({
  required DateTime now,
  required DateTime? verifiedAt,
  required DateTime? roleExpiresAt,
  required bool sameReadyIdentity,
  required bool sessionValid,
}) {
  if (!sameReadyIdentity || !sessionValid || verifiedAt == null) return false;
  final age = now.difference(verifiedAt);
  return !age.isNegative &&
      age < authorizationFreshness &&
      (roleExpiresAt == null || now.isBefore(roleExpiresAt));
}

/// Timestamps alone do not invalidate identity-dependent providers.
bool sameProfileContent(ProfileModel a, ProfileModel b) =>
    a.id == b.id &&
    a.email == b.email &&
    a.fullName == b.fullName &&
    a.fullNameAr == b.fullNameAr &&
    a.avatarUrl == b.avatarUrl &&
    a.studentId == b.studentId &&
    a.nationalId == b.nationalId &&
    a.nationality == b.nationality &&
    a.phone == b.phone &&
    a.bio == b.bio &&
    a.bioAr == b.bioAr &&
    a.collegeId == b.collegeId &&
    a.departmentId == b.departmentId &&
    a.advisorId == b.advisorId &&
    a.warningLevel == b.warningLevel &&
    a.isVerified == b.isVerified &&
    a.isBanned == b.isBanned &&
    a.isActive == b.isActive &&
    a.createdAt == b.createdAt &&
    listEquals(a.roles, b.roles) &&
    listEquals(a.tags, b.tags);
