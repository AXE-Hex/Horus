import 'package:flutter/foundation.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/navigation/route_domain_map.dart';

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

/// Root containers expose only the app's domain organization. Feature actions
/// and every linked destination keep their existing capability checks.
const Set<String> shellRootRoutes = {'/university', '/more'};

const Set<UserRole> _departmentProjectReaderRoles = {
  UserRole.student,
  UserRole.regularStudent,
  UserRole.freshman,
  UserRole.classRepresentative,
  UserRole.professor,
  UserRole.lecturer,
  UserRole.teachingAssistant,
};

/// Client-side navigation capabilities. Database RLS/RPC remains authoritative.
const Map<String, Set<RolePermission>> routeCapabilities = {
  '/university': {},
  '/more': {},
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
  '/digital-id': {RolePermission.viewProfile},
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
  '/schedule': {
    RolePermission.viewSchedule,
    RolePermission.manageSchedules,
    RolePermission.manageGrades,
    RolePermission.manageAttendance,
  },
  '/schedule-builder': {RolePermission.manageSchedules},
  '/exam-schedule': {
    RolePermission.viewSchedule,
    RolePermission.manageSchedules,
  },
  '/courses': {
    RolePermission.enrollCourses,
    RolePermission.manageCourses,
    RolePermission.manageGrades,
    RolePermission.manageAttendance,
  },
  '/specialization-projects': {RolePermission.viewProfile},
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
    RolePermission.viewProfile,
    RolePermission.manageGrades,
    RolePermission.manageCourses,
  },
  '/manage-tas': {RolePermission.manageTAs},
  '/manage-groups': {RolePermission.manageGroups},
  '/professor-chat': {RolePermission.accessMessaging},
  '/feed': {RolePermission.viewProfile, RolePermission.accessForums},
  '/conversations': {RolePermission.accessMessaging},
  '/conversations/:conversationId': {RolePermission.accessMessaging},
  '/create-post': {RolePermission.createPost},
  '/forums': {RolePermission.accessForums},
  '/settings': {RolePermission.editOwnProfile},
  '/my-access': {},
  '/profile': {RolePermission.editOwnProfile},
  '/change-password': {RolePermission.editOwnProfile},
  '/about': {RolePermission.viewProfile},
  '/privacy-policy': {RolePermission.viewProfile},
  '/biometrics': {RolePermission.editOwnProfile},
  '/sessions': {RolePermission.editOwnProfile},
  '/notifications': {RolePermission.viewNotifications},
  '/support': {},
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
        : RegExp(r'^/courses/[^/]+(?:/[^/]+)?$').hasMatch(path) ||
              isCourseMaterialFolderPath(path)
        ? routeCapabilities['/courses']
        : null);

bool canAccessRoute(String path, Set<String> permissionCodes) {
  // These routes need the live identity, not permission codes alone.
  if (const {
    '/my-access',
    '/digital-id',
    '/specialization-projects',
    '/support',
  }.contains(path)) {
    return false;
  }
  if (shellRootRoutes.contains(path)) return true;
  final required = requiredCapabilitiesForRoute(path);
  if (required == null || required.isEmpty) return false;
  return required.any(
    (capability) => permissionCodes.contains(capability.code),
  );
}

bool canAccessRouteForState(String path, AuthState authState) {
  if (!authState.hasRole) return false;
  if (path == '/support') return true;
  if (authState.isGuestOnly) return false;
  if (path == '/my-access') return true;
  if (path == '/digital-id') {
    final profile = authState.profile!;
    return authState.hasPermission(RolePermission.viewProfile) &&
        profile.roles.any((role) => role.isStudent) &&
        (profile.studentId?.trim().isNotEmpty ?? false);
  }
  if (path == '/specialization-projects') {
    final profile = authState.profile!;
    final manager =
        profile.roles.any(
          (role) => role == UserRole.dean || role == UserRole.departmentHead,
        ) &&
        authState.hasPermission(RolePermission.manageCourses);
    return authState.hasPermission(RolePermission.viewProfile) &&
        (manager ||
            (profile.roles.any(_departmentProjectReaderRoles.contains) &&
                (profile.departmentId?.trim().isNotEmpty ?? false)));
  }
  if (shellRootRoutes.contains(path)) return true;
  // Schedule RPCs currently authorize only an assigned professor, a dean of
  // the matching college, or a head of the matching department. Do not expose
  // a dead management screen to other roles holding schedules.manage until
  // their server-side workflows and scopes are approved.
  if (path == '/schedule-builder' &&
      !authState.profile!.roles.any(
        (role) =>
            role == UserRole.dean ||
            role == UserRole.departmentHead ||
            role == UserRole.professor,
      )) {
    return false;
  }
  final required = requiredCapabilitiesForRoute(path);
  if (required == null || required.isEmpty) return false;
  return required.any(authState.hasPermission);
}

