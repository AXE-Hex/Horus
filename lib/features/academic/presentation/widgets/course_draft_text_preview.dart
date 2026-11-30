import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';
import 'package:horus/features/academic/domain/academic_draft_text_format.dart';
import 'package:horus/shared/utils/content_direction.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:http/http.dart' as http;

typedef _TextDraft = ({
  String fileId,
  AcademicDraftTextFormat format,
  AuthenticatedUiScope scope,
  bool isAudienceScoped,
});

final _textPreviewProvider = FutureProvider.autoDispose
    .family<({String text, bool truncated})?, _TextDraft>((ref, draft) async {
      bool current() =>
          ref.mounted &&
          ref.read(authenticatedUiScopeProvider) == draft.scope &&
          ref
              .read(authControllerProvider)
              .canPreviewCourseText(isAudienceScoped: draft.isAudienceScoped);

      if (!current()) return null;
      final transport = http.Client();
      ref.onDispose(transport.close);
      final repository = ref.read(academicDraftFolderRepositoryProvider);
      final read = draft.isAudienceScoped
          ? repository.previewMaterialText
          : repository.previewText;
      final preview = await read(
        draft.fileId,
        format: draft.format,
        transport: transport,
        isCurrent: current,
      );
      return current() ? preview : null;
    }, retry: (_, _) => null);

class CourseDraftTextPreview extends ConsumerStatefulWidget {
  const CourseDraftTextPreview({
    super.key,
    required this.file,
    required this.format,
    required this.scope,
    required this.onDownload,
    this.isAudienceScoped = false,
  });

  final AcademicDraftFile file;
  final AcademicDraftTextFormat format;
  final AuthenticatedUiScope scope;
  final Future<bool> Function() onDownload;
  final bool isAudienceScoped;

  @override
  ConsumerState<CourseDraftTextPreview> createState() =>
      _CourseDraftTextPreviewState();
}

class _CourseDraftTextPreviewState
    extends ConsumerState<CourseDraftTextPreview> {
  bool _downloading = false;
  bool _failed = false;

  Future<void> _download() async {
    setState(() {
      _downloading = true;
      _failed = false;
    });
    final opened = await widget.onDownload();
    if (!mounted) return;
    setState(() {
      _downloading = false;
      _failed = !opened;
    });
  }

  @override
  Widget build(BuildContext context) {
    final allowed =
        ref.watch(authenticatedUiScopeProvider) == widget.scope &&
        ref
            .watch(authControllerProvider)
            .canPreviewCourseText(isAudienceScoped: widget.isAudienceScoped);
    final source = _textPreviewProvider((
      fileId: widget.file.id,
      format: widget.format,
      scope: widget.scope,
      isAudienceScoped: widget.isAudienceScoped,
    ));
    return Dialog.fullscreen(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        allowed
                            ? widget.file.title
                            : t.course_workspace.preview_draft_text,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                  if (allowed)
                    IconButton(
                      onPressed: _downloading ? null : _download,
                      tooltip: t.course_workspace.download_material,
                      icon: const Icon(Icons.file_download_outlined),
                    ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: t.shared.close,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            if (allowed && _downloading) const LinearProgressIndicator(),
            if (allowed && _failed)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text(t.course_workspace.file_action_failed),
              ),
            const Divider(height: 1),
            Expanded(
              child: allowed
                  ? ref
                        .watch(source)
                        .when(
                          skipLoadingOnRefresh: false,
                          loading: () => const HorusLoadingState(),
                          error: (_, _) => HorusErrorState(
                            message: t.course_workspace.file_action_failed,
                            onRetry: () => ref.invalidate(source),
                          ),
                          data: (preview) => preview == null
                              ? Center(
                                  child: Text(
                                    t.resource_errors.course_file_unavailable,
                                  ),
                                )
                              : SingleChildScrollView(
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      if (preview.truncated)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: AppSpacing.md,
                                          ),
                                          child: Text(
                                            t
                                                .course_workspace
                                                .draft_text_preview_truncated,
                                          ),
                                        ),
                                      if (preview.text.trim().isEmpty)
                                        Text(
                                          t
                                              .course_workspace
                                              .draft_text_preview_empty,
                                        )
                                      else
                                        SelectionArea(
                                          child: Text(
                                            preview.text,
                                            textDirection:
                                                widget.format ==
                                                    AcademicDraftTextFormat
                                                        .plain
                                                ? contentDirection(
                                                    preview.text,
                                                    Directionality.of(context),
                                                  )
                                                : TextDirection.ltr,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                        )
                  : Center(
                      child: Text(t.resource_errors.course_file_unavailable),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

extension on AuthState {
  bool canPreviewCourseText({required bool isAudienceScoped}) =>
      isAudienceScoped
      ? isReady
      : hasPermission(RolePermission.uploadMaterials);
}
