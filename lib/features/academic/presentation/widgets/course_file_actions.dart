import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/academic/data/repositories/course_file_repository.dart';
import 'package:horus/features/academic/presentation/widgets/course_image_preview.dart';
import 'package:horus/features/academic/presentation/widgets/course_video_preview.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:url_launcher/url_launcher.dart';

enum _CourseFileAction { preview, open, download }

class CourseFileActions extends ConsumerStatefulWidget {
  const CourseFileActions({
    super.key,
    required this.courseId,
    required this.fileId,
    this.resolveAccess,
    this.onDetails,
    this.onRename,
    this.onArchive,
    this.onMove,
    this.onCopy,
    this.onReplace,
    this.onVersionHistory,
    this.onDelete,
    this.fileType,
    this.title,
  });

  final String courseId;
  final String fileId;
  final Future<Uri> Function(bool download)? resolveAccess;
  final VoidCallback? onDetails;
  final VoidCallback? onRename;
  final VoidCallback? onArchive;
  final VoidCallback? onMove;
  final VoidCallback? onCopy;
  final VoidCallback? onReplace;
  final VoidCallback? onVersionHistory;
  final VoidCallback? onDelete;
  final SharedFileType? fileType;
  final String? title;

  @override
  ConsumerState<CourseFileActions> createState() => _CourseFileActionsState();
}

class _CourseFileActionsState extends ConsumerState<CourseFileActions> {
  bool _busy = false;

  Future<void> _access(_CourseFileAction action) async {
    if (_busy) return;
    if (!ref.read(authControllerProvider).isReady) return;
    final scope = ref.read(authenticatedUiScopeProvider);
    final courseId = widget.courseId;
    final fileId = widget.fileId;
    if (action == _CourseFileAction.preview) {
      final video = widget.fileType == SharedFileType.video;
      await showHorusDialog<void>(
        context: context,
        builder: (_) => video
            ? CourseVideoPreview(
                courseId: courseId,
                fileId: fileId,
                title: widget.title ?? t.course_workspace.preview_video,
                scope: scope,
              )
            : CourseImagePreview(
                courseId: courseId,
                fileId: fileId,
                title: widget.title ?? t.course_workspace.preview_image,
                scope: scope,
              ),
      );
      return;
    }
    bool ownsAction() =>
        mounted &&
        ref.read(authControllerProvider).isReady &&
        ref.read(authenticatedUiScopeProvider) == scope &&
        widget.courseId == courseId &&
        widget.fileId == fileId;
    setState(() => _busy = true);
    try {
      final download = action == _CourseFileAction.download;
      final url =
          await (widget.resolveAccess?.call(download) ??
              ref
                  .read(courseFileRepositoryProvider)
                  .accessUrl(
                    courseId: courseId,
                    fileId: fileId,
                    download: download,
                  ));
      if (!ownsAction()) {
        return;
      }
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        throw StateError(t.ui.course_file_actions.file_launcher_unavailable);
      }
    } catch (_) {
      if (mounted && ownsAction()) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.course_workspace.file_action_failed)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Keep revision history alive while an external file action is pending.
    ref.watch(authenticatedUiScopeProvider);
    final ready = ref.watch(
      authControllerProvider.select((actor) => actor.isReady),
    );
    return _busy
        ? const SizedBox.square(
            dimension: kMinInteractiveDimension,
            child: Center(child: CircularProgressIndicator()),
          )
        : PopupMenuButton<_CourseFileAction>(
            enabled: ready,
            tooltip: t.course_workspace.open_material,
            icon: const Icon(Icons.more_vert),
            onSelected: _access,
            itemBuilder: (_) => [
              if (widget.onDetails != null)
                PopupMenuItem(
                  onTap: widget.onDetails,
                  child: Text(t.course_workspace.material_file_details),
                ),
              if (widget.onRename != null)
                PopupMenuItem(
                  onTap: widget.onRename,
                  child: Text(t.course_workspace.rename_draft),
                ),
              if (widget.onMove != null)
                PopupMenuItem(
                  onTap: widget.onMove,
                  child: Text(t.course_workspace.draft_move),
                ),
              if (widget.onCopy != null)
                PopupMenuItem(
                  onTap: widget.onCopy,
                  child: Text(t.course_workspace.draft_copy),
                ),
              if (widget.onArchive != null)
                PopupMenuItem(
                  onTap: widget.onArchive,
                  child: Text(t.course_workspace.draft_archive),
                ),
              if (widget.onReplace != null)
                PopupMenuItem(
                  onTap: widget.onReplace,
                  child: Text(t.course_workspace.material_replace_file),
                ),
              if (widget.onVersionHistory != null)
                PopupMenuItem(
                  onTap: widget.onVersionHistory,
                  child: Text(t.course_workspace.material_version_history),
                ),
              if (widget.onDelete != null)
                PopupMenuItem(
                  onTap: widget.onDelete,
                  child: Text(t.shared.delete),
                ),
              if (widget.fileType == SharedFileType.image)
                PopupMenuItem(
                  value: _CourseFileAction.preview,
                  child: Text(t.course_workspace.preview_image),
                ),
              if (widget.fileType == SharedFileType.video)
                PopupMenuItem(
                  value: _CourseFileAction.preview,
                  child: Text(t.course_workspace.preview_video),
                ),
              PopupMenuItem(
                value: _CourseFileAction.open,
                child: Text(t.course_workspace.open_material),
              ),
              PopupMenuItem(
                value: _CourseFileAction.download,
                child: Text(t.course_workspace.download_material),
              ),
            ],
          );
  }
}
