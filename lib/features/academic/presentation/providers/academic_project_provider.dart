import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/features/academic/data/repositories/academic_project_repository.dart';
import 'package:horus/features/academic/domain/academic_project.dart';

typedef AcademicProjectScope = ({
  AuthenticatedUiScope identity,
  String semesterId,
});

typedef AcademicProjectDetailScope = ({
  AuthenticatedUiScope identity,
  String projectId,
});

typedef AcademicProjectSubmissionScope = ({
  AuthenticatedUiScope identity,
  String teamId,
});

bool _authorized(Ref ref, AuthenticatedUiScope identity) {
  final current = ref.watch(authenticatedUiScopeProvider);
  final ready = ref.watch(
    authControllerProvider.select((actor) => actor.isReady),
  );
  return current == identity && identity.context != null && ready;
}

final academicProjectsProvider = FutureProvider.autoDispose
    .family<List<AcademicProject>, AcademicProjectScope>((ref, scope) async {
      if (!_authorized(ref, scope.identity)) return [];
      return ref
          .watch(academicProjectRepositoryProvider)
          .list(scope.semesterId);
    }, retry: (_, _) => null);

final academicProjectOptionsProvider = FutureProvider.autoDispose
    .family<ProjectCreationOptions?, AcademicProjectScope>((ref, scope) async {
      if (!_authorized(ref, scope.identity)) return null;
      return ref
          .watch(academicProjectRepositoryProvider)
          .options(scope.semesterId);
    }, retry: (_, _) => null);

final academicProjectInvitationsProvider = FutureProvider.autoDispose
    .family<List<ProjectInvitation>, AuthenticatedUiScope>((
      ref,
      identity,
    ) async {
      if (!_authorized(ref, identity)) return [];
      return ref.watch(academicProjectRepositoryProvider).invitations();
    }, retry: (_, _) => null);

final academicProjectTeamsProvider = FutureProvider.autoDispose
    .family<List<ProjectTeam>, AcademicProjectDetailScope>((ref, scope) async {
      if (!_authorized(ref, scope.identity)) return [];
      return ref
          .watch(academicProjectRepositoryProvider)
          .teams(scope.projectId);
    }, retry: (_, _) => null);

final academicProjectSubmissionsProvider = FutureProvider.autoDispose
    .family<List<ProjectSubmission>, AcademicProjectSubmissionScope>((
      ref,
      scope,
    ) async {
      if (!_authorized(ref, scope.identity)) return [];
      return ref
          .watch(academicProjectRepositoryProvider)
          .submissions(scope.teamId);
    }, retry: (_, _) => null);

final academicProjectEventsProvider = StreamProvider.autoDispose
    .family<String?, AuthenticatedUiScope>((ref, identity) {
      if (!_authorized(ref, identity) || identity.userId == null) {
        return const Stream.empty();
      }
      return ref
          .watch(academicProjectRepositoryProvider)
          .watchChanges(identity.userId!);
    });
