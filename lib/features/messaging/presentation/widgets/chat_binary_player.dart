import 'package:horus/core/theme/app_spacing.dart';
import 'chat_video_poster.dart';
import '../providers/chat_playback_provider.dart';
import 'chat_playback_controls.dart';
import 'chat_media_presentation.dart';
import 'dart:async';
import 'dart:math' as math;
import 'package:horus/core/platform/app_lifecycle_subscription.dart';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:video_player/video_player.dart';
import '../../data/services/chat_local_media_file.dart';
import 'platform/chat_video_controller.dart';

class ChatBinaryPlayer extends ConsumerStatefulWidget {
  const ChatBinaryPlayer({
    super.key,
    required this.bytes,
    required this.mimeType,
    required this.owner,
    this.autoInitialize = false,
    this.autoPlay = true,
    this.poster = false,
    this.onOpen,
    this.posterHeight,
    this.active = true,
    this.compactAudio = false,
    this.avatar,
    this.footer,
    this.knownDuration = Duration.zero,
    this.foreground,
    this.trailingActionSpace = 0,
    this.onReload,
    this.timestamp,
  });
  final Uint8List bytes;
  final String mimeType;
  final String owner;
  final bool autoInitialize;
  final bool autoPlay;
  final bool poster;
  final VoidCallback? onOpen;
  final double? posterHeight;
  final bool compactAudio;
  final Widget? avatar, footer;
  final Duration knownDuration;
  final Color? foreground;
  final double trailingActionSpace;
  final VoidCallback? onReload;
  final Widget? timestamp;
  final bool active;
  @override
  ConsumerState<ChatBinaryPlayer> createState() => _ChatBinaryPlayerState();
}

