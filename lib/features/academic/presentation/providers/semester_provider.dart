import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';

final currentSemesterProvider = FutureProvider<AcademicSemester?>((ref) {
  final auth = ref.watch(authControllerProvider);
  if (!auth.isReady) return null;
  return ref.watch(academicRepositoryProvider).getCurrentSemester();
}, retry: (attempt, error) => null);
