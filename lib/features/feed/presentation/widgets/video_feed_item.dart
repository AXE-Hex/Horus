import 'package:horus/core/theme/app_spacing.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:video_player/video_player.dart';

class VideoFeedItem extends StatefulWidget {
  final String videoUrl;
  final bool autoPlay;
  final bool looping;
  final bool active;

  const VideoFeedItem({
    super.key,
    required this.videoUrl,
    this.autoPlay = false,
    this.looping = false,
    this.active = true,
  });

  @override
  State<VideoFeedItem> createState() => _VideoFeedItemState();
}

class _VideoFeedItemState extends State<VideoFeedItem>
    with WidgetsBindingObserver {
  VideoPlayerController? _player;
  ChewieController? _controls;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializePlayer();
  }

  @override
  void didUpdateWidget(covariant VideoFeedItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl) {
      _releasePlayer();
      _failed = false;
      _initializePlayer();
    } else if (!widget.active) {
      _player?.pause();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _player?.pause();
  }

  Future<void> _initializePlayer() async {
    VideoPlayerController? player;
    try {
      player = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      _player = player;
      await player.initialize();
      if (!mounted || !identical(player, _player)) return;
      final primary = Theme.of(context).colorScheme.primary;
      _controls = ChewieController(
        videoPlayerController: player,
        autoPlay:
            widget.autoPlay &&
            widget.active &&
            (WidgetsBinding.instance.lifecycleState == null ||
                WidgetsBinding.instance.lifecycleState ==
                    AppLifecycleState.resumed),
        looping: widget.looping,
        aspectRatio: player.value.aspectRatio > 0
            ? player.value.aspectRatio
            : 16 / 9,
        showControls: true,
        allowMuting: true,
        allowFullScreen: true,
        materialProgressColors: ChewieProgressColors(
          playedColor: primary,
          handleColor: primary,
          backgroundColor: AppColors.neutral500.withValues(alpha: .2),
          bufferedColor: AppColors.white.withValues(alpha: .24),
        ),
        errorBuilder: (_, _) => _error(),
      );
      setState(() {});
    } catch (_) {
      if (mounted && identical(player, _player)) setState(() => _failed = true);
    }
  }

  void _releasePlayer() {
    _controls?.dispose();
    _controls = null;
    final player = _player;
    _player = null;
    player?.dispose();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _releasePlayer();
    super.dispose();
  }

  Widget _error() => Center(
    child: Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(t.feed.mediaUnavailable, textAlign: TextAlign.center),
            TextButton.icon(
              onPressed: () {
                _releasePlayer();
                setState(() => _failed = false);
                _initializePlayer();
              },
              icon: const Icon(Icons.refresh),
              label: Text(t.shared.retry),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (_failed) return _error();
    final controls = _controls;
    if (controls == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Center(
      child: AspectRatio(
        aspectRatio: controls.aspectRatio ?? 16 / 9,
        child: Chewie(controller: controls),
      ),
    );
  }
}
