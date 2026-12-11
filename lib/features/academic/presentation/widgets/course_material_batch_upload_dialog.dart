import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';
import 'package:horus/features/academic/domain/academic_draft_text_format.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:uuid/uuid.dart';

typedef _Selection = ({
  XFile file,
  String id,
  String? mime,
  String? error,
  bool uploaded,
});

class CourseMaterialBatchUploadDialog extends ConsumerStatefulWidget {
  const CourseMaterialBatchUploadDialog({
    super.key,
    required this.courseId,
    required this.folderId,
    required this.scope,
    required this.onUploaded,
  });

  final String courseId;
  final String folderId;
  final AuthenticatedUiScope scope;
  final VoidCallback onUploaded;

  @override
  ConsumerState<CourseMaterialBatchUploadDialog> createState() =>
      _CourseMaterialBatchUploadDialogState();
}

class _CourseMaterialBatchUploadDialogState
    extends ConsumerState<CourseMaterialBatchUploadDialog> {
  List<_Selection> _files = [];
  bool _selecting = false;
  bool _uploading = false;
  bool _stopRequested = false;
  bool _started = false;
  String? _pickerError;
  String? _activeFile;

  bool get _ownsScope =>
      mounted &&
      ref.read(authenticatedUiScopeProvider) == widget.scope &&
      ref
          .read(authControllerProvider)
          .hasPermission(RolePermission.uploadMaterials);

  Future<void> _selectFiles() async {
    if (!_ownsScope || _selecting || _started) return;
    setState(() {
      _selecting = true;
      _pickerError = null;
    });
    try {
      final files = await openFiles();
      if (!_ownsScope || files.isEmpty) return;
      setState(() {
        _files = files
            .map((file) {
              final candidate =
                  AcademicDraftTextFormat.fromName(file.name)?.mime ??
                  SharedFileUpload.courseFileFormat(file.name)?.mimeType;
              final mime =
                  candidate == 'application/pdf' ||
                      AcademicDraftTextFormat.fromMime(candidate) != null ||
                      AcademicDraftFolderRepository.imageExtensions.containsKey(
                        candidate,
                      )
                  ? candidate
                  : null;
              return (
                file: file,
                id: const Uuid().v4(),
                mime: mime,
                error: mime == null
                    ? t.course_workspace.material_batch_unsupported
                    : null,
                uploaded: false,
              );
            })
            .toList(growable: false);
      });
    } catch (error) {
      if (_ownsScope) {
        setState(() => _pickerError = AppErrorMapper.safeMessage(error));
      }
    } finally {
      if (mounted) setState(() => _selecting = false);
    }
  }

  Future<void> _uploadBatch() async {
    if (!_ownsScope || _uploading || _selecting) return;
    setState(() {
      _started = true;
      _uploading = true;
      _stopRequested = false;
    });
    var changed = false;
    try {
      for (var index = 0; index < _files.length; index++) {
        if (!_ownsScope || _stopRequested) break;
        final item = _files[index];
        if (item.uploaded || item.mime == null) continue;
        setState(() => _activeFile = item.id);
        final error = await _uploadOne(item, item.mime!);
        if (!_ownsScope) break;
        changed = changed || error == null;
        setState(() {
          _files[index] = (
            file: item.file,
            id: item.id,
            mime: item.mime,
            error: error,
            uploaded: error == null,
          );
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _activeFile = null;
          _uploading = false;
        });
      }
      if (changed && _ownsScope) widget.onUploaded();
    }
  }

  /// Reuses the scoped server upload and stable ID for retries. Only one file
  /// is held in memory at a time.
  Future<String?> _uploadOne(_Selection item, String mime) async {
    try {
      final isText = AcademicDraftTextFormat.fromMime(mime) != null;
      final maxBytes = isText
          ? AcademicDraftTextFormat.maxBytes
          : AcademicDraftFolderRepository.maxBufferedUploadBytes;
      final length = await item.file.length();
      if (!_ownsScope) return null;
      if (length < 1 || length > maxBytes) {
        return isText
            ? t.course_workspace.draft_text_size_error
            : mime == 'application/pdf'
            ? t.course_workspace.draft_pdf_size_error
            : t.course_workspace.draft_image_size_error;
      }
      final bytes = await item.file.readAsBytes();
      if (!_ownsScope) return null;
      await ref.read(academicDraftFolderRepositoryProvider).uploadFile((
        courseId: widget.courseId,
        folderId: widget.folderId,
        id: item.id,
        title: String.fromCharCodes(item.file.name.trim().runes.take(120)),
        mime: mime,
        bytes: bytes,
      ));
      return null;
    } catch (error) {
      return _ownsScope ? AppErrorMapper.safeMessage(error) : null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final allowed =
        ref.watch(authenticatedUiScopeProvider) == widget.scope &&
        ref
            .watch(authControllerProvider)
            .hasPermission(RolePermission.uploadMaterials);
    final labels = t.course_workspace;
    final remaining = _files.where(
      (item) => !item.uploaded && item.mime != null,
    );
    return PopScope(
      canPop: !_uploading || !allowed,
      child: HorusDialog(
        title: Text(labels.material_batch_upload),
        content: SizedBox(
          width: 380,
          child: !allowed
              ? Text(t.resource_errors.forbidden)
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!_started)
                      OutlinedButton.icon(
                        onPressed: _selecting ? null : _selectFiles,
                        icon: const Icon(Icons.attach_file),
                        label: Text(labels.material_batch_choose),
                      ),
                    if (_pickerError case final error?)
                      Semantics(liveRegion: true, child: Text(error)),
                    if (_files.isNotEmpty)
                      SizedBox(
                        width: double.infinity,
                        height: 240,
                        child: ListView.builder(
                          primary: false,
                          itemCount: _files.length,
                          itemBuilder: (context, index) {
                            final item = _files[index];
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs,
                              ),
                              title: Text(item.file.name, maxLines: 2),
                              subtitle: Semantics(
                                liveRegion:
                                    item.id == _activeFile ||
                                    item.error != null,
                                child: item.id == _activeFile
                                    ? LinearProgressIndicator(
                                        semanticsLabel: t.academic.upload,
                                      )
                                    : Text(
                                        item.uploaded
                                            ? labels.material_batch_uploaded
                                            : item.error ??
                                                  labels.material_batch_queued,
                                      ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
        ),
        actions: [
          if (allowed && _uploading)
            TextButton(
              onPressed: _stopRequested
                  ? null
                  : () => setState(() => _stopRequested = true),
              child: Text(labels.material_batch_stop),
            ),
          TextButton(
            onPressed: _uploading && allowed
                ? null
                : () => Navigator.of(context).pop(),
            child: Text(t.shared.close),
          ),
          if (allowed)
            FilledButton(
              onPressed: _selecting || _uploading || remaining.isEmpty
                  ? null
                  : _uploadBatch,
              child: Text(
                _started ? labels.material_batch_continue : t.academic.upload,
              ),
            ),
        ],
      ),
    );
  }
}
