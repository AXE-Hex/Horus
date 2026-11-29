import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';
import 'package:horus/features/academic/presentation/widgets/academic_draft_archive_controls.dart';
import 'package:horus/features/academic/presentation/widgets/academic_draft_search.dart';
import 'package:horus/features/academic/presentation/widgets/academic_draft_destination_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/academic_draft_name_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/course_draft_upload_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/course_image_preview.dart';
import 'package:horus/features/academic/domain/academic_draft_text_format.dart';
import 'package:horus/features/academic/presentation/widgets/course_draft_pdf_preview.dart';
import 'package:horus/features/academic/presentation/widgets/course_pdf_document.dart';
import 'package:horus/features/academic/presentation/widgets/course_draft_text_preview.dart';
import 'package:horus/features/academic/presentation/widgets/course_video_preview.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

enum _DraftFileAction { rename, move, copy, download }

final coursePdfPreviewAvailableProvider = Provider<bool>(
  (ref) => canOpenCoursePdfDocument,
);

typedef _FilePage = ({
  String courseId,
  String folderId,
  int offset,
  bool archived,
  String query,
  AcademicDraftSort sort,
  AuthenticatedUiScope scope,
});

final _filesProvider = FutureProvider.autoDispose
    .family<List<AcademicDraftFile>, _FilePage>((ref, page) {
      if (ref.watch(authenticatedUiScopeProvider) != page.scope ||
          !ref
              .watch(authControllerProvider)
              .hasPermission(RolePermission.uploadMaterials)) {
        return const [];
      }
      return ref
          .watch(academicDraftFolderRepositoryProvider)
          .listFiles(
            courseId: page.courseId,
            folderId: page.folderId,
            offset: page.offset,
            archived: page.archived,
            query: page.query,
            sort: page.sort,
          );
    }, retry: (attempt, error) => null);

class CourseDraftFilesDialog extends ConsumerStatefulWidget {
  const CourseDraftFilesDialog({
    super.key,
    required this.courseId,
    required this.folder,
    required this.scope,
  });

  final String courseId;
  final AcademicDraftFolder folder;
  final AuthenticatedUiScope scope;

  @override
  ConsumerState<CourseDraftFilesDialog> createState() =>
      _CourseDraftFilesDialogState();
}

