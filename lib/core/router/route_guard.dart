import 'package:horus/core/auth/auth_provider.dart';

const Set<String> publicRoutes = {
  '/splash',
  '/login',
  '/forgot-password',
  '/',
  '/welcome',
  '/language-selection',
  '/ui-style-selection',
  '/theme-selection',
  '/transition',
  '/guest-registration',
};

/// Client-side navigation capabilities. Database RLS/RPC remains authoritative.
const Map<String, Set<RolePermission>> routeCapabilities = {
  '/home': {RolePermission.viewProfile},
  '/colleges-selection': {RolePermission.viewProfile},
  '/control': {
    RolePermission.manageSchedules,
    RolePermission.manageCourses,
    RolePermission.manageEnrollments,
    RolePermission.approveEnrollments,
    RolePermission.adviseStudents,
    RolePermission.assignAdvisors,
  },
  '/access-pending': {},
  '/dashboard': {
    RolePermission.viewGrades,
    RolePermission.manageGrades,
    RolePermission.viewStudentProgress,
  },
  '/digital-id': {RolePermission.enrollCourses},
  '/college-portal': {RolePermission.viewProfile},
  '/college-details': {RolePermission.viewProfile},
  '/academic-staff': {RolePermission.viewProfile},
  '/college-departments': {RolePermission.viewProfile},
  '/department-detail': {RolePermission.viewProfile},
  '/staff-rating-detail': {
    RolePermission.submitRatings,
    RolePermission.viewGrades,
  },
  '/submit-rating': {RolePermission.submitRatings, RolePermission.viewGrades},
  '/grades': {RolePermission.viewGrades},
  '/transcript': {RolePermission.viewGrades},
  '/progress': {RolePermission.viewGrades, RolePermission.viewStudentProgress},
  '/subject-result': {RolePermission.viewGrades},
  '/action-plan': {RolePermission.viewGrades},
  '/attendance': {
    RolePermission.viewAttendance,
    RolePermission.manageAttendance,
  },
  '/schedule': {RolePermission.viewSchedule, RolePermission.manageSchedules},
  '/schedule-builder': {RolePermission.manageSchedules},
  '/exam-schedule': {
    RolePermission.viewSchedule,
    RolePermission.manageSchedules,
  },
  '/courses': {RolePermission.enrollCourses, RolePermission.manageCourses},
  '/specialization-projects': {
    RolePermission.enrollCourses,
    RolePermission.manageCourses,
  },
  '/registration': {
    RolePermission.enrollCourses,
    RolePermission.manageEnrollments,
  },
  '/advisor-approval': {
    RolePermission.approveEnrollments,
    RolePermission.adviseStudents,
  },
  '/dean-assignment': {RolePermission.assignAdvisors},
  '/payment': {RolePermission.viewFinance},
  '/invoices': {RolePermission.viewFinance},
  '/professor-dashboard': {
    RolePermission.manageGrades,
    RolePermission.manageCourses,
  },
  '/professor-profile': {
    RolePermission.manageGrades,
    RolePermission.manageCourses,
  },
  '/manage-tas': {RolePermission.manageTAs},
  '/manage-groups': {RolePermission.manageGroups},
  '/professor-chat': {RolePermission.accessForums},
  '/feed': {RolePermission.viewProfile, RolePermission.accessForums},
  '/conversations': {RolePermission.accessForums},
  '/conversations/:conversationId': {RolePermission.accessForums},
  '/create-post': {RolePermission.createPost},
  '/forums': {RolePermission.accessForums},
  '/settings': {RolePermission.editOwnProfile},
  '/profile': {RolePermission.editOwnProfile},
  '/change-password': {RolePermission.editOwnProfile},
  '/about': {RolePermission.viewProfile},
  '/privacy-policy': {RolePermission.viewProfile},
  '/biometrics': {RolePermission.editOwnProfile},
  '/sessions': {RolePermission.editOwnProfile},
  '/notifications': {RolePermission.viewNotifications},
  '/support': {RolePermission.submitSupportTicket},
  '/tutorials': {RolePermission.viewProfile},
};

/// String projection retained for existing navigation-card callers/tests.
final Map<String, Set<String>> routePermissions = {
  for (final entry in routeCapabilities.entries)
    entry.key: entry.value.map((permission) => permission.code).toSet(),
};

Set<RolePermission>? requiredCapabilitiesForRoute(String path) =>
    routeCapabilities[path] ??
    (RegExp(r'^/conversations/[^/]+$').hasMatch(path)
        ? routeCapabilities['/conversations/:conversationId']
        : null);

bool canAccessRoute(String path, Set<String> permissionCodes) {
  final required = requiredCapabilitiesForRoute(path);
  if (required == null || required.isEmpty) return false;
  return required.any(
    (capability) => permissionCodes.contains(capability.code),
  );
}

bool canAccessRouteForState(String path, AuthState authState) {
  if (!authState.hasRole) return false;
  final required = requiredCapabilitiesForRoute(path);
  if (required == null || required.isEmpty) return false;
  return required.any(authState.hasPermission);
}

String resolveInitialDestination(AuthState authState) {
  if (!authState.isAuthenticated) return '/login';
  if (authState.isLoading) return '/splash';
  if (!authState.hasRole) return '/access-pending';

  final permissions = authState.permissionCodes;
  if (permissions.contains(RolePermission.viewProfile.code)) return '/home';
  if (authState.profile!.roles.any(
        (role) => role.category == RoleCategory.academicLeadership,
      ) &&
      canAccessRoute('/control', permissions)) {
    return '/control';
  }
  if (permissions.contains(RolePermission.adviseStudents.code)) {
    return '/advisor-approval';
  }
  if (permissions.contains(RolePermission.manageEnrollments.code)) {
    return '/registration';
  }
  if (permissions.contains(RolePermission.manageGrades.code)) {
    return '/professor-dashboard';
  }
  if (permissions.contains(RolePermission.viewGrades.code)) return '/dashboard';
  if (permissions.contains(RolePermission.accessForums.code)) return '/forums';
  if (permissions.contains(RolePermission.manageCourses.code) ||
      permissions.contains(RolePermission.enrollCourses.code)) {
    return '/courses';
  }
  if (permissions.contains(RolePermission.editOwnProfile.code)) {
    return '/settings';
  }
  if (permissions.contains(RolePermission.viewNotifications.code)) {
    return '/notifications';
  }
  return '/access-pending';
}

/// Resolves auth transitions without permitting stale/loading identity access.
/// All data authorization continues to be enforced by Supabase RLS/RPC.
String? redirectForAuthState(String location, AuthState authState) {
  final isPublic = publicRoutes.contains(location);

  if (location == '/splash') {
    if (authState.isLoading) return null;
    if (!authState.isAuthenticated) return '/welcome';
    return resolveInitialDestination(authState);
  }

  if (!authState.isAuthenticated && !isPublic) return '/login';

  if (authState.isAuthenticated &&
      (location == '/login' || location == '/guest-registration')) {
    return resolveInitialDestination(authState);
  }

  if (location == '/access-pending') {
    if (!authState.isAuthenticated) return '/login';
    if (authState.isLoading || !authState.hasRole) return null;
    return resolveInitialDestination(authState);
  }

  if (authState.isAuthenticated && authState.isLoading && !isPublic) {
    return '/splash';
  }

  if (authState.isAuthenticated && !isPublic && !authState.hasRole) {
    return '/access-pending';
  }

  if (authState.isAuthenticated &&
      !isPublic &&
      !canAccessRouteForState(location, authState)) {
    final destination = resolveInitialDestination(authState);
    return destination == location ? '/access-pending' : destination;
  }

  return null;
}
