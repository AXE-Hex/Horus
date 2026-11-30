import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';
import 'package:horus/features/academic/data/repositories/course_file_repository.dart';
import 'package:horus/shared/utils/video_playback_environment.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';

typedef _CourseVideoQuery = ({
  String courseId,
  String fileId,
  AuthenticatedUiScope scope,
  bool isDraft,
  bool isAudienceScoped,
});

final _courseVideoUrlProvider = FutureProvider.autoDispose
    .family<Uri?, _CourseVideoQuery>((ref, query) {
      if (ref.watch(authenticatedUiScopeProvider) != query.scope ||
          !ref.watch(authControllerProvider).isReady) {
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
          .videoPreviewUrl(courseId: query.courseId, fileId: query.fileId);
    }, retry: (attempt, error) => null);

final courseVideoControllerFactoryProvider =
    Provider<VideoPlayerController Function(Uri)>(
      (ref) => (url) {
        ensureVideoPlaybackEnvironment();
        return VideoPlayerController.networkUrl(url);
      },
    );

class CourseVideoPreview extends ConsumerWidget {
  const CourseVideoPreview({
    super.key,
    required this.courseId,
    required this.fileId,
    required this.scope,
    required this.title,
    this.isDraft = false,
    this.isAudienceScoped = false,
  });

  final String courseId;
  final String fileId;
  final AuthenticatedUiScope scope;
  final bool isDraft;
  final bool isAudienceScoped;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authorized =
        ref.watch(authenticatedUiScopeProvider) == scope &&
        ref.watch(authControllerProvider).isReady &&
        (!isDraft ||
            ref
                .watch(authControllerProvider)
                .hasPermission(RolePermission.uploadMaterials));
    Widget unavailable() => _previewDialog(
      context,
      authorized ? title : t.course_workspace.preview_video,
      Center(child: Text(t.resource_errors.course_file_unavailable)),
    );
    if (!authorized) return unavailable();

    final preview = _courseVideoUrlProvider((
      courseId: courseId,
      fileId: fileId,
      scope: scope,
      isDraft: isDraft,
      isAudienceScoped: isAudienceScoped,
    ));
    void retry() => ref.invalidate(preview);
    return ref
        .watch(preview)
        .when(
          skipLoadingOnRefresh: false,
          loading: () =>
              _previewDialog(context, title, const HorusLoadingState()),
          error: (error, _) =>
              error is AppException &&
                  (error.kind == AppErrorKind.forbidden ||
                      error.kind == AppErrorKind.unauthorized)
              ? unavailable()
              : _previewDialog(
                  context,
                  title,
                  HorusErrorState(
                    message: t.course_workspace.file_action_failed,
                    onRetry: retry,
                  ),
                ),
          data: (uri) => uri == null
              ? unavailable()
              : _CourseVideoPlayer(
                  key: ValueKey(uri),
                  uri: uri,
                  title: title,
                  createController: ref.watch(
                    courseVideoControllerFactoryProvider,
                  ),
                  onRetry: retry,
                ),
        );
  }
}

class _CourseVideoPlayer extends StatefulWidget {
  const _CourseVideoPlayer({
    super.key,
    required this.uri,
    required this.title,
    required this.createController,
    required this.onRetry,
  });

  final Uri uri;
  final String title;
  final VideoPlayerController Function(Uri) createController;
  final VoidCallback onRetry;

  @override
  State<_CourseVideoPlayer> createState() => _CourseVideoPlayerState();
}

