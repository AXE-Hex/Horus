import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/academic/data/repositories/course_file_repository.dart';
import 'package:url_launcher/url_launcher.dart';

class CourseFileActions extends ConsumerStatefulWidget {
  const CourseFileActions({
    super.key,
    required this.courseId,
    required this.fileId,
    this.resolveAccess,
    this.onRename,
    this.onArchive,
    this.onMove,
    this.onCopy,
    this.onReplace,
    this.onVersionHistory,
    this.onDelete,
  });

  final String courseId;
  final String fileId;
  final Future<Uri> Function(bool download)? resolveAccess;
  final VoidCallback? onRename;
  final VoidCallback? onArchive;
  final VoidCallback? onMove;
  final VoidCallback? onCopy;
  final VoidCallback? onReplace;
  final VoidCallback? onVersionHistory;
  final VoidCallback? onDelete;

  @override
  ConsumerState<CourseFileActions> createState() => _CourseFileActionsState();
}

class _CourseFileActionsState extends ConsumerState<CourseFileActions> {
  bool _busy = false;

  Future<void> _access(bool download) async {
    if (_busy) return;
    final resolver = widget.resolveAccess;
    bool hasSession() {
      final auth = ref.read(authControllerProvider);
      return resolver == null ? auth.user != null : auth.isReady;
    }

    if (!hasSession()) return;
    final scope = ref.read(authenticatedUiScopeProvider);
    final fileId = widget.fileId;
    final courseId = widget.courseId;
    bool current() =>
        mounted &&
        hasSession() &&
        ref.read(authenticatedUiScopeProvider) == scope &&
        widget.fileId == fileId &&
        widget.courseId == courseId;
    setState(() => _busy = true);
    try {
      final url =
          await (resolver?.call(download) ??
              ref
                  .read(courseFileRepositoryProvider)
                  .accessUrl(
                    courseId: courseId,
                    fileId: fileId,
                    download: download,
                  ));
      if (!current()) return;
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        throw StateError(t.ui.course_file_actions.file_launcher_unavailable);
      }
    } catch (_) {
      if (mounted && current()) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.course_workspace.file_action_failed)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => _busy
      ? const SizedBox.square(
          dimension: kMinInteractiveDimension,
          child: Center(child: CircularProgressIndicator()),
        )
      : PopupMenuButton<bool>(
          tooltip: t.course_workspace.open_material,
          icon: const Icon(Icons.more_vert),
          onSelected: _access,
          itemBuilder: (_) => [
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
            if (widget.onReplace != null)
              PopupMenuItem(
                onTap: widget.onReplace,
                child: Text(t.course_workspace.material_replace_file),
              ),
            if (widget.onArchive != null)
              PopupMenuItem(
                onTap: widget.onArchive,
                child: Text(t.course_workspace.draft_archive),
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
            PopupMenuItem(
              value: false,
              child: Text(t.course_workspace.open_material),
            ),
            PopupMenuItem(
              value: true,
              child: Text(t.course_workspace.download_material),
            ),
          ],
        );
}
