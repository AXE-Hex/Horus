import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';

final currentSemesterProvider = FutureProvider<AcademicSemester?>((ref) {
  final scope = ref.watch(authenticatedUiScopeProvider);
  if (scope.context == null) return null;
  return ref.watch(academicRepositoryProvider).getCurrentSemester();
}, retry: (attempt, error) => null);