class _ChatBinaryPlayerState extends ConsumerState<ChatBinaryPlayer> {
  AppLifecycleSubscription? _lifecycle;
  @override
  void initState() {
    super.initState();
    _waveform = widget.compactAudio ? chatPcmWaveform(widget.bytes) : const [];
    _lifecycle = AppLifecycleSubscription((state) {
      if (state != AppLifecycleState.resumed) unawaited(_player?.pause());
    });
    if (widget.autoInitialize) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_load());
      });
    }
  }

  @override
  void didUpdateWidget(covariant ChatBinaryPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.active) unawaited(_player?.pause());
    if (widget.active &&
        widget.autoInitialize &&
        !oldWidget.autoInitialize &&
        _player == null) {
      unawaited(_load());
    }
  }

  List<double> _waveform = const [];
  VideoPlayerController? _player;
  ChatLocalMediaHandle? _handle;
  bool _failed = false;
  bool _loading = false;
  int _epoch = 0;
  Timer? _bufferTimer;
  ChatPlaybackSession? _session;
  String? _errorLabel;
  bool _fullscreen = false;
  DialogRoute<void>? _fullscreenRoute;
  NavigatorState? _fullscreenNavigator;
  bool get _authorized {
    final actor = ref.read(authControllerProvider);
    return actor.isReady &&
        actor.user?.id == widget.owner &&
        actor.hasPermission(RolePermission.accessMessaging);
  }

  Future<void> _load({bool play = false}) async {
    if (!_authorized || _loading || _player != null) return;
    final epoch = ++_epoch;
    setState(() {
      _loading = true;
      _failed = false;
      _errorLabel = null;
    });
    ChatLocalMediaHandle? handle;
    VideoPlayerController? player;
    try {
      handle = await createChatLocalMedia(
        widget.bytes,
        widget.mimeType,
        widget.owner,
      );
      if (!mounted || epoch != _epoch || !_authorized) {
        await handle.release();
        return;
      }
      player = ref.read(chatVideoControllerFactoryProvider)(handle.file.path);
      await player.initialize().timeout(const Duration(seconds: 12));
      if (!mounted || epoch != _epoch || !_authorized) {
        await _disposePlayer(player, handle);
        return;
      }
      _handle = handle;
      _player = player;
      _session = ref.read(chatPlaybackSessionProvider);
      player.addListener(_updated);
      setState(() => _loading = false);
      if ((widget.autoPlay || play) && widget.active) await _play();
    } catch (error) {
      _session?.forget(this);
      await _disposePlayer(player, handle);
      if (mounted && epoch == _epoch) {
        _player = null;
        _handle = null;
        setState(() {
          _loading = false;
          _failed = true;
          _errorLabel = error is TimeoutException
              ? t.messaging.media.playback_timeout
              : error is UnimplementedError || error is UnsupportedError
              ? t.messaging.media.playback_unsupported
              : t.messaging.media.playback_error;
        });
      }
    }
  }

  Future<void> _disposePlayer(
    VideoPlayerController? player,
    ChatLocalMediaHandle? handle,
  ) async {
    player?.removeListener(_updated);
    try {
      await player?.dispose().timeout(const Duration(seconds: 3));
    } catch (_) {
      /* Bounded cleanup; a missing native implementation must not hang retry/logout. */
    } finally {
      await handle?.release();
    }
  }

  Future<void> _play() async {
    final player = _player;
    if (player == null || !_authorized || !widget.active) return;
    _session = ref.read(chatPlaybackSessionProvider);
    if (await _session!.activate(
      this,
      () => identical(_player, player) ? player.pause() : Future<void>.value(),
    )) {
      if (mounted && _authorized && identical(player, _player)) {
        await player.play();
      }
    }
  }

  void _updated() {
    final player = _player;
    if (!mounted || player == null) return;
    if (player.value.hasError) {
      setState(() {
        _failed = true;
        _errorLabel = t.messaging.media.playback_error;
      });
      unawaited(_release());
      return;
    }
    if (player.value.isBuffering && player.value.isPlaying) {
      _bufferTimer ??= Timer(const Duration(seconds: 15), () {
        if (mounted && _player?.value.isBuffering == true) {
          setState(() {
            _failed = true;
            _errorLabel = t.messaging.media.playback_timeout;
          });
          unawaited(_release());
        }
      });
    } else {
      _bufferTimer?.cancel();
      _bufferTimer = null;
    }
    setState(() {});
  }

  Future<void> _release() async {
    ++_epoch;
    _bufferTimer?.cancel();
    _bufferTimer = null;
    _session?.forget(this);
    final player = _player;
    final handle = _handle;
    _player = null;
    _handle = null;
    await _disposePlayer(player, handle);
  }

  Future<void> _retry() async {
    await _release();
    if (!mounted || !_authorized) return;
    if (widget.onReload != null) {
      widget.onReload!();
      return;
    }
    await _load(play: !widget.poster);
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    final route = _fullscreenRoute;
    final navigator = _fullscreenNavigator;
    if (route != null && navigator != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (route.isActive) navigator.removeRoute(route);
      });
    }
    unawaited(_release());
    super.dispose();
  }

  Future<void> _showFullscreen() async {
    final player = _player;
    if (player == null || !_authorized) return;
    setState(() => _fullscreen = true);
    try {
      final navigator = Navigator.of(context, rootNavigator: true);
      _fullscreenNavigator = navigator;
      final route = DialogRoute<void>(
        context: context,
        useSafeArea: false,
        builder: (context) => Dialog.fullscreen(
          child: ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: player,
            builder: (context, value, _) => Scaffold(
              appBar: AppBar(
                leading: CloseButton(onPressed: () => Navigator.pop(context)),
              ),
              body: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: value.aspectRatio > 0
                            ? value.aspectRatio
                            : 16 / 9,
                        child: VideoPlayer(player),
                      ),
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: ChatPlaybackControls(
                      player: player,
                      onPlay: () => unawaited(_toggleAudio()),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      _fullscreenRoute = route;
      await navigator.push(route);
    } finally {
      _fullscreenRoute = null;
      _fullscreenNavigator = null;
      if (mounted) setState(() => _fullscreen = false);
    }
  }

  Future<void> _toggleAudio() async {
    final player = _player;
    if (player == null) {
      await _load(play: true);
      return;
    }
    if (player.value.isPlaying) {
      await player.pause();
      return;
    }
    if (player.value.duration > Duration.zero &&
        player.value.position >= player.value.duration) {
      await player.seekTo(Duration.zero);
    }
    await _play();
  }

  Widget _compactAudio(BuildContext context) {
    final player = _player;
    final labels = t.messaging.media;
    final ink = widget.foreground ?? Theme.of(context).colorScheme.onSurface;
    final duration = player?.value.duration ?? widget.knownDuration;
    final total = duration.inMilliseconds;
    final position = (player?.value.position.inMilliseconds ?? 0).clamp(
      0,
      total,
    );
    String clock(int ms) =>
        '${ms ~/ 60000}:${(ms ~/ 1000 % 60).toString().padLeft(2, '0')}';
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 340),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (widget.avatar != null) widget.avatar!,
                IconButton(
                  style: IconButton.styleFrom(foregroundColor: ink),
                  tooltip: _failed
                      ? t.shared.retry
                      : player?.value.isPlaying == true
                      ? labels.pause
                      : labels.play,
                  onPressed: _loading ? null : _toggleAudio,
                  icon: _loading
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          _failed
                              ? Icons.refresh
                              : player?.value.isPlaying == true
                              ? Icons.pause
                              : Icons.play_arrow,
                        ),
                ),
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: Center(
                            child: SizedBox(
                              height: 28,
                              width: double.infinity,
                              child: ChatWaveform(
                                color: ink,
                                levels: _waveform,
                                progress: total > 0 ? position / total : 0,
                              ),
                            ),
                          ),
                        ),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 0,
                            activeTrackColor: Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: 0),
                            inactiveTrackColor: Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: 0),
                            overlayShape: const RoundSliderOverlayShape(
                              overlayRadius: 12,
                            ),
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 4,
                            ),
                          ),
                          child: Slider(
                            label: labels.seek,
                            min: 0,
                            max: total > 0 ? total.toDouble() : 1,
                            value: position.toDouble(),
                            onChanged: player == null || total <= 0
                                ? null
                                : (v) => player.seekTo(
                                    Duration(milliseconds: v.round()),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ChatPlaybackSpeedButton(player: player, foreground: ink),
                if (widget.trailingActionSpace > 0)
                  SizedBox(width: widget.trailingActionSpace),
              ],
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final elapsed = Text(
                  '${clock(position)} / ${clock(total)}',
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: ink),
                );
                if (constraints.maxWidth < 220 ||
                    MediaQuery.textScalerOf(context).scale(14) > 21) {
                  return Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [elapsed, ?widget.footer],
                  );
                }
                return Row(
                  children: [
                    elapsed,
                    const Spacer(),
                    if (widget.footer != null) Flexible(child: widget.footer!),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(chatPlaybackSessionProvider);
    final actor = ref.watch(authControllerProvider);
    ref.listen(authControllerProvider, (_, next) {
      if (!next.isReady ||
          next.user?.id != widget.owner ||
          !next.hasPermission(RolePermission.accessMessaging)) {
        final route = _fullscreenRoute;
        final navigator = _fullscreenNavigator;
        if (route != null && navigator != null && route.isActive) {
          navigator.removeRoute(route);
        }
        unawaited(_release());
      }
    });
    if (!actor.isReady ||
        actor.user?.id != widget.owner ||
        !actor.hasPermission(RolePermission.accessMessaging)) {
      if (_player != null) unawaited(_release());
      return const SizedBox.shrink();
    }
    final labels = t.messaging.media;
    final player = _player;
    if (_failed) {
      return Semantics(
        liveRegion: true,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _errorLabel ?? labels.playback_error,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              TextButton.icon(
                onPressed: _retry,
                icon: const Icon(Icons.refresh),
                label: Text(t.shared.retry),
              ),
            ],
          ),
        ),
      );
    }
    if (widget.compactAudio) return _compactAudio(context);
    if (_loading) {
      return Semantics(
        label: labels.buffering,
        liveRegion: true,
        child: const SizedBox(
          width: 160,
          height: 90,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    if (player == null) {
      return TextButton.icon(
        onPressed: () => _load(play: true),
        icon: Icon(_failed ? Icons.refresh : Icons.play_arrow),
        label: Text(_failed ? t.shared.retry : labels.play),
      );
    }
    if (widget.poster) {
      return ChatVideoPoster(
        player: player,
        height: widget.posterHeight,
        onOpen: widget.onOpen,
        footer: widget.footer,
        timestamp: widget.timestamp,
      );
    }
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.mimeType.startsWith('video/') && !_fullscreen)
          AspectRatio(
            aspectRatio: player.value.aspectRatio > 0
                ? player.value.aspectRatio
                : 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                VideoPlayer(player),
                if (player.value.isBuffering)
                  Center(
                    child: Semantics(
                      label: labels.buffering,
                      child: const CircularProgressIndicator(),
                    ),
                  ),
              ],
            ),
          ),
        ChatPlaybackControls(
          player: player,
          onPlay: () => unawaited(_toggleAudio()),
          allowSpeed: widget.mimeType.startsWith('audio/'),
          onFullscreen: widget.mimeType.startsWith('video/')
              ? _showFullscreen
              : null,
        ),
      ],
    );
    if (!widget.mimeType.startsWith('video/')) return content;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedHeight) return content;
        final controls = MediaQuery.textScalerOf(context).scale(56) + 56;
        if (constraints.maxHeight < controls + 96) {
          return SingleChildScrollView(child: content);
        }
        final ratio = player.value.aspectRatio > 0
            ? player.value.aspectRatio
            : 16 / 9;
        return Center(
          child: SizedBox(
            width: math.min(
              constraints.maxWidth,
              (constraints.maxHeight - controls) * ratio,
            ),
            child: content,
          ),
        );
      },
    );
  }
}