class _CourseVideoPlayerState extends State<_CourseVideoPlayer>
    with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  String? _failure;
  bool _fullscreen = false;
  double _unmutedVolume = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_initialize());
  }

  Future<void> _initialize() async {
    try {
      final controller = widget.createController(widget.uri);
      _controller = controller;
      await controller.initialize().timeout(const Duration(seconds: 15));
      if (mounted) setState(() {});
    } on UnsupportedError {
      _fail(t.messaging.media.playback_unsupported);
    } on TimeoutException {
      _fail(t.messaging.media.playback_timeout);
    } catch (_) {
      _fail(t.messaging.media.playback_error);
    }
  }

  void _fail(String message) {
    final controller = _controller;
    _controller = null;
    if (controller != null) unawaited(controller.dispose());
    if (mounted) setState(() => _failure = message);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) return;
    final controller = _controller;
    if (controller != null && controller.value.isPlaying) {
      unawaited(_control(controller.pause()));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final controller = _controller;
    _controller = null;
    if (controller != null) unawaited(controller.dispose());
    super.dispose();
  }

  Future<void> _control(Future<void> operation) async {
    try {
      await operation;
    } catch (_) {
      if (mounted) _fail(t.messaging.media.playback_error);
    }
  }

  void _toggleFullscreen() => setState(() => _fullscreen = !_fullscreen);

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final content = _failure != null
        ? _error(_failure!)
        : controller == null
        ? const HorusLoadingState()
        : ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (value.hasError) {
                return _error(t.messaging.media.playback_error);
              }
              if (!value.isInitialized) return const HorusLoadingState();
              return _player(controller, value);
            },
          );
    if (!_fullscreen) return _previewDialog(context, widget.title, content);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _toggleFullscreen();
      },
      child: Dialog.fullscreen(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      tooltip: t.course_workspace.video_exit_fullscreen,
                      onPressed: _toggleFullscreen,
                      icon: const Icon(Icons.fullscreen_exit),
                    ),
                  ],
                ),
                Expanded(child: content),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _error(String message) =>
      HorusErrorState(message: message, onRetry: widget.onRetry);

  Widget _player(VideoPlayerController controller, VideoPlayerValue value) =>
      Column(
        children: [
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: value.aspectRatio,
                child: Stack(
                  alignment: Alignment.center,
                  fit: StackFit.expand,
                  children: [
                    VideoPlayer(controller),
                    if (value.isBuffering)
                      Center(
                        child: CircularProgressIndicator(
                          semanticsLabel: t.messaging.media.buffering,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          _position(controller, value),
          _controls(controller, value),
        ],
      );

  Widget _position(VideoPlayerController controller, VideoPlayerValue value) {
    final total = value.duration.inMilliseconds;
    final position = value.position.inMilliseconds.clamp(0, total);
    return LayoutBuilder(
      builder: (context, constraints) {
        final slider = Semantics(
          label: t.messaging.media.seek,
          child: Slider(
            max: total > 0 ? total.toDouble() : 1,
            value: position.toDouble(),
            semanticFormatterCallback: (ms) =>
                _time(Duration(milliseconds: ms.round())),
            onChanged: total == 0
                ? null
                : (ms) => unawaited(
                    _control(
                      controller.seekTo(Duration(milliseconds: ms.round())),
                    ),
                  ),
          ),
        );
        final elapsed = Text(_time(value.position));
        final duration = Text(_time(value.duration));
        if (constraints.maxWidth < 270 ||
            MediaQuery.textScalerOf(context).scale(14) > 18) {
          return Column(
            children: [
              slider,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(child: elapsed),
                  Flexible(child: duration),
                ],
              ),
            ],
          );
        }
        return Row(
          children: [
            elapsed,
            Expanded(child: slider),
            duration,
          ],
        );
      },
    );
  }

  Widget _controls(
    VideoPlayerController controller,
    VideoPlayerValue value,
  ) => Wrap(
    alignment: WrapAlignment.center,
    children: [
      IconButton(
        tooltip: value.isPlaying
            ? t.messaging.media.pause
            : t.messaging.media.play,
        onPressed: () => unawaited(
          _control(value.isPlaying ? controller.pause() : controller.play()),
        ),
        icon: Icon(value.isPlaying ? Icons.pause : Icons.play_arrow),
      ),
      IconButton(
        tooltip: value.volume > 0
            ? t.messaging.media.mute
            : t.messaging.media.unmute,
        onPressed: () {
          if (value.volume > 0) _unmutedVolume = value.volume;
          unawaited(
            _control(
              controller.setVolume(value.volume > 0 ? 0 : _unmutedVolume),
            ),
          );
        },
        icon: Icon(value.volume > 0 ? Icons.volume_up : Icons.volume_off),
      ),
      PopupMenuButton<double>(
        tooltip: t.course_workspace.video_volume,
        initialValue: value.volume,
        onSelected: (volume) =>
            unawaited(_control(controller.setVolume(volume))),
        icon: const Icon(Icons.tune),
        itemBuilder: (_) => [
          for (final volume in [0.0, .25, .5, .75, 1.0])
            PopupMenuItem(
              value: volume,
              child: Text(
                NumberFormat.percentPattern(
                  LocaleSettings.currentLocale.languageCode,
                ).format(volume),
              ),
            ),
        ],
      ),
      PopupMenuButton<double>(
        tooltip: t.messaging.workspace.playback_speed,
        initialValue: value.playbackSpeed,
        onSelected: (speed) =>
            unawaited(_control(controller.setPlaybackSpeed(speed))),
        icon: const Icon(Icons.speed),
        itemBuilder: (_) => [
          for (final speed in [.5, 1.0, 1.5, 2.0])
            PopupMenuItem(
              value: speed,
              child: Text(
                '${NumberFormat.decimalPattern(LocaleSettings.currentLocale.languageCode).format(speed)}×',
              ),
            ),
        ],
      ),
      if (!_fullscreen)
        IconButton(
          tooltip: t.messaging.media.fullscreen,
          onPressed: _toggleFullscreen,
          icon: const Icon(Icons.fullscreen),
        ),
    ],
  );

  String _time(Duration duration) {
    final minute = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final second = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return duration.inHours == 0
        ? '$minute:$second'
        : '${duration.inHours}:$minute:$second';
  }
}

Widget _previewDialog(BuildContext context, String title, Widget content) {
  final size = MediaQuery.sizeOf(context);
  final contentHeight = math.min(size.height * .52, size.width * .38 + 135);
  return HorusDialog(
    title: Text(title),
    content: SizedBox(width: 680, height: contentHeight, child: content),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(t.shared.close),
      ),
    ],
  );
}
