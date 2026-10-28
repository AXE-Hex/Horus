import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/features/academic/data/models/professor_profile_models.dart';
import 'package:horus/features/academic/data/repositories/professor_repository.dart';

final professorProfileProvider = FutureProvider<ProfessorProfile?>((ref) async {
  final auth = ref.watch(authControllerProvider);
  if (auth.user == null) return null;
  return ref
      .watch(professorRepositoryProvider)
      .getFullProfessorProfile(auth.user!.id);
});

final professorProfileByIdProvider =
    FutureProvider.family<ProfessorProfile?, String>((ref, id) async {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady) return null;
      return ref.watch(professorRepositoryProvider).getFullProfessorProfile(id);
    });

final availableTAsProvider = FutureProvider<List<TeachingAssistant>>((
  ref,
) async {
  final auth = ref.watch(authControllerProvider);
  if (!auth.hasPermission(RolePermission.manageTAs)) return const [];
  return ref.watch(professorRepositoryProvider).getAvailableTAs();
});

final professorAverageRatingProvider = FutureProvider.family<double, String>((
  ref,
  professorId,
) async {
  ref.watch(authControllerProvider);
  final details = await ref
      .watch(professorRepositoryProvider)
      .getProfessorDetails(professorId);
  return (details['general_rating'] as num?)?.toDouble() ?? 0.0;
});
