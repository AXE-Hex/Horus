import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';

final actionPlanProvider =
    FutureProvider.family<List<ActionPlanItemRecord>, String>((ref, studentId) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady || auth.user?.id != studentId) return const [];
      return ref.watch(academicRepositoryProvider).getActionPlan(studentId);
    });
