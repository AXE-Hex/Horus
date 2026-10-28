import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';

final examScheduleProvider =
    FutureProvider.family<List<ExamScheduleRecord>, String>((
      ref,
      semester,
    ) async {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady) return const [];
      return await ref
          .watch(academicRepositoryProvider)
          .getExamSchedule(semester: semester);
    });
