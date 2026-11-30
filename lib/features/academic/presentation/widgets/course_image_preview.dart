import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';
import 'package:horus/features/academic/data/repositories/course_file_repository.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

typedef _PreviewQuery = ({
  String courseId,
  String fileId,
  AuthenticatedUiScope scope,
  bool isDraft,
  bool isAudienceScoped,
});

final _courseImageUrlProvider = FutureProvider.autoDispose
    .family<Uri?, _PreviewQuery>((ref, query) {
      final scope = ref.watch(authenticatedUiScopeProvider);
      if (scope != query.scope || !ref.watch(authControllerProvider).isReady) {
        return null;
      }
      if (query.isAudienceScoped) {
        return ref
            .watch(academicDraftFolderRepositoryProvider)
            .materialAccessUrl(query.fileId);
      }
      if (query.isDraft) {
        if (!ref
            .watch(authControllerProvider)
            .hasPermission(RolePermission.uploadMaterials)) {
          return null;
        }
        return ref
            .watch(academicDraftFolderRepositoryProvider)
            .previewUrl(query.fileId);
      }
      return ref
          .watch(courseFileRepositoryProvider)
          .imagePreviewUrl(courseId: query.courseId, fileId: query.fileId);
    }, retry: (attempt, error) => null);

class CourseImagePreview extends ConsumerWidget {
  const CourseImagePreview({
    super.key,
    required this.courseId,
    required this.fileId,
    required this.title,
    required this.scope,
    this.isDraft = false,
    this.isAudienceScoped = false,
  });

  final String courseId;
  final String fileId;
  final String title;
  final AuthenticatedUiScope scope;
  final bool isDraft;
  final bool isAudienceScoped;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authorized =
        ref.watch(authenticatedUiScopeProvider) == scope &&
        ref.watch(authControllerProvider).isReady;
    final query = (
      courseId: courseId,
      fileId: fileId,
      scope: scope,
      isDraft: isDraft,
      isAudienceScoped: isAudienceScoped,
    );
    final preview = _courseImageUrlProvider(query);
    void retry() => ref.invalidate(preview);
    Widget unavailable() =>
        Center(child: Text(t.resource_errors.course_file_unavailable));
    Widget failed() => HorusErrorState(
      message: t.course_workspace.file_action_failed,
      onRetry: retry,
    );
    return HorusDialog(
      title: Text(authorized ? title : t.course_workspace.preview_image),
      content: SizedBox(
        width: 680,
        height: MediaQuery.sizeOf(context).height * .48,
        child: authorized
            ? ref
                  .watch(preview)
                  .when(
                    skipLoadingOnRefresh: false,
                    loading: () => const HorusLoadingState(),
                    error: (error, _) =>
                        error is AppException &&
                            error.kind == AppErrorKind.forbidden
                        ? unavailable()
                        : failed(),
                    data: (uri) => uri == null
                        ? unavailable()
                        : _ProtectedCourseImage(
                            key: ValueKey(uri),
                            uri: uri,
                            label: title,
                            onError: failed,
                          ),
                  )
            : unavailable(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.shared.close),
        ),
      ],
    );
  }
}

class _ProtectedCourseImage extends StatefulWidget {
  const _ProtectedCourseImage({
    super.key,
    required this.uri,
    required this.label,
    required this.onError,
  });

  final Uri uri;
  final String label;
  final Widget Function() onError;

  @override
  State<_ProtectedCourseImage> createState() => _ProtectedCourseImageState();
}

class _ProtectedCourseImageState extends State<_ProtectedCourseImage> {
  late final _image = ResizeImage(
    NetworkImage(widget.uri.toString()),
    width: 1600,
    allowUpscaling: false,
  );

  @override
  void dispose() {
    unawaited(_image.evict());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Image(
    image: _image,
    fit: BoxFit.contain,
    semanticLabel: widget.label,
    frameBuilder: (_, child, frame, synchronous) => synchronous || frame != null
        ? InteractiveViewer(maxScale: 4, child: child)
        : const HorusLoadingState(),
    errorBuilder: (_, _, _) => widget.onError(),
  );
}
