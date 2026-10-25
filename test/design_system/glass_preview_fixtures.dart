import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/academic/presentation/providers/course_catalog_provider.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

// Network boundary fixtures stay in this test-only visual harness.
class GlassPreviewAuth extends AuthController {
  @override
  AuthState build() => AuthState(
    profile: ProfileModel(
      id: 'visual-user',
      email: 'preview@example.invalid',
      fullName: 'Visual Student',
      roles: [UserRole.student],
      isActive: true,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: {
      RolePermission.viewProfile.code,
      RolePermission.enrollCourses.code,
    },
    user: User(
      id: 'visual-user',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-10-24T00:00:00Z',
    ),
  );
}

final glassPreviewCatalog = CourseCatalogState(
  courses: [
    Course(
      id: 'software',
      code: 'CS301',
      name: 'Software Engineering',
      nameAr: 'هندسة البرمجيات وتصميم النظم',
      credits: 3,
      departmentId: 'visual-dept',
    ),
    Course(
      id: 'databases',
      code: 'CS305',
      name: 'Advanced Databases',
      nameAr: 'قواعد البيانات المتقدمة',
      credits: 3,
      departmentId: 'visual-dept',
    ),
    Course(
      id: 'networks',
      code: 'CS307',
      name: 'Computer Networks',
      nameAr: 'شبكات الحاسب',
      credits: 3,
      departmentId: 'visual-dept',
    ),
  ],
  enrolledCourseIds: const {'software', 'databases', 'networks'},
  workspaceCourseIds: const {'software', 'databases', 'networks'},
  showCatalog: true,
);
