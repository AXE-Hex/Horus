import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/institutional/institutional.dart';
import 'package:horus/features/profiles/profiles.dart';

Map<String, dynamic> legacyCollegeVisualData(StaticCollegeData college) => {
  'id': college.id,
  'title': (Translations strings) => strings.$meta.locale.languageCode == 'ar'
      ? college.nameAr
      : college.nameEn,
  'image': college.imagePath,
  'color': college.themeColor,
};

// Resolve a historical visual catalog key to an actual current schema UUID.
// An absent match must never become an unscoped directory request.
final legacyCollegeProvider = FutureProvider.family<CollegeModel?, String>((
  ref,
  key,
) async {
  final auth = ref.watch(authControllerProvider);
  if (!auth.isReady) return null;
  final colleges = await ref
      .watch(institutionalRepositoryProvider)
      .getColleges();
  for (final college in colleges) {
    if (college.id == key || college.code?.toLowerCase() == key.toLowerCase()) {
      return college;
    }
  }
  return null;
});
final legacyCollegeStaffProvider =
    FutureProvider.family<List<DirectoryProfileModel>, String>((
      ref,
      key,
    ) async {
      final college = await ref.watch(legacyCollegeProvider(key).future);
      if (college == null) return const [];
      return ref.watch(collegeStaffListProvider(college.id).future);
    });
final legacyCollegeStatsProvider =
    FutureProvider.family<Map<String, int>, String>((ref, key) async {
      final college = await ref.watch(legacyCollegeProvider(key).future);
      if (college == null) return const {};
      return ref.watch(collegeRealTimeStatsProvider(college.id).future);
    });

final legacyCollegeDepartmentsProvider =
    FutureProvider.family<List<DepartmentModel>, String>((ref, key) async {
      final college = await ref.watch(legacyCollegeProvider(key).future);
      if (college == null) return const [];
      return ref
          .watch(institutionalRepositoryProvider)
          .getDepartments(collegeId: college.id);
    });
