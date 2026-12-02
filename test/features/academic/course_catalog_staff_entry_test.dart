import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';
import 'package:horus/features/academic/presentation/providers/course_catalog_provider.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:horus/features/enrollment/data/repositories/enrollment_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, User;

class _FixtureAuth extends AuthController {
  _FixtureAuth(this.value);

  final AuthState value;

  @override
  AuthState build() => value;
}

class _FixtureAcademicRepository extends AcademicRepository {
  _FixtureAcademicRepository({
    this.currentTerm = true,
    this.includeOwnedCourse = false,
  }) : super(SupabaseClient('http://localhost', 'test'));

  final bool currentTerm;
  final bool includeOwnedCourse;

  @override
  Future<AcademicSemester?> getCurrentSemester() async => currentTerm
      ? const AcademicSemester(
          id: 'current-term',
          code: 'FALL-2026',
          nameEn: 'Fall 2026',
        )
      : null;

  @override
  Future<List<Course>> getCoursesByProfessor(String professorId) async =>
      includeOwnedCourse
      ? [
          Course(
            id: 'owned-course',
            code: 'CS102',
            name: 'Programming',
            credits: 3,
            departmentId: 'department-1',
          ),
        ]
      : [];

  @override
  Future<List<Course>> getCourses({
    String? semester,
    int offset = 0,
    int limit = 100,
  }) async => [
    Course(
      id: 'catalog-course',
      code: 'CS100',
      name: 'Course catalog',
      credits: 3,
      departmentId: 'department-1',
    ),
  ];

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

class _FixtureEnrollments extends EnrollmentRepository {
  _FixtureEnrollments(super.client);

  @override
  Future<List<EnrollmentRecord>> getStudentEnrollments(
    String studentId, {
    String? semester,
    int offset = 0,
    int limit = 100,
  }) async {
    final now = DateTime.utc(2026);
    return [
      for (final (id, status, nestedId) in [
        ('approved-course', EnrollmentStatus.approved, 'approved-course'),
        ('pending-course', EnrollmentStatus.pending, 'pending-course'),
        ('catalog-course', EnrollmentStatus.pending, 'catalog-course'),
        ('withdrawn-course', EnrollmentStatus.withdrawn, 'withdrawn-course'),
        (
          'inconsistent-course',
          EnrollmentStatus.approved,
          'invalid-nested-row',
        ),
      ])
        EnrollmentRecord(
          id: 'enrollment-$id',
          studentId: studentId,
          courseId: id,
          status: status,
          semester: 'FALL-2026',
          enrolledAt: now,
          createdAt: now,
          updatedAt: now,
          course: Course(
            id: nestedId,
            code: 'CS101',
            name: 'Enrollment course',
            credits: 3,
            departmentId: 'department-1',
          ),
        ),
    ];
  }
}

void main() {
  test(
    'own enrollments and staff assignments remain visible outside the catalog page',
    () async {
      final user = User(
        id: 'student-and-professor',
        appMetadata: const {},
        userMetadata: const {},
        aud: 'authenticated',
        createdAt: '2026-01-01T00:00:00Z',
      );
      final now = DateTime.utc(2026);
      final auth = AuthState(
        user: user,
        profile: ProfileModel(
          id: user.id,
          email: 'joint-role@example.invalid',
          fullName: 'Joint-role fixture',
          roles: [UserRole.student, UserRole.professor],
          isActive: true,
          createdAt: now,
          updatedAt: now,
        ),
        permissionCodes: {
          RolePermission.enrollCourses.code,
          RolePermission.manageGrades.code,
        },
      );
      final client = SupabaseClient('http://localhost', 'test');
      addTearDown(client.dispose);
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => _FixtureAuth(auth)),
          academicRepositoryProvider.overrideWithValue(
            _FixtureAcademicRepository(),
          ),
          enrollmentRepositoryProvider.overrideWithValue(
            _FixtureEnrollments(client),
          ),
        ],
      );
      addTearDown(container.dispose);
      final state = await container.read(courseCatalogProvider(user.id).future);

      expect(state.courses.map((course) => course.id), [
        'catalog-course',
        'approved-course',
        'pending-course',
        'assigned-course',
      ]);
      expect(state.enrolledCourses.map((course) => course.id), [
        'catalog-course',
        'approved-course',
        'pending-course',
      ]);
      expect(
        state.workspaceCourseIds,
        containsAll(['approved-course', 'assigned-course']),
      );
      expect(state.workspaceCourseIds, isNot(contains('pending-course')));
      expect(state.courses.first.name, 'Course catalog');
    },
  );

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
  for (final role in [UserRole.professor, UserRole.lecturer]) {
    test('${role.name} sees their own course without a current term', () async {
      final user = User(
        id: 'teacher-1',
        appMetadata: const {},
        userMetadata: const {},
        aud: 'authenticated',
        createdAt: '2026-01-01T00:00:00Z',
      );
      final auth = AuthState(
        user: user,
        profile: ProfileModel(
          id: user.id,
          email: 'teacher@example.invalid',
          fullName: 'Teacher',
          roles: [role],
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
            _FixtureAcademicRepository(
              currentTerm: false,
              includeOwnedCourse: true,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      final result = await container.read(
        courseCatalogProvider(user.id).future,
      );
      expect(result.courses.map((course) => course.id), ['owned-course']);
      expect(result.workspaceCourseIds, contains('owned-course'));
      expect(result.showCatalog, isFalse);
    });
  }
}
