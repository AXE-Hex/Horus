import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/models/profile_model.dart';

User testUser() => User(
  id: 'user-1',
  appMetadata: const {},
  userMetadata: const {},
  aud: 'authenticated',
  createdAt: '2026-01-01T00:00:00Z',
);

ProfileModel testProfile({
  String id = 'user-1',
  bool active = true,
  bool banned = false,
  List<UserRole> roles = const [UserRole.student],
}) => ProfileModel(
  id: id,
  email: 'fixture@example.invalid',
  fullName: 'Test Fixture',
  roles: roles,
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
  isActive: active,
  isBanned: banned,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('canonical role parsing', () {
    test('maps all database roles, including assistant_hod', () {
      expect(UserRoleX.fromDbString('assistant_hod'), UserRole.assistantHod);
      expect(
        UserRoleX.fromDbString('academic_advisor'),
        UserRole.academicAdvisor,
      );
    });

    test('unknown roles do not silently become guest', () {
      expect(UserRoleX.tryFromDbString('root_admin'), isNull);
      expect(() => UserRoleX.fromDbString('root_admin'), throwsFormatException);
    });

    test('profile roles come from canonical role assignments', () {
      final profile = ProfileModel.fromJson(
        {
          'id': 'user-id',
          'email': 'user@example.test',
          'full_name': 'User',
          'roles': ['rector'],
          'created_at': '2026-01-01T00:00:00Z',
          'updated_at': '2026-01-01T00:00:00Z',
        },
        roleCodes: ['student', 'academic_advisor'],
      );

      expect(profile.roles, [UserRole.student, UserRole.academicAdvisor]);
    });
  });

  test(
    'published identity roles cannot change through a caller-owned list',
    () {
      final assignedRoles = [UserRole.student];
      final profile = testProfile(roles: assignedRoles);
      final auth = AuthState(user: testUser(), profile: profile);

      assignedRoles
        ..clear()
        ..add(UserRole.rector);

      expect(auth.role, UserRole.student);
      expect(auth.phase, AuthPhase.ready);
      expect(() => profile.roles.add(UserRole.rector), throwsUnsupportedError);
    },
  );

  test('published permission decisions retain their grant snapshot', () {
    final grants = {RolePermission.viewGrades.code};
    final auth = AuthState(
      user: testUser(),
      profile: testProfile(),
      permissionCodes: grants,
    );

    grants
      ..clear()
      ..add(RolePermission.manageGrades.code);

    expect(auth.hasPermission(RolePermission.viewGrades), isTrue);
    expect(auth.hasPermission(RolePermission.manageGrades), isFalse);
    expect(
      () => auth.permissionCodes.add(RolePermission.manageGrades.code),
      throwsUnsupportedError,
    );
    final next = auth.copyWith(permissionCodes: grants);
    grants.clear();
    expect(next.hasPermission(RolePermission.manageGrades), isTrue);
    expect(auth.hasPermission(RolePermission.viewGrades), isTrue);
  });

  test('permission checks use canonical permission codes', () {
    final auth = AuthState(
      user: testUser(),
      profile: testProfile(),
      permissionCodes: {'grades.read'},
    );

    expect(auth.hasPermission(RolePermission.viewGrades), isTrue);
    expect(auth.hasPermission(RolePermission.manageGrades), isFalse);
    expect(RolePermission.adviseStudents.code, 'students.advise');
  });

  test('AuthState has one derived lifecycle phase', () {
    expect(AuthState().phase, AuthPhase.signedOut);
    expect(AuthState(isLoading: true).phase, AuthPhase.initializing);
    expect(
      AuthState(user: testUser(), isLoading: true).phase,
      AuthPhase.loadingIdentity,
    );

    final activeNoRole = ProfileModel(
      id: 'user-1',
      email: 'user@example.test',
      fullName: 'User',
      roles: const [],
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );
    expect(
      AuthState(user: testUser(), profile: activeNoRole).phase,
      AuthPhase.noRole,
    );
    expect(
      AuthState(user: testUser(), error: 'profile_missing').phase,
      AuthPhase.missingProfile,
    );
    expect(
      AuthState(user: testUser(), error: 'profile_load_failed').phase,
      AuthPhase.failed,
    );
    expect(
      AuthState(user: testUser(), profile: testProfile()).phase,
      AuthPhase.ready,
    );
    expect(
      AuthState(user: testUser(), profile: testProfile(active: false)).phase,
      AuthPhase.inactive,
    );
    expect(
      AuthState(user: testUser(), profile: testProfile(banned: true)).phase,
      AuthPhase.banned,
    );
    expect(
      AuthState(
        user: testUser(),
        profile: testProfile(id: 'another-user'),
      ).phase,
      AuthPhase.missingProfile,
    );
  });

  test('clearing identity clears profile and grants together', () {
    final cleared = AuthState(
      user: testUser(),
      profile: testProfile(),
      permissionCodes: const {'grades.manage'},
    ).copyWith(clearIdentity: true, isLoading: true);

    expect(cleared.user, isNull);
    expect(cleared.profile, isNull);
    expect(cleared.permissionCodes, isEmpty);
    expect(cleared.phase, AuthPhase.initializing);
  });

  test(
    'role and capability parsing covers canonical codes and the messaging RPC',
    () {
      expect(UserRole.values, hasLength(21));
      expect(RolePermission.values, hasLength(31));
      expect(RolePermission.accessMessaging.code, 'messaging.access');
      expect(
        UserRole.values.map((role) => role.toDbString()).toSet(),
        hasLength(21),
      );
      for (final permission in RolePermission.values) {
        expect(RolePermissionX.tryFromCode(permission.code), permission);
      }
      expect(RolePermissionX.tryFromCode('service_role'), isNull);
    },
  );

  test(
    'permission refresh replaces previous grants and inactive profiles deny',
    () {
      final active = ProfileModel(
        id: 'user-1',
        email: 'user@example.test',
        fullName: 'User',
        roles: [UserRole.student],
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
        isActive: true,
      );
      final auth = AuthState(
        user: testUser(),
        permissionCodes: {'finance.read'},
      );
      final refreshed = auth.copyWith(
        profile: active,
        permissionCodes: {'courses.enroll'},
      );

      expect(refreshed.hasRole, isTrue);
      expect(refreshed.permissionCodes, {'courses.enroll'});
      expect(refreshed.hasPermission(RolePermission.viewFinance), isFalse);
      expect(
        refreshed
            .copyWith(
              profile: ProfileModel(
                id: 'inactive',
                email: 'inactive@example.test',
                fullName: 'Inactive',
                roles: [UserRole.student],
                createdAt: DateTime.utc(2026),
                updatedAt: DateTime.utc(2026),
                isActive: false,
              ),
            )
            .hasRole,
        isFalse,
      );
    },
  );

  test('university login accepts prefixes and full university email', () {
    expect(
      normalizeUniversityEmail(' Student.Dev '),
      'student.dev@horus.edu.eg',
    );
    expect(
      normalizeUniversityEmail(' Student.Dev@Horus.edu.eg '),
      'student.dev@horus.edu.eg',
    );
    expect(isUniversityEmail('student.dev'), isTrue);
    expect(isUniversityEmail('student.dev@horus.edu.eg'), isTrue);
    expect(isUniversityEmail('student@elsewhere.example'), isFalse);
    expect(isUniversityEmail('not an email'), isFalse);
  });
}
