import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/repositories/course_material_audience_repository.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

typedef _VersionPage = ({
  String courseId,
  String folderId,
  String fileId,
  int offset,
  AuthenticatedUiScope scope,
});

final _versionHistory = FutureProvider.autoDispose
    .family<List<CourseMaterialVersion>, _VersionPage>((ref, page) async {
      if (ref.watch(authenticatedUiScopeProvider) != page.scope ||
          !ref
              .watch(authControllerProvider)
              .hasPermission(RolePermission.uploadMaterials)) {
        return const [];
      }
      final versions = await ref
          .watch(courseMaterialAudienceRepositoryProvider)
          .listVersions(
            courseId: page.courseId,
            folderId: page.folderId,
            fileId: page.fileId,
            offset: page.offset,
          );
      if (!ref.mounted ||
          ref.read(authenticatedUiScopeProvider) != page.scope) {
        return const [];
      }
      return versions;
    }, retry: (_, _) => null);

class CourseMaterialVersionHistoryDialog extends ConsumerStatefulWidget {
  const CourseMaterialVersionHistoryDialog({
    super.key,
    required this.courseId,
    required this.folderId,
    required this.fileId,
    required this.scope,
  });

  final String courseId;
  final String folderId;
  final String fileId;
  final AuthenticatedUiScope scope;

  @override
  ConsumerState<CourseMaterialVersionHistoryDialog> createState() =>
      _CourseMaterialVersionHistoryDialogState();
}

class _CourseMaterialVersionHistoryDialogState
    extends ConsumerState<CourseMaterialVersionHistoryDialog> {
  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final allowed =
        ref.watch(authenticatedUiScopeProvider) == widget.scope &&
        ref
            .watch(authControllerProvider)
            .hasPermission(RolePermission.uploadMaterials);
    final provider = _versionHistory((
      courseId: widget.courseId,
      folderId: widget.folderId,
      fileId: widget.fileId,
      offset: _offset,
      scope: widget.scope,
    ));
    return HorusDialog(
      title: Text(t.course_workspace.material_version_history),
      scrollable: false,
      content: SizedBox(
        width: 480,
        height: MediaQuery.sizeOf(context).height * .40,
        child: allowed
            ? ref
                  .watch(provider)
                  .when(
                    skipLoadingOnRefresh: false,
                    loading: () => const HorusLoadingState(inline: true),
                    error: (_, _) => HorusErrorState(
                      message: t.course_workspace.file_action_failed,
                      onRetry: () => ref.invalidate(provider),
                    ),
                    data: _versions,
                  )
            : Text(t.resource_errors.forbidden),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.shared.close),
        ),
      ],
    );
  }

  Widget _versions(List<CourseMaterialVersion> versions) {
    final locale = MaterialLocalizations.of(context);
    final pageSize = CourseMaterialAudienceRepository.pageSize;
    final canContinue = versions.length == pageSize;
    if (versions.isEmpty && _offset == 0) {
      return HorusEmptyState(
        icon: Icons.history,
        title: t.course_workspace.material_no_previous_versions,
      );
    }
    return ListView(
      children: [
        for (final version in versions)
          ListTile(
            key: ValueKey(version.id),
            leading: const Icon(Icons.history),
            title: Text(version.title),
            subtitle: Text(
              locale.formatMediumDate(version.replacedAt.toLocal()),
            ),
          ),
        if (_offset > 0 || canContinue)
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              if (_offset > 0)
                TextButton(
                  onPressed: () => setState(() => _offset -= pageSize),
                  child: Text(t.extracted.previous),
                ),
              if (canContinue)
                TextButton(
                  onPressed: () => setState(() => _offset += pageSize),
                  child: Text(t.extracted.next),
                ),
            ],
          ),
      ],
    );
  }
}
