import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

AuthState _authenticatedState({
  List<UserRole> roles = const [UserRole.student],
  Set<String> permissions = const {},
  bool active = true,
  bool banned = false,
  String? studentId,
  String? departmentId,
}) {
  final user = User(
    id: 'user-1',
    email: 'student@example.test',
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: DateTime.utc(2026).toIso8601String(),
  );
  final profile = ProfileModel(
    id: user.id,
    email: user.email!,
    fullName: 'Student',
    roles: roles,
    studentId: studentId,
    departmentId: departmentId,
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
    isActive: active,
    isBanned: banned,
  );
  return AuthState(user: user, profile: profile, permissionCodes: permissions);
}

void main() {
  test('confirmed role changes redirect once to the authorized home', () {
    final tracker = RoleChangeRedirect();
    final student = _authenticatedState(permissions: {'profiles.read'});
    tracker.observe(student);
    expect(tracker.takeDestination(student), isNull);

    // The security boundary can load without losing the last confirmed roles.
    tracker.observe(AuthState(user: student.user, isLoading: true));
    final dean = _authenticatedState(
      roles: const [UserRole.dean],
      permissions: {'profiles.read', 'courses.manage'},
    );
    tracker.observe(dean);
    expect(tracker.takeDestination(dean), '/feed');
    expect(tracker.takeDestination(dean), isNull);

    final added = _authenticatedState(
      roles: const [UserRole.dean, UserRole.professor],
      permissions: {'profiles.read', 'courses.manage'},
    );
    tracker.observe(added);
    expect(tracker.takeDestination(added), '/feed');

    tracker.observe(dean);
    expect(tracker.takeDestination(dean), '/feed');
    final permissionsOnly = dean.copyWith(permissionCodes: {'profiles.read'});
    tracker.observe(permissionsOnly);
    expect(tracker.takeDestination(permissionsOnly), isNull);
  });

  test(
    'role redirect never survives sign-out or bypasses a blocked account',
    () {
      final tracker = RoleChangeRedirect();
      final student = _authenticatedState(permissions: {'profiles.read'});
      final dean = _authenticatedState(
        roles: const [UserRole.dean],
        permissions: {'profiles.read'},
      );
      tracker.observe(student);
      tracker.observe(dean);
      final banned = _authenticatedState(
        roles: const [UserRole.dean],
        permissions: {'profiles.read'},
        banned: true,
      );
      tracker.observe(banned);
      expect(tracker.takeDestination(banned), isNull);
      expect(redirectForAuthState('/feed', banned), '/access-pending');
      tracker.observe(AuthState());
      tracker.observe(dean);
      expect(tracker.takeDestination(dean), isNull);
    },
  );

  test('Guest accounts stay on public routes and the access gateway', () {
    final guest = _authenticatedState(
      roles: const [UserRole.guest],
      permissions: {'profiles.read', 'courses.enroll', 'messaging.access'},
    );

    for (final path in [
      ...routeCapabilities.keys.where(
        (path) => path != '/access-pending' && path != '/support',
      ),
      '/courses/example/materials',
      '/conversations/example',
    ]) {
      expect(canAccessRouteForState(path, guest), isFalse, reason: path);
      expect(
        redirectForAuthState(path, guest),
        '/access-pending',
        reason: path,
      );
    }
    expect(guest.hasPermission(RolePermission.viewProfile), isFalse);
    expect(redirectForAuthState('/welcome', guest), isNull);
    expect(redirectForAuthState('/support', guest), isNull);
    expect(redirectForAuthState('/access-pending', guest), isNull);
    expect(
      redirectForAuthState('/splash?returnTo=%2Fcourses', guest),
      '/access-pending',
    );
    expect(redirectForAuthState('/welcome', AuthState()), isNull);
    expect(redirectForAuthState('/courses', AuthState()), '/login');
  });

  test('a verified academic role can coexist with the Guest label', () {
    final student = _authenticatedState(
      roles: const [UserRole.guest, UserRole.regularStudent],
      permissions: {'profiles.read'},
    );
    expect(student.isGuestOnly, isFalse);
    expect(canAccessRouteForState('/home', student), isTrue);
    expect(canAccessRouteForState('/manage-tas', student), isFalse);
  });

  test(
    'student public-profile access never grants staff management routes',
    () {
      final reader = _authenticatedState(
        roles: const [UserRole.regularStudent],
        permissions: {'profiles.read'},
      );
      expect(canAccessRouteForState('/professor-profile', reader), isTrue);
      expect(
        redirectForAuthState('/professor-profile?professorId=peer', reader),
        isNull,
      );
      for (final path in [
        '/manage-tas',
        '/manage-groups',
        '/schedule-builder',
      ]) {
        expect(canAccessRouteForState(path, reader), isFalse);
      }
      expect(
        canAccessRouteForState('/professor-profile', _authenticatedState()),
        isFalse,
      );
    },
  );

  test('protected deep link survives identity restoration with its query', () {
    final identity = _authenticatedState(permissions: {'messaging.access'});
    const requested = '/conversations/thread-id?focus=latest';
    final waiting = redirectForAuthState(
      requested,
      identity.copyWith(isLoading: true),
    );
    expect(Uri.parse(waiting!).path, '/splash');
    expect(Uri.parse(waiting).queryParameters['returnTo'], requested);
    expect(redirectForAuthState(waiting, identity), requested);
    expect(
      redirectForAuthState(waiting, AuthState()),
      '/welcome',
      reason:
          'An ended session must not retain another account navigation intent.',
    );
  });

  test(
    'restoration rejects external, public and unauthorized return destinations',
    () {
      final identity = _authenticatedState(permissions: {'profiles.read'});
      for (final destination in [
        'https://example.invalid/private',
        '//example.invalid/private',
        '/login',
        '/splash',
        '/manage-tas',
        '/missing-route',
      ]) {
        final splash = Uri(
          path: '/splash',
          queryParameters: {'returnTo': destination},
        ).toString();
        expect(
          redirectForAuthState(splash, identity),
          '/feed',
          reason: destination,
        );
      }
    },
  );

  test('Digital ID requires an active student identity and profile grant', () {
    final student = _authenticatedState(
      permissions: {'profiles.read'},
      studentId: 'ST-1',
    );
    expect(canAccessRouteForState('/digital-id', student), isTrue);
    expect(redirectForAuthState('/digital-id', student), isNull);
    expect(canAccessRoute('/digital-id', {'profiles.read'}), isFalse);
    expect(
      canAccessRouteForState(
        '/digital-id',
        student.copyWith(permissionCodes: {}),
      ),
      isFalse,
    );
    expect(
      canAccessRouteForState(
        '/digital-id',
        _authenticatedState(permissions: {'courses.enroll'}, studentId: 'ST-1'),
      ),
      isFalse,
    );
    for (final role in [
      UserRole.professor,
      UserRole.teachingAssistant,
      UserRole.guest,
      UserRole.parent,
      UserRole.recruiter,
    ]) {
      expect(
        canAccessRouteForState(
          '/digital-id',
          _authenticatedState(
            roles: [role],
            permissions: {'profiles.read'},
            studentId: 'ST-1',
          ),
        ),
        isFalse,
        reason: role.name,
      );
    }
    for (final studentRole in [
      UserRole.freshman,
      UserRole.regularStudent,
      UserRole.student,
      UserRole.classRepresentative,
      UserRole.alumni,
    ]) {
      expect(
        canAccessRouteForState(
          '/digital-id',
          _authenticatedState(
            roles: [studentRole],
            permissions: {'profiles.read'},
            studentId: 'ST-1',
          ),
        ),
        isTrue,
        reason: studentRole.name,
      );
    }
    expect(
      canAccessRouteForState(
        '/digital-id',
        _authenticatedState(permissions: {'profiles.read'}, studentId: '  '),
      ),
      isFalse,
    );
    expect(
      canAccessRouteForState(
        '/digital-id',
        _authenticatedState(
          permissions: {'profiles.read'},
          studentId: 'ST-1',
          active: false,
        ),
      ),
      isFalse,
    );
    expect(
      canAccessRouteForState(
        '/digital-id',
        _authenticatedState(
          permissions: {'profiles.read'},
          studentId: 'ST-1',
          banned: true,
        ),
      ),
      isFalse,
    );
    expect(redirectForAuthState('/digital-id', AuthState()), '/login');
    final switchedUser = User(
      id: 'user-2',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: DateTime.utc(2026).toIso8601String(),
    );
    final switching = AuthState(
      user: switchedUser,
      profile: student.profile,
      permissionCodes: student.permissionCodes,
    );
    expect(canAccessRouteForState('/digital-id', switching), isFalse);
    expect(redirectForAuthState('/digital-id', switching), '/access-pending');
    expect(
      canAccessRouteForState(
        '/digital-id',
        AuthState(user: student.user, permissionCodes: student.permissionCodes),
      ),
      isFalse,
    );
    expect(
      redirectForAuthState(
        '/digital-id',
        student.copyWith(permissionCodes: {}),
      ),
      '/access-pending',
    );
  });

  test('informational Support requires ready identity, not ticket grant', () {
    for (final role in [
      UserRole.guest,
      UserRole.parent,
      UserRole.recruiter,
      UserRole.student,
      UserRole.professor,
      UserRole.teachingAssistant,
      UserRole.dean,
    ]) {
      final user = _authenticatedState(roles: [role]);
      expect(
        canAccessRouteForState('/support', user),
        isTrue,
        reason: role.name,
      );
      expect(redirectForAuthState('/support', user), isNull);
    }
    expect(canAccessRoute('/support', {'support.submit'}), isFalse);
    expect(redirectForAuthState('/support', AuthState()), '/login');
    expect(
      canAccessRouteForState('/support', _authenticatedState(active: false)),
      isFalse,
    );
    expect(
      canAccessRouteForState('/support', _authenticatedState(banned: true)),
      isFalse,
    );
  });

  test('project route requires a profile grant and department context', () {
    for (final role in [
      UserRole.student,
      UserRole.regularStudent,
      UserRole.freshman,
      UserRole.classRepresentative,
      UserRole.professor,
      UserRole.lecturer,
      UserRole.teachingAssistant,
    ]) {
      final user = _authenticatedState(
        roles: [role],
        permissions: {'profiles.read'},
        departmentId: 'department-1',
      );
      expect(
        canAccessRouteForState('/specialization-projects', user),
        isTrue,
        reason: role.name,
      );
      expect(redirectForAuthState('/specialization-projects', user), isNull);
      expect(
        canAccessRouteForState(
          '/specialization-projects',
          user.copyWith(permissionCodes: {}),
        ),
        isFalse,
      );
    }
    expect(
      canAccessRoute('/specialization-projects', {'courses.enroll'}),
      isFalse,
    );
    expect(
      canAccessRouteForState(
        '/specialization-projects',
        _authenticatedState(
          permissions: {'courses.enroll'},
          departmentId: 'department-1',
        ),
      ),
      isFalse,
    );
    expect(
      canAccessRouteForState(
        '/specialization-projects',
        _authenticatedState(permissions: {'profiles.read'}),
      ),
      isFalse,
    );
    for (final role in [
      UserRole.guest,
      UserRole.parent,
      UserRole.recruiter,
      UserRole.alumni,
      UserRole.departmentHead,
      UserRole.dean,
      UserRole.academicAdvisor,
    ]) {
      expect(
        canAccessRouteForState(
          '/specialization-projects',
          _authenticatedState(roles: [role], departmentId: 'department-1'),
        ),
        isFalse,
      );
      expect(
        canAccessRouteForState(
          '/specialization-projects',
          _authenticatedState(
            roles: [role],
            permissions: {'profiles.read'},
            departmentId: 'department-1',
          ),
        ),
        isFalse,
        reason: role.name,
      );
    }
    expect(
      canAccessRouteForState(
        '/specialization-projects',
        _authenticatedState(
          roles: [UserRole.parent, UserRole.lecturer],
          permissions: {'profiles.read'},
          departmentId: 'department-1',
        ),
      ),
      isTrue,
    );
    expect(
      canAccessRouteForState(
        '/specialization-projects',
        _authenticatedState(
          roles: [UserRole.parent, UserRole.guest],
          permissions: {'profiles.read'},
          departmentId: 'department-1',
        ),
      ),
      isFalse,
    );
    final allowed = _authenticatedState(
      permissions: {'profiles.read'},
      departmentId: 'department-1',
    );
    final roleRevoked = _authenticatedState(
      roles: [UserRole.alumni],
      permissions: {'profiles.read'},
      departmentId: 'department-1',
    );
    expect(canAccessRouteForState('/specialization-projects', allowed), isTrue);
    expect(
      canAccessRouteForState('/specialization-projects', roleRevoked),
      isFalse,
    );
    expect(
      redirectForAuthState('/specialization-projects', roleRevoked),
      isNotNull,
    );
    expect(
      canAccessRouteForState(
        '/specialization-projects',
        _authenticatedState(
          permissions: {'profiles.read'},
          departmentId: 'department-1',
          active: false,
        ),
      ),
      isFalse,
    );
    expect(
      canAccessRouteForState(
        '/specialization-projects',
        _authenticatedState(
          permissions: {'profiles.read'},
          departmentId: 'department-1',
          banned: true,
        ),
      ),
      isFalse,
    );
    expect(
      redirectForAuthState('/specialization-projects', AuthState()),
      '/login',
    );
  });

  test('allows a protected route only with its mapped permission', () {
    expect(
      canAccessRoute('/manage-tas', {'teaching_assistants.manage'}),
      isTrue,
    );
    expect(canAccessRoute('/manage-tas', {'profiles.read'}), isFalse);
    expect(canAccessRoute('/invoices', {'finance.read'}), isTrue);
    expect(
      canAccessRoute('/courses/course-1/grades', {'grades.manage'}),
      isTrue,
    );
    expect(
      canAccessRoute('/courses/course-1/grades', {'attendance.manage'}),
      isTrue,
    );
    expect(
      canAccessRoute('/courses/course-1/grades', {'profiles.read'}),
      isFalse,
    );
  });

  test('schedule builder is limited to the shared schedule capability', () {
    for (final role in [
      UserRole.dean,
      UserRole.departmentHead,
      UserRole.professor,
    ]) {
      final manager = _authenticatedState(
        roles: [role],
        permissions: {'schedules.manage'},
      );
      expect(canAccessRouteForState('/schedule-builder', manager), isTrue);
    }
    for (final role in [
      UserRole.rector,
      UserRole.assistantHod,
      UserRole.academicCoordinator,
      UserRole.teachingAssistant,
      UserRole.lecturer,
    ]) {
      final unavailable = _authenticatedState(
        roles: [role],
        permissions: {'schedules.manage'},
      );
      expect(
        canAccessRouteForState('/schedule-builder', unavailable),
        isFalse,
        reason: '${role.name} is not authorized by the scheduling RPC',
      );
    }
    final dualRole = _authenticatedState(
      roles: const [UserRole.dean, UserRole.professor],
      permissions: {'schedules.manage'},
    );
    expect(canAccessRouteForState('/schedule-builder', dualRole), isTrue);
    final student = _authenticatedState(
      roles: const [UserRole.regularStudent],
      permissions: {'courses.enroll'},
    );
    expect(canAccessRouteForState('/schedule-builder', student), isFalse);
    expect(canAccessRoute('/schedule-builder', const {}), isFalse);
  });

  test('denies routes with no explicit mapping', () {
    expect(canAccessRoute('/unknown-admin-panel', {'profiles.read'}), isFalse);
    expect(canAccessRoute('/professor-dashboard', const {}), isFalse);
  });

  test(
    'conversation routes require the server-resolved messaging capability',
    () {
      expect(canAccessRoute('/conversations', {'messaging.access'}), isTrue);
      expect(canAccessRoute('/conversations', {'forums.access'}), isFalse);
      expect(
        canAccessRoute('/conversations/11111111-1111-4111-8111-111111111111', {
          'messaging.access',
        }),
        isTrue,
      );
      expect(
        canAccessRoute(
          '/conversations/11111111-1111-4111-8111-111111111111',
          {},
        ),
        isFalse,
      );
      expect(
        canAccessRoute('/conversations/nested/unmapped', {'messaging.access'}),
        isFalse,
      );
    },
  );

  test('keeps public route declarations explicit', () {
    expect(publicRoutes.contains('/forgot-password'), isTrue);
    expect(publicRoutes.contains('/welcome'), isTrue);
    expect(publicRoutes.contains('/guest-registration'), isTrue);
    expect(publicRoutes.contains('/manage-tas'), isFalse);
    expect(publicRoutes.contains('/ui-style-selection'), isTrue);
    expect(publicRoutes.contains('/language-selection'), isTrue);
    expect(publicRoutes.contains('/theme-selection'), isTrue);
  });

  test('redirects unauthenticated protected navigation to sign-in', () {
    expect(redirectForAuthState('/registration', AuthState()), '/login');
    expect(redirectForAuthState('/forgot-password', AuthState()), isNull);
  });

  test(
    'waits during bootstrap and sends unavailable identities to pending',
    () {
      expect(
        redirectForAuthState('/registration', AuthState(isLoading: true)),
        '/splash?returnTo=%2Fregistration',
      );
      expect(
        redirectForAuthState(
          '/registration',
          _authenticatedState(permissions: const {}, active: true),
        ),
        '/access-pending',
      );
      expect(
        redirectForAuthState(
          '/registration',
          _authenticatedState(
            roles: const [UserRole.professor],
            permissions: {'grades.manage'},
            active: false,
          ),
        ),
        '/access-pending',
      );
    },
  );

  test('public routes do not form redirects for signed-out users', () {
    for (final route in publicRoutes) {
      if (route == '/splash') continue;
      expect(redirectForAuthState(route, AuthState()), isNull, reason: route);
    }
    expect(redirectForAuthState('/splash', AuthState()), '/welcome');
  });

  test(
    'student permissions allow course registration and deny admin routes',
    () {
      final student = _authenticatedState(permissions: {'courses.enroll'});

      expect(redirectForAuthState('/registration', student), isNull);
      expect(redirectForAuthState('/manage-tas', student), '/courses');
    },
  );

  test('role and permission refresh protects subsequent transitions', () {
    final withPermission = _authenticatedState(
      roles: const [UserRole.professor],
      permissions: {'grades.manage'},
    );
    final revoked = withPermission.copyWith(permissionCodes: const {});
    final inactive = _authenticatedState(
      roles: const [UserRole.professor],
      permissions: {'grades.manage'},
      active: false,
    );

    expect(
      redirectForAuthState('/professor-dashboard', withPermission),
      isNull,
    );
    expect(
      redirectForAuthState('/professor-dashboard', revoked),
      '/access-pending',
    );
    expect(
      redirectForAuthState('/professor-dashboard', inactive),
      '/access-pending',
    );
  });

  test(
    'initial destination resolves from canonical permissions and fails closed',
    () {
      expect(resolveInitialDestination(AuthState()), '/login');
      expect(
        resolveInitialDestination(
          _authenticatedState(
            roles: const [UserRole.professor],
            permissions: {'grades.manage', 'profiles.read'},
          ),
        ),
        '/feed',
      );
      expect(
        resolveInitialDestination(
          _authenticatedState(
            roles: const [UserRole.dean],
            permissions: {'profiles.read', 'colleges.manage'},
          ),
        ),
        '/feed',
      );
      expect(
        resolveInitialDestination(
          _authenticatedState(
            roles: const [UserRole.registrarOfficer],
            permissions: {'registration.manage', 'profiles.read'},
          ),
        ),
        '/feed',
      );
      expect(
        resolveInitialDestination(
          _authenticatedState(roles: const [UserRole.guest]),
        ),
        '/access-pending',
      );
      expect(
        resolveInitialDestination(
          _authenticatedState(
            roles: const [UserRole.professor],
            permissions: {'grades.manage'},
            active: false,
          ),
        ),
        '/access-pending',
      );
    },
  );
}
