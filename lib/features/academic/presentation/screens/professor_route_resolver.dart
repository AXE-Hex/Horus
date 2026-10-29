import 'package:horus/features/academic/presentation/providers/professor_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/router/route_arguments.dart';
import 'package:horus/core/router/route_data_screen.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/features/academic/data/models/professor_profile_models.dart';
import 'package:horus/features/academic/presentation/screens/manage_groups_screen.dart';
import 'package:horus/features/academic/presentation/screens/manage_tas_screen.dart';
import 'package:horus/features/academic/presentation/screens/professor_profile_screen.dart';

enum ProfessorRouteDestination {
  profile('/professor-profile'),
  tas('/manage-tas'),
  groups('/manage-groups');

  const ProfessorRouteDestination(this.path);
  final String path;
}

class ProfessorRouteResolver extends ConsumerWidget {
  const ProfessorRouteResolver({
    super.key,
    required this.destination,
    this.professorId,
    this.courseId,
  });

  final ProfessorRouteDestination destination;
  final String? professorId;
  final String? courseId;

  Widget _screen(ProfessorProfile profile) => switch (destination) {
    ProfessorRouteDestination.profile => ProfessorProfileScreen(
      profile: profile,
    ),
    ProfessorRouteDestination.tas => ManageTasScreen(
      profile: profile,
      courseId: courseId,
    ),
    ProfessorRouteDestination.groups => ManageGroupsScreen(profile: profile),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    if (!auth.isAuthenticated ||
        auth.isLoading ||
        !canAccessRouteForState(destination.path, auth)) {
      return const RouteArgumentRecoveryScreen();
    }
    if (destination == ProfessorRouteDestination.profile) {
      final id = professorId;
      if (id == null) return const RouteArgumentRecoveryScreen();
      final provider = professorProfileByIdProvider(id);
      return RouteDataScreen<ProfessorProfile>(
        resource: ref.watch(provider),
        onRetry: () => ref.invalidate(provider),
        builder: _screen,
      );
    }
    // Current manager producers load the signed-in professor, never another
    // professor selected by URL. Keep that established profile-wide scope.
    return RouteDataScreen<ProfessorProfile>(
      resource: ref.watch(professorProfileProvider),
      onRetry: () => ref.invalidate(professorProfileProvider),
      builder: _screen,
    );
  }
}
