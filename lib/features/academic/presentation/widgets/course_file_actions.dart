import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/academic/data/repositories/course_file_repository.dart';
import 'package:url_launcher/url_launcher.dart';

class CourseFileActions extends ConsumerStatefulWidget {
  const CourseFileActions({
    super.key,
    required this.courseId,
    required this.fileId,
  });

  final String courseId;
  final String fileId;

  @override
  ConsumerState<CourseFileActions> createState() => _CourseFileActionsState();
}

class _CourseFileActionsState extends ConsumerState<CourseFileActions> {
  bool _busy = false;

  Future<void> _access(bool download) async {
    if (_busy) return;
    final userId = ref.read(authControllerProvider).user?.id;
    if (userId == null) return;
    setState(() => _busy = true);
    try {
      final url = await ref
          .read(courseFileRepositoryProvider)
          .accessUrl(
            courseId: widget.courseId,
            fileId: widget.fileId,
            download: download,
          );
      if (!mounted || ref.read(authControllerProvider).user?.id != userId) {
        return;
      }
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        throw StateError(t.ui.course_file_actions.file_launcher_unavailable);
      }
    } catch (_) {
      if (mounted && ref.read(authControllerProvider).user?.id == userId) {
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
