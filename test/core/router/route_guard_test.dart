import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

AuthState _authenticatedState({
  List<UserRole> roles = const [UserRole.student],
  Set<String> permissions = const {},
  bool active = true,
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
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
    isActive: active,
  );
  return AuthState(user: user, profile: profile, permissionCodes: permissions);
}

void main() {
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

  test('conversation routes require the community permission', () {
    expect(canAccessRoute('/conversations', {'forums.access'}), isTrue);
    expect(
      canAccessRoute('/conversations/11111111-1111-4111-8111-111111111111', {
        'forums.access',
      }),
      isTrue,
    );
    expect(
      canAccessRoute('/conversations/11111111-1111-4111-8111-111111111111', {}),
      isFalse,
    );
    expect(
      canAccessRoute('/conversations/nested/unmapped', {'forums.access'}),
      isFalse,
    );
  });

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
    expect(redirectForAuthState('/registration', const AuthState()), '/login');
    expect(redirectForAuthState('/forgot-password', const AuthState()), isNull);
  });

  test(
    'waits during bootstrap and sends unavailable identities to pending',
    () {
      expect(
        redirectForAuthState('/registration', const AuthState(isLoading: true)),
        '/login',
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
      expect(
        redirectForAuthState(route, const AuthState()),
        isNull,
        reason: route,
      );
    }
    expect(redirectForAuthState('/splash', const AuthState()), '/welcome');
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
      expect(resolveInitialDestination(const AuthState()), '/login');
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
