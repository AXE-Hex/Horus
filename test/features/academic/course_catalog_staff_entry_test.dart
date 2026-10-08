import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';
import 'package:horus/features/academic/presentation/providers/course_catalog_provider.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, User;

class _FixtureAuth extends AuthController {
  _FixtureAuth(this.value);

  final AuthState value;

  @override
  AuthState build() => value;
}

class _FixtureAcademicRepository extends AcademicRepository {
  _FixtureAcademicRepository()
    : super(SupabaseClient('http://localhost', 'test'));

  @override
  Future<AcademicSemester?> getCurrentSemester() async =>
      const AcademicSemester(
        id: 'current-term',
        code: 'FALL-2026',
        nameEn: 'Fall 2026',
      );

  @override
  Future<List<Course>> getCoursesForAssignedProfessor(
    String profileId,
    String semesterId,
  ) async => [
    Course(
      id: 'assigned-course',
      code: 'BIO101',
      name: 'Biology',
      credits: 3,
      departmentId: 'department-1',
    ),
  ];
}

void main() {
  test(
    'Professor Courses list uses current-term schedule assignments',
    () async {
      final user = User(
        id: 'professor-1',
        appMetadata: const {},
        userMetadata: const {},
        aud: 'authenticated',
        createdAt: '2026-01-01T00:00:00Z',
      );
      final auth = AuthState(
        user: user,
        profile: ProfileModel(
          id: user.id,
          email: 'professor@example.invalid',
          fullName: 'Professor',
          roles: [UserRole.professor],
          isActive: true,
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        ),
        permissionCodes: {RolePermission.manageGrades.code},
      );
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => _FixtureAuth(auth)),
          academicRepositoryProvider.overrideWithValue(
            _FixtureAcademicRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final state = await container.read(courseCatalogProvider(user.id).future);

      expect(state.courses.map((course) => course.id), ['assigned-course']);
      expect(state.workspaceCourseIds, contains('assigned-course'));
      expect(state.showCatalog, isFalse);
    },
  );
}
