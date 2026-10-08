import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/features/academic/data/models/s2_grade_workspace.dart';
import 'package:horus/features/academic/data/repositories/s2_grading_repository.dart';

final s2GradeWorkspaceProvider = FutureProvider.autoDispose
    .family<S2GradeWorkspace?, String>((ref, key) {
      final split = key.split('|');
      if (split.length != 2) throw ArgumentError.value(key, 'key');
      return ref
          .watch(s2GradingRepositoryProvider)
          .loadWorkspace(courseId: split[0], semesterId: split[1]);
    });