String resolveInitialDestination(AuthState authState) {
  if (!authState.isAuthenticated) return '/login';
  if (authState.isLoading) return '/splash';
  if (!authState.hasRole || authState.isGuestOnly) return '/access-pending';

  if (canAccessRouteForState('/feed', authState)) return '/feed';
  // Teaching permissions open Course Workspace, but preserve the existing
  // University landing for staff unless they also have student/course-manager
  // entry rights. Deep links to assigned courses remain guarded separately.
  if (authState.hasPermission(RolePermission.enrollCourses) ||
      authState.hasPermission(RolePermission.manageCourses)) {
    return '/courses';
  }
  if (canAccessRouteForState('/conversations', authState)) {
    return '/conversations';
  }
  if ([
    '/profile',
    '/settings',
    '/biometrics',
    '/sessions',
    '/notifications',
  ].any((path) => canAccessRouteForState(path, authState))) {
    return '/more';
  }
  // A role without a Feed, Courses, or Messages grant still enters the same
  // university service organization; the landing surface filters its actions.
  if (authState.permissionCodes.isNotEmpty) return '/university';
  return '/access-pending';
}

/// Tracks only confirmed role changes for the same authenticated identity.
class RoleChangeRedirect {
  String? _identity;
  List<UserRole>? _lastRoles;
  bool _pending = false;

  void observe(AuthState actor) {
    final identity = actor.user?.id;
    if (identity != _identity) {
      _identity = identity;
      _lastRoles = null;
      _pending = false;
    }
    if (!actor.isReady) {
      if (!actor.isLoading) _pending = false;
      return;
    }
    final roles = actor.profile!.roles;
    if (_lastRoles != null && !listEquals(_lastRoles, roles)) {
      _pending = true;
    }
    _lastRoles = List.unmodifiable(roles);
  }

  String? takeDestination(AuthState actor) {
    if (!_pending || !actor.isReady || actor.user?.id != _identity) {
      return null;
    }
    _pending = false;
    return resolveInitialDestination(actor);
  }
}

String? _authorizedReturnLocation(String? value, AuthState authState) {
  if (value == null) return null;
  final target = Uri.tryParse(value);
  if (target == null ||
      target.hasScheme ||
      target.hasAuthority ||
      !target.path.startsWith('/') ||
      publicRoutes.contains(target.path) ||
      target.path == '/access-pending' ||
      !canAccessRouteForState(target.path, authState)) {
    return null;
  }
  return target.toString();
}

/// Defers protected deep links until identity and capabilities are loaded.
String? redirectForAuthState(String requestedLocation, AuthState authState) {
  final request = Uri.parse(requestedLocation);
  final location = request.path;
  final isPublic = publicRoutes.contains(location);

  if (location == '/splash') {
    if (authState.isLoading) return null;
    if (!authState.isAuthenticated) return '/welcome';
    return _authorizedReturnLocation(
          request.queryParameters['returnTo'],
          authState,
        ) ??
        resolveInitialDestination(authState);
  }

  if (authState.isLoading && !isPublic) {
    return Uri(
      path: '/splash',
      queryParameters: {'returnTo': request.toString()},
    ).toString();
  }

  if (!authState.isAuthenticated && !isPublic) return '/login';

  if (authState.isAuthenticated &&
      (location == '/login' || location == '/guest-registration')) {
    return resolveInitialDestination(authState);
  }

  if (location == '/access-pending') {
    if (!authState.isAuthenticated) return '/login';
    if (authState.isLoading || !authState.hasRole || authState.isGuestOnly) {
      return null;
    }
    return resolveInitialDestination(authState);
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
