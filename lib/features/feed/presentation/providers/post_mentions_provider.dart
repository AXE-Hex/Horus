import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/features/institutional/institutional.dart';

final postMentionCollegesProvider =
    FutureProvider.autoDispose<List<CollegeModel>>((ref) async {
      final actor = ref.watch(authControllerProvider);
      if (!actor.isReady) return const [];
      final colleges = await ref
          .watch(institutionalRepositoryProvider)
          .getColleges();
      return List.unmodifiable(colleges);
    });

// Preserve existing composer overrides while sharing the institutional read owner.
final postMentionDepartmentsProvider = collegeDepartmentsProvider;
