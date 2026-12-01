import 'dart:async';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_video_repository.dart';
import 'package:horus/features/academic/domain/academic_draft_text_format.dart';
import 'package:horus/features/academic/presentation/course_file_size_format.dart';
import 'package:horus/features/academic/presentation/providers/academic_draft_video_transfers_provider.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:uuid/uuid.dart';

enum CourseDraftUploadKind { image, video, pdf, text }

class CourseDraftUploadDialog extends ConsumerStatefulWidget {
  const CourseDraftUploadDialog({
    super.key,
    required this.courseId,
    required this.folderId,
    required this.scope,
    this.kind = CourseDraftUploadKind.image,
    this.audienceScoped = false,
    this.replacement,
  });

  final String courseId;
  final String folderId;
  final AuthenticatedUiScope scope;
  final CourseDraftUploadKind kind;
  final bool audienceScoped;
  final ({String id, String title, String mime})? replacement;

  @override
  ConsumerState<CourseDraftUploadDialog> createState() =>
      _CourseDraftUploadDialogState();
}

class _CourseDraftUploadDialogState
    extends ConsumerState<CourseDraftUploadDialog> {
  late String _title = widget.replacement?.title ?? '';
  ({XFile file, String mime})? _picked;
  String? _fileId;
  String? _error;
  bool _busy = false;
  bool _finalizing = false;
  bool _paused = false;
  int? _selectedBytes;
  Completer<void>? _pause;
  DraftVideoCheckpoint? _checkpoint;
  bool _restoring = false;

  bool get _video => widget.kind == CourseDraftUploadKind.video;
  bool get _pdf => widget.kind == CourseDraftUploadKind.pdf;

  bool get _text => widget.kind == CourseDraftUploadKind.text;

  String get _smallFileSizeError => switch (widget.kind) {
    CourseDraftUploadKind.pdf => t.course_workspace.draft_pdf_size_error,
    CourseDraftUploadKind.text => t.course_workspace.draft_text_size_error,
    _ => t.course_workspace.draft_image_size_error,
  };

  AcademicDraftVideoDestination get _destination =>
      (courseId: widget.courseId, folderId: widget.folderId);

  AcademicDraftVideoTransfer? get _transfer => _video
      ? ref.read(academicDraftVideoTransfersProvider)[_destination]
      : null;

  String? get _pendingPreviousFile {
    final transfer = _transfer;
    return transfer == null
        ? _checkpoint?.previousFileId
        : transfer.upload.previousFileId;
  }

  bool get _hasOtherVideo =>
      widget.replacement != null &&
      (_transfer != null || _checkpoint != null) &&
      widget.replacement!.id != _pendingPreviousFile;

  DraftVideoCheckpointScope? get _checkpointScope {
    final (:userId, :context, revision: _) = widget.scope;
    if (userId == null || context == null) return null;
    return (
      owner: userId,
      authority: context,
      courseId: widget.courseId,
      folderId: widget.folderId,
    );
  }

  bool get _ownsScope =>
      mounted &&
      ref.read(authenticatedUiScopeProvider) == widget.scope &&
      ref
          .read(authControllerProvider)
          .hasPermission(RolePermission.uploadMaterials);

  @override
  void initState() {
    super.initState();
    if (_video) {
      _restoring = true;
      unawaited(Future<void>.microtask(_restoreCheckpoint));
    }
  }

  Future<void> _restoreCheckpoint() async {
    final scope = _checkpointScope;
    if (!mounted) return;
    try {
      if (scope == null || !_ownsScope || _transfer != null) return;
      final saved = await ref
          .read(academicDraftVideoRepositoryProvider)
          .pending(scope)
          .timeout(const Duration(seconds: 3));
      if (_ownsScope && _transfer == null) setState(() => _checkpoint = saved);
    } on TimeoutException {
      // A slow device vault must not keep the dialog locked.
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  @override
  void dispose() {
    _pauseVideo();
    super.dispose();
  }

  Future<void> _pick() async {
    if (!_ownsScope || _busy || _restoring || _transfer != null) return;
    setState(() => _busy = true);
    try {
      final file = await openFile();
      if (file == null || !_ownsScope) return;
      final mime = _text
          ? AcademicDraftTextFormat.fromName(file.name)?.mime
          : SharedFileUpload.courseFileFormat(file.name)?.mimeType;
      final length = await file.length();
      if (!_ownsScope || _transfer != null) return;
      setState(() {
        _fileId = null;
        _selectedBytes = length;
        _error = _video
            ? mime != 'video/mp4'
                  ? t.course_workspace.draft_video_format_error
                  : length < 1 || length > AcademicDraftVideoRepository.maxBytes
                  ? t.course_workspace.draft_video_size_error
                  : _checkpoint != null && _checkpoint!.byteCount != length
                  ? t.course_workspace.draft_video_source_changed
                  : null
            : widget.replacement != null && mime != widget.replacement?.mime
            ? t.course_workspace.material_replace_same_format
            : _smallFileError(mime, length);
        _picked = _error == null ? (file: file, mime: mime!) : null;
      });
    } catch (_) {
      if (_ownsScope) {
        setState(() => _error = t.course_workspace.file_action_failed);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _smallFileError(String? mime, int length) {
    if (_pdf && mime != 'application/pdf') {
      return t.course_workspace.draft_pdf_format_error;
    }
    if (_text && mime == null) {
      return t.course_workspace.draft_text_format_error;
    }
    if (!_pdf &&
        !_text &&
        !AcademicDraftFolderRepository.imageExtensions.containsKey(mime)) {
      return t.course_workspace.draft_image_format_error;
    }
    return _validSize(length) ? null : _smallFileSizeError;
  }

  bool _validSize(int size) =>
      size > 0 &&
      size <=
          (_text
              ? AcademicDraftTextFormat.maxBytes
              : AcademicDraftFolderRepository.maxBufferedUploadBytes);

  Future<void> _upload() async {
    if (!_ownsScope || _busy || _restoring) return;
    if (_video) return _uploadVideo();
    final picked = _picked;
    if (picked == null || _title.trim().isEmpty) return;
    final fileId = _fileId ?? const Uuid().v4();
    final title = _title.trim();
    setState(() {
      _fileId = fileId;
      _busy = true;
      _error = null;
    });
    try {
      final length = await picked.file.length();
      if (!_validSize(length)) {
        if (_ownsScope) {
          setState(() => _error = _smallFileSizeError);
        }
        return;
      }
      final bytes = await picked.file.readAsBytes();
      if (!_ownsScope) return;
      final repository = ref.read(academicDraftFolderRepositoryProvider);
      if (widget.replacement case final previous?) {
        final completed = await repository.prepareMaterialReplacement(
          courseId: widget.courseId,
          folderId: widget.folderId,
          previousFileId: previous.id,
          uploadId: fileId,
        );
        if (!_ownsScope) return;
        if (completed) {
          if (mounted) Navigator.of(context).pop(true);
          return;
        }
      }
      await repository.uploadFile((
        courseId: widget.courseId,
        folderId: widget.folderId,
        id: fileId,
        title: title,
        mime: picked.mime,
        bytes: bytes,
      ));
      if (mounted && _ownsScope) Navigator.of(context).pop(true);
    } catch (error) {
      if (_ownsScope) {
        setState(() => _error = AppErrorMapper.safeMessage(error));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  AcademicDraftVideoUpload? _prepareVideo() {
    final owner = widget.scope.userId;
    final size = _selectedBytes;
    final file = _picked?.file;
    final checkpoint = _checkpoint;
    final title = checkpoint?.target.title ?? _title.trim();
    if (owner == null || size == null || file == null || title.isEmpty) {
      return null;
    }
    return AcademicDraftVideoUpload(
      target:
          checkpoint?.target ??
          (
            courseId: widget.courseId,
            folderId: widget.folderId,
            fileId: const Uuid().v4(),
            title: title,
          ),
      file: file,
      byteCount: size,
      owner: owner,
      checkpointScope: _checkpointScope,
      resume: checkpoint,
      previousFileId: checkpoint?.previousFileId ?? widget.replacement?.id,
    );
  }

  Future<void> _uploadVideo() async {
    if (_hasOtherVideo) return;
    final upload = _transfer?.upload ?? _prepareVideo();
    if (upload == null) return;
    final transfers = ref.read(academicDraftVideoTransfersProvider.notifier);
    if (!transfers.begin(widget.scope, upload)) return;
    final pause = Completer<void>();
    setState(() {
      _pause = pause;
      _paused = false;
      _busy = true;
      _error = null;
    });
    var completed = false;
    var invalidSource = false;
    try {
      await ref
          .read(academicDraftVideoRepositoryProvider)
          .upload(
            upload,
            pause: pause,
            ownsScope: () => _ownsScope,
            onProgress: (progress) {
              if (_ownsScope) transfers.reportProgress(upload, progress);
            },
            onFinalizing: () {
              if (_ownsScope) setState(() => _finalizing = true);
            },
          );
      completed = _ownsScope && !_paused;
    } on DraftVideoSourceChanged {
      invalidSource = true;
      if (_ownsScope) {
        setState(() {
          _picked = null;
          _selectedBytes = null;
          _error = t.course_workspace.draft_video_source_changed;
        });
      }
    } catch (error) {
      if (_ownsScope && !_paused) {
        setState(() => _error = AppErrorMapper.safeMessage(error));
      }
    } finally {
      transfers.finish(upload, remove: completed || invalidSource);
      _pause = null;
      if (mounted) {
        setState(() {
          _busy = false;
          _finalizing = false;
        });
      }
    }
    if (mounted && completed && _ownsScope) Navigator.of(context).pop(true);
  }

  Future<void> _discardVideo() async {
    if (!_ownsScope || _busy || _restoring || _hasOtherVideo) return;
    final transfer = _transfer;
    final upload = transfer?.upload;
    final checkpoint = _checkpoint;
    final scope = _checkpointScope;
    if ((transfer?.active ?? false) ||
        (upload == null && (checkpoint == null || scope == null))) {
      return;
    }
    final labels = t.course_workspace;
    final confirmed = await showHorusDialog<bool>(
      context: context,
      builder: (dialogContext) => HorusDialog(
        title: Text(labels.draft_video_discard),
        content: Text(labels.draft_video_discard_confirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(t.shared.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(labels.draft_video_discard),
          ),
        ],
      ),
    );
    if (confirmed != true || !_ownsScope || _busy) return;
    if (!identical(_transfer?.upload, upload) ||
        !identical(_checkpoint, checkpoint)) {
      return;
    }
    final transfers = ref.read(academicDraftVideoTransfersProvider.notifier);
    if (upload != null && !transfers.begin(widget.scope, upload)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    var discarded = false;
    try {
      final repository = ref.read(academicDraftVideoRepositoryProvider);
      if (upload != null) {
        await repository.discard(upload, ownsScope: () => _ownsScope);
      } else {
        await repository.discardPending(
          scope!,
          checkpoint!,
          ownsScope: () => _ownsScope,
        );
      }
      discarded = true;
    } catch (error) {
      if (_ownsScope) {
        setState(() => _error = AppErrorMapper.safeMessage(error));
      }
    } finally {
      if (upload != null) transfers.finish(upload, remove: discarded);
      if (mounted) setState(() => _busy = false);
    }
    if (mounted && discarded && _ownsScope) Navigator.of(context).pop();
  }

  void _pauseVideo() {
    final pause = _pause;
    if (pause == null || pause.isCompleted) return;
    _paused = true;
    pause.complete();
  }

  @override
  Widget build(BuildContext context) {
    final allowed =
        ref.watch(authenticatedUiScopeProvider) == widget.scope &&
        ref
            .watch(authControllerProvider)
            .hasPermission(RolePermission.uploadMaterials);
    ref.listen(authenticatedUiScopeProvider, (_, next) {
      if (next != widget.scope) _pauseVideo();
    });
    ref.listen(
      authControllerProvider.select(
        (value) => value.hasPermission(RolePermission.uploadMaterials),
      ),
      (_, allowed) {
        if (!allowed) _pauseVideo();
      },
    );
    final transfer = allowed && _video
        ? ref.watch(
            academicDraftVideoTransfersProvider.select(
              (transfers) => transfers[_destination],
            ),
          )
        : null;
    final busy = _busy || (transfer?.active ?? false);
    final pending = transfer != null || _checkpoint != null;
    final otherVideo = allowed && _video && _hasOtherVideo;
    final replacement =
        widget.replacement != null ||
        transfer?.upload.previousFileId != null ||
        (_video && _checkpoint?.previousFileId != null);
    return PopScope(
      canPop: !busy || !allowed,
      child: HorusDialog(
        title: Text(
          replacement
              ? t.course_workspace.material_replace_file
              : widget.audienceScoped
              ? t.course_workspace.upload_material
              : switch (widget.kind) {
                  CourseDraftUploadKind.image =>
                    t.course_workspace.upload_draft_image,
                  CourseDraftUploadKind.video =>
                    t.course_workspace.upload_draft_video,
                  CourseDraftUploadKind.pdf =>
                    t.course_workspace.upload_draft_pdf,
                  CourseDraftUploadKind.text =>
                    t.course_workspace.upload_draft_text,
                },
        ),
        content: SizedBox(
          width: 370,
          child: !allowed
              ? Text(t.resource_errors.forbidden)
              : otherVideo
              ? Text(t.course_workspace.material_replace_video_pending)
              : _form(transfer, busy, replacement),
        ),
        actions: [
          if (allowed && _video && _busy && !_finalizing && _pause != null)
            TextButton(
              onPressed: _paused ? null : () => setState(_pauseVideo),
              child: Text(t.course_workspace.draft_video_pause),
            ),
          TextButton(
            onPressed: busy && allowed
                ? null
                : () => Navigator.of(context).pop(),
            child: Text(pending ? t.shared.close : t.shared.cancel),
          ),
          if (allowed && !busy && !_restoring && pending && !otherVideo)
            TextButton(
              onPressed: _discardVideo,
              child: Text(t.course_workspace.draft_video_discard),
            ),
          if (allowed && !otherVideo)
            FilledButton(
              onPressed:
                  busy ||
                      _restoring ||
                      (transfer == null &&
                          (_picked == null ||
                              (_checkpoint == null && _title.trim().isEmpty)))
                  ? null
                  : _upload,
              child: Text(
                pending
                    ? t.course_workspace.draft_video_resume
                    : t.academic.upload,
              ),
            ),
        ],
      ),
    );
  }

  Widget _form(
    AcademicDraftVideoTransfer? transfer,
    bool busy,
    bool replacement,
  ) {
    final upload = transfer?.upload;
    final target = upload?.target ?? _checkpoint?.target;
    final file = upload?.file ?? _picked?.file;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          key: ValueKey(target?.fileId),
          initialValue: target?.title ?? _title,
          maxLength: 120,
          enabled:
              widget.replacement == null &&
              !busy &&
              !_restoring &&
              target == null &&
              _fileId == null,
          onChanged: (value) => setState(() => _title = value),
          decoration: InputDecoration(labelText: t.academic.file_title),
        ),
        if (replacement) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(t.course_workspace.material_replace_help),
        ],
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: busy || _restoring || upload != null ? null : _pick,
          icon: Icon(switch (widget.kind) {
            CourseDraftUploadKind.image => Icons.image_search_outlined,
            CourseDraftUploadKind.video => Icons.video_file_outlined,
            CourseDraftUploadKind.pdf => Icons.picture_as_pdf_outlined,
            CourseDraftUploadKind.text => Icons.description_outlined,
          }),
          label: Text(
            file?.name ??
                switch (widget.kind) {
                  CourseDraftUploadKind.image =>
                    t.course_workspace.choose_draft_image,
                  CourseDraftUploadKind.video =>
                    _checkpoint == null
                        ? t.course_workspace.choose_draft_video
                        : t.course_workspace.draft_video_reselect,
                  CourseDraftUploadKind.pdf =>
                    t.course_workspace.choose_draft_pdf,
                  CourseDraftUploadKind.text =>
                    t.course_workspace.choose_draft_text,
                },
          ),
        ),
        if (_video && file != null)
          if (formatCourseFileSize(upload?.byteCount ?? _selectedBytes)
              case final size?)
            Text(size),
        if (_finalizing) Text(t.course_workspace.draft_video_verifying),
        if (busy || transfer?.progress != null)
          LinearProgressIndicator(
            value: _finalizing ? null : transfer?.progress,
          ),
        if (_error case final error?)
          Semantics(liveRegion: true, child: Text(error)),
      ],
    );
  }
}