class _CourseDraftFilesDialogState
    extends ConsumerState<CourseDraftFilesDialog> {
  int _offset = 0;
  final _selection = AcademicDraftArchiveSelection();
  bool _saving = false;
  String? _saveError;
  AcademicDraftFileCopy? _pendingCopy;
  final _search = TextEditingController();
  Timer? _searchDelay;
  bool _showFilters = false;
  String _query = '';
  AcademicDraftSort _sort = AcademicDraftSort.recent;

  @override
  void dispose() {
    _searchDelay?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _setListCriteria(String query, AcademicDraftSort sort) {
    if (!_ownsScope || (_query == query && _sort == sort)) return;
    setState(() {
      _query = query;
      _sort = sort;
      _offset = 0;
      _selection.reset();
      _saveError = null;
    });
  }

  void _toggleFilters() {
    _searchDelay?.cancel();
    if (_showFilters) {
      _search.clear();
      _setListCriteria('', AcademicDraftSort.recent);
    }
    setState(() => _showFilters = !_showFilters);
  }

  void _queryChanged(String value) {
    _searchDelay?.cancel();
    _searchDelay = Timer(const Duration(milliseconds: 250), () {
      if (_ownsScope) _setListCriteria(value.trim(), _sort);
    });
  }

  bool get _ownsScope =>
      mounted &&
      ref.read(authenticatedUiScopeProvider) == widget.scope &&
      ref
          .read(authControllerProvider)
          .hasPermission(RolePermission.uploadMaterials);

  _FilePage get _page => (
    courseId: widget.courseId,
    folderId: widget.folder.id,
    offset: _offset,
    archived: _selection.archived,
    query: _query,
    sort: _sort,
    scope: widget.scope,
  );

  Future<void> _upload([
    CourseDraftUploadKind kind = CourseDraftUploadKind.image,
  ]) async {
    final uploaded = await showHorusDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CourseDraftUploadDialog(
        courseId: widget.courseId,
        folderId: widget.folder.id,
        scope: widget.scope,
        kind: kind,
      ),
    );
    if (uploaded != true ||
        !mounted ||
        ref.read(authenticatedUiScopeProvider) != widget.scope) {
      return;
    }
    setState(() => _offset = 0);
    ref.invalidate(_filesProvider(_page));
  }

  Future<bool> _downloadFile(AcademicDraftFile file) async {
    if (!_ownsScope || _saving) return false;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      final repository = ref.read(academicDraftFolderRepositoryProvider);
      final mime = file.mime;
      final text = AcademicDraftTextFormat.fromMime(mime);
      final url = await switch (mime) {
        'application/pdf' => repository.downloadPdfUrl(file.id),
        _ when text != null => repository.downloadTextUrl(file.id, text),
        final String value => repository.downloadImageUrl(file.id, value),
        _ => throw StateError('File type unavailable for download'),
      };
      if (!_ownsScope) return false;
      final opened = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!opened && _ownsScope) {
        setState(() => _saveError = t.course_workspace.file_action_failed);
      }
      return opened;
    } catch (_) {
      if (_ownsScope) {
        setState(() => _saveError = t.course_workspace.file_action_failed);
      }
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _openPdf(AcademicDraftFile file) async {
    if (!_ownsScope || _saving) return;
    if (!ref.read(coursePdfPreviewAvailableProvider)) {
      await _downloadFile(file);
      return;
    }
    await showHorusDialog<void>(
      context: context,
      builder: (_) => CourseDraftPdfPreview(
        file: file,
        scope: widget.scope,
        onDownload: () => _downloadFile(file),
      ),
    );
  }

  Future<void> _openText(
    AcademicDraftFile file,
    AcademicDraftTextFormat format,
  ) async {
    if (!_ownsScope || _saving) return;
    await showHorusDialog<void>(
      context: context,
      builder: (_) => CourseDraftTextPreview(
        file: file,
        format: format,
        scope: widget.scope,
        onDownload: () => _downloadFile(file),
      ),
    );
  }

  Future<void> _rename(AcademicDraftFile file) async {
    if (!_ownsScope || _saving) return;
    final title = await promptAcademicDraftName(
      context,
      scope: widget.scope,
      fieldLabel: t.academic.file_title,
      initial: file.title,
    );
    if (title == null || title == file.title || !_ownsScope) return;
    await _save(
      () => ref
          .read(academicDraftFolderRepositoryProvider)
          .renameFile(
            courseId: widget.courseId,
            folderId: widget.folder.id,
            file: file,
            newTitle: title,
          ),
    );
  }

  Future<bool> _save(Future<void> Function() command) async {
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await command();
      if (_ownsScope) {
        ref.invalidate(_filesProvider);
      }
      return true;
    } on AppException catch (error) {
      if (_ownsScope) {
        setState(() => _saveError = error.message);
        if (error.kind == AppErrorKind.conflict) {
          ref.invalidate(_filesProvider(_page));
        }
      }
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _move(AcademicDraftFile file) async {
    if (!_ownsScope || _saving) return;
    final destination = await pickAcademicDraftDestination(context, (
      courseId: widget.courseId,
      scope: widget.scope,
      excludedFolderId: widget.folder.id,
      action: AcademicDraftPlacementAction.move,
      excludedSubtreeId: null,
    ));
    final folderId = destination?.lastOrNull?.id;
    if (folderId == null || !_ownsScope) return;
    await _save(
      () => ref
          .read(academicDraftFolderRepositoryProvider)
          .moveFile(
            courseId: widget.courseId,
            fileId: file.id,
            expectedFolderId: widget.folder.id,
            destinationId: folderId,
          ),
    );
  }

  Future<void> _copy(AcademicDraftFile file) async {
    if (!_ownsScope || _saving) return;
    final destination = await pickAcademicDraftDestination(context, (
      courseId: widget.courseId,
      scope: widget.scope,
      excludedFolderId: null,
      excludedSubtreeId: null,
      action: AcademicDraftPlacementAction.copy,
    ));
    final folderId = destination?.lastOrNull?.id;
    if (folderId == null || !_ownsScope) return;
    final copy = _copyRequest(file.id, folderId);
    _pendingCopy = copy;
    final complete = await _save(
      () => ref.read(academicDraftFolderRepositoryProvider).copyFile(copy),
    );
    if (complete && _ownsScope) _pendingCopy = null;
  }

  AcademicDraftFileCopy _copyRequest(String fileId, String destinationId) {
    final pending = _pendingCopy;
    if (pending != null &&
        pending.fileId == fileId &&
        pending.destinationId == destinationId) {
      return pending;
    }
    return (
      courseId: widget.courseId,
      fileId: fileId,
      sourceFolderId: widget.folder.id,
      destinationId: destinationId,
      copyId: const Uuid().v4(),
    );
  }

  void _toggleArchive() => setState(() {
    _selection.toggleArchive();
    _offset = 0;
    _saveError = null;
  });

  Future<void> _setSelectedArchived() async {
    if (!_ownsScope || _saving || !_selection.hasItems) return;
    final page = _page;
    final selected = _selection.ids;
    final saved = await _save(
      () => ref
          .read(academicDraftFolderRepositoryProvider)
          .setFilesArchived(
            courseId: page.courseId,
            folderId: page.folderId,
            ids: selected,
            archived: !page.archived,
          ),
    );
    if (saved && _ownsScope && _page == page) {
      setState(() {
        _selection.reset();
        _offset = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final allowed =
        ref.watch(authenticatedUiScopeProvider) == widget.scope &&
        ref
            .watch(authControllerProvider)
            .hasPermission(RolePermission.uploadMaterials);
    final files = allowed ? ref.watch(_filesProvider(_page)) : null;
    final compact =
        MediaQuery.sizeOf(context).width < 500 ||
        MediaQuery.textScalerOf(context).scale(16) >= 24;
    final showAlternateUploads =
        files?.hasValue == true &&
        !_selection.selecting &&
        !_selection.archived;
    return HorusDialog(
      title: AcademicDraftArchiveHeader(
        title: allowed && _selection.archived
            ? t.course_workspace.draft_archive
            : allowed
            ? widget.folder.name
            : t.course_workspace.draft_files,
        selection: _selection,
        onToggleArchive: allowed && !_saving ? _toggleArchive : null,
        additionalAction: allowed
            ? IconButton(
                tooltip: _showFilters
                    ? t.course_workspace.draft_close_search
                    : t.course_workspace.draft_search_files,
                onPressed: _saving ? null : _toggleFilters,
                icon: Icon(_showFilters ? Icons.search_off : Icons.search),
              )
            : null,
        onToggleSelection:
            allowed &&
                !_saving &&
                !_selection.archived &&
                (files?.asData?.value.isNotEmpty == true ||
                    _selection.selecting)
            ? () => setState(_selection.toggleSelection)
            : null,
      ),
      content: SizedBox(
        width: 560,
        height: MediaQuery.sizeOf(context).height * (_showFilters ? .66 : .43),
        child: Column(
          children: [
            if (allowed && _showFilters) ...[
              _filterControls(),
              const SizedBox(height: AppSpacing.sm),
            ],
            Expanded(
              child:
                  files?.when(
                    skipLoadingOnRefresh: false,
                    loading: () => const HorusLoadingState(inline: true),
                    error: (_, _) => HorusErrorState(
                      message: t.course_workspace.file_action_failed,
                      onRetry: () => ref.invalidate(_filesProvider(_page)),
                    ),
                    data: (rows) => _buildFiles(rows, compact: compact),
                  ) ??
                  Text(t.resource_errors.forbidden),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.shared.close),
        ),
        if (files?.hasValue == true && _selection.selecting)
          AcademicDraftArchiveAction(
            archived: _selection.archived,
            onPressed: _saving || !_selection.hasItems
                ? null
                : _setSelectedArchived,
          )
        else if (files?.hasValue == true)
          FilledButton.icon(
            onPressed: _saving ? null : _upload,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: Text(t.course_workspace.upload_draft_image),
          ),
        if (showAlternateUploads)
          if (compact)
            PopupMenuButton<CourseDraftUploadKind>(
              enabled: !_saving,
              tooltip: t.academic.upload,
              icon: const Icon(Icons.attach_file),
              onSelected: _upload,
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: CourseDraftUploadKind.video,
                  child: Text(t.course_workspace.upload_draft_video),
                ),
                PopupMenuItem(
                  value: CourseDraftUploadKind.pdf,
                  child: Text(t.course_workspace.upload_draft_pdf),
                ),
                PopupMenuItem(
                  value: CourseDraftUploadKind.text,
                  child: Text(t.course_workspace.upload_draft_text),
                ),
              ],
            )
          else ...[
            OutlinedButton.icon(
              onPressed: _saving
                  ? null
                  : () => _upload(CourseDraftUploadKind.video),
              icon: const Icon(Icons.video_file_outlined),
              label: Text(t.course_workspace.upload_draft_video),
            ),
            OutlinedButton.icon(
              onPressed: _saving
                  ? null
                  : () => _upload(CourseDraftUploadKind.pdf),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: Text(t.course_workspace.upload_draft_pdf),
            ),
            OutlinedButton.icon(
              onPressed: _saving
                  ? null
                  : () => _upload(CourseDraftUploadKind.text),
              icon: const Icon(Icons.description_outlined),
              label: Text(t.course_workspace.upload_draft_text),
            ),
          ],
      ],
    );
  }

  Widget _filterControls() => AcademicDraftSearch(
    controller: _search,
    sort: _sort,
    folder: false,
    enabled: !_saving,
    onChanged: _queryChanged,
    onSort: (sort) {
      _searchDelay?.cancel();
      _setListCriteria(_search.text.trim(), sort);
    },
  );

  Widget _buildFiles(
    List<AcademicDraftFile> rows, {
    required bool compact,
  }) => Column(
    children: [
      if (_saving) const LinearProgressIndicator(),
      Expanded(
        child: rows.isEmpty && _saveError == null
            ? HorusEmptyState(
                icon: Icons.image_outlined,
                title: _query.isNotEmpty
                    ? t.course_workspace.draft_search_empty
                    : _selection.archived
                    ? t.course_workspace.draft_archive_empty
                    : t.course_workspace.no_draft_files,
              )
            : ListView.builder(
                itemCount: rows.length + (_saveError == null ? 0 : 1),
                itemBuilder: (_, index) {
                  final error = _saveError;
                  if (error != null && index == 0) {
                    return Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Semantics(liveRegion: true, child: Text(error)),
                    );
                  }
                  final file = rows[index - (error == null ? 0 : 1)];
                  if (_selection.selecting) {
                    return CheckboxListTile(
                      contentPadding: compact ? EdgeInsets.zero : null,
                      title: Text(file.title),
                      value: _selection.contains(file.id),
                      onChanged: _saving
                          ? null
                          : (selected) => setState(
                              () =>
                                  _selection.select(file.id, selected == true),
                            ),
                    );
                  }
                  final pdf = file.mime == 'application/pdf';
                  final text = AcademicDraftTextFormat.fromMime(file.mime);
                  return ListTile(
                    contentPadding: compact ? EdgeInsets.zero : null,
                    horizontalTitleGap: compact ? AppSpacing.sm : null,
                    minLeadingWidth: compact ? 0 : null,
                    leading: Icon(switch (file.mime) {
                      'video/mp4' => Icons.video_file_outlined,
                      'application/pdf' => Icons.picture_as_pdf_outlined,
                      _ when text != null => Icons.description_outlined,
                      _ => Icons.image_outlined,
                    }),
                    title: Text(file.title),
                    subtitle: pdf
                        ? Text(
                            ref.watch(coursePdfPreviewAvailableProvider)
                                ? t.course_workspace.preview_pdf
                                : t.course_workspace.download_material,
                          )
                        : text != null
                        ? Text(t.course_workspace.preview_draft_text)
                        : null,
                    trailing: PopupMenuButton<_DraftFileAction>(
                      enabled: !_saving,
                      tooltip: t.navigation.more,
                      style: compact
                          ? const ButtonStyle(
                              minimumSize: WidgetStatePropertyAll(
                                Size.square(kMinInteractiveDimension),
                              ),
                            )
                          : null,
                      onSelected: (action) => switch (action) {
                        _DraftFileAction.rename => _rename(file),
                        _DraftFileAction.move => _move(file),
                        _DraftFileAction.copy => _copy(file),
                        _DraftFileAction.download => _downloadFile(file),
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: _DraftFileAction.rename,
                          child: Text(t.course_workspace.rename_draft),
                        ),
                        PopupMenuItem(
                          value: _DraftFileAction.move,
                          child: Text(t.course_workspace.draft_move),
                        ),
                        PopupMenuItem(
                          value: _DraftFileAction.copy,
                          child: Text(t.course_workspace.draft_copy),
                        ),
                        if (AcademicDraftFolderRepository.imageExtensions
                            .containsKey(file.mime))
                          PopupMenuItem(
                            value: _DraftFileAction.download,
                            child: Text(t.course_workspace.download_material),
                          ),
                      ],
                    ),
                    onTap: pdf
                        ? (_saving ? null : () => _openPdf(file))
                        : text != null
                        ? (_saving ? null : () => _openText(file, text))
                        : () => showHorusDialog<void>(
                            context: context,
                            builder: (_) => file.mime == 'video/mp4'
                                ? CourseVideoPreview(
                                    courseId: widget.courseId,
                                    fileId: file.id,
                                    title: file.title,
                                    scope: widget.scope,
                                    isDraft: true,
                                  )
                                : CourseImagePreview(
                                    courseId: widget.courseId,
                                    fileId: file.id,
                                    title: file.title,
                                    scope: widget.scope,
                                    isDraft: true,
                                  ),
                          ),
                  );
                },
              ),
      ),
      if (_offset > 0 || rows.length == AcademicDraftFolderRepository.pageSize)
        Wrap(
          children: [
            if (_offset > 0)
              TextButton(
                onPressed: _saving
                    ? null
                    : () => setState(() {
                        _selection.reset();
                        _offset -= AcademicDraftFolderRepository.pageSize;
                      }),
                child: Text(t.extracted.previous),
              ),
            if (rows.length == AcademicDraftFolderRepository.pageSize)
              TextButton(
                onPressed: _saving
                    ? null
                    : () => setState(() {
                        _selection.reset();
                        _offset += AcademicDraftFolderRepository.pageSize;
                      }),
                child: Text(t.extracted.next),
              ),
          ],
        ),
    ],
  );
}
