part of 'course_material_audience_folders.dart';

final _folderPath = FutureProvider.autoDispose
    .family<
      List<CourseMaterialFolder>,
      ({String courseId, String folderId, AuthenticatedUiScope scope})
    >((ref, folder) async {
      if (!ref.watch(authControllerProvider.select((actor) => actor.isReady)) ||
          ref.watch(authenticatedUiScopeProvider) != folder.scope) {
        return const [];
      }
      final path = await ref
          .watch(courseMaterialAudienceRepositoryProvider)
          .getFolderPath(courseId: folder.courseId, folderId: folder.folderId);
      return ref.mounted &&
              ref.read(authenticatedUiScopeProvider) == folder.scope
          ? path
          : const [];
    }, retry: (_, _) => null);

/// Dedicated course materials page. Names and ancestors come only from the
/// server's current session- and audience-scoped folder path.
class CourseMaterialFolderScreen extends ConsumerWidget {
  const CourseMaterialFolderScreen({
    super.key,
    required this.courseId,
    required this.folderId,
  });

  final String courseId;
  final String folderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scope = ref.watch(authenticatedUiScopeProvider);
    final request = _folderPath((
      courseId: courseId,
      folderId: folderId,
      scope: scope,
    ));
    // Keep course-scoped browsing state alive while the next folder path loads.
    final memory = ref.watch(
      _folderBrowsingMemory((courseId: courseId, scope: scope)),
    );
    final state = ref.watch(request);
    return state.when(
      skipLoadingOnRefresh: false,
      loading: () => _frame(context, const HorusLoadingState()),
      error: (_, _) => _frame(
        context,
        HorusErrorState(
          message: t.course_workspace.file_action_failed,
          onRetry: () => ref.invalidate(request),
        ),
      ),
      data: (path) => path.isEmpty
          ? _frame(
              context,
              HorusEmptyState(
                icon: Icons.lock_outline,
                title: t.resource_errors.forbidden,
              ),
            )
          : _FolderListing(
              key: ValueKey((courseId, folderId, scope)),
              courseId: courseId,
              scope: scope,
              memory: memory,
              firstFolder: path.last,
              ancestors: path.take(path.length - 1).toList(growable: false),
            ),
    );
  }

  Widget _frame(BuildContext context, Widget body) => HorusPageScaffold(
    appBar: AppBar(
      leading: BackButton(
        onPressed: () => context.go(courseMaterialsLocation(courseId)),
      ),
      title: Text(t.course_workspace.materials),
    ),
    body: body,
  );
}
