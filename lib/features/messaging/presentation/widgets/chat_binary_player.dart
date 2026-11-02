import 'dart:async';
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
  });
  final Uint8List bytes;
  final String mimeType;
  final String owner;
  final bool autoInitialize;
  @override
  ConsumerState<ChatBinaryPlayer> createState() => _ChatBinaryPlayerState();
}

class _ChatBinaryPlayerState extends ConsumerState<ChatBinaryPlayer> {
  AppLifecycleSubscription? _lifecycle;
  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleSubscription((state) {
      if (state != AppLifecycleState.resumed) unawaited(_player?.pause());
    });
    if (widget.autoInitialize) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_load());
      });
    }
  }

  VideoPlayerController? _player;
  ChatLocalMediaHandle? _handle;
  bool _failed = false;
  bool _loading = false;
  bool get _authorized {
    final actor = ref.read(authControllerProvider);
    return actor.isReady &&
        actor.user?.id == widget.owner &&
        actor.hasPermission(RolePermission.accessMessaging);
  }

  Future<void> _load() async {
    if (!_authorized || _loading) return;
    setState(() => _loading = true);
    ChatLocalMediaHandle? handle;
    VideoPlayerController? player;
    try {
      handle = await createChatLocalMedia(
        widget.bytes,
        widget.mimeType,
        widget.owner,
      );
      player = chatVideoController(handle.file.path);
      await player.initialize();
      if (!mounted || !_authorized) {
        await player.dispose();
        await handle.release();
        return;
      }
      _handle = handle;
      _player = player;
      player.addListener(_updated);
      setState(() => _loading = false);
      try {
        await player.play();
      } catch (_) {
        /* A browser may require a second explicit play gesture. */
      }
    } catch (_) {
      await player?.dispose();
      await handle?.release();
      if (mounted) {
        setState(() {
          _failed = true;
          _loading = false;
        });
      }
    }
  }

  void _updated() {
    if (mounted) setState(() {});
  }

  Future<void> _release() async {
    final player = _player;
    final handle = _handle;
    _player = null;
    _handle = null;
    player?.removeListener(_updated);
    await player?.dispose();
    await handle?.release();
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    unawaited(_release());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final actor = ref.watch(authControllerProvider);
    if (!actor.isReady ||
        actor.user?.id != widget.owner ||
        !actor.hasPermission(RolePermission.accessMessaging)) {
      if (_player != null) unawaited(_release());
      return const SizedBox.shrink();
    }
    final labels = t.messaging.media;
    final player = _player;
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (player == null) {
      return TextButton.icon(
        onPressed: _load,
        icon: Icon(_failed ? Icons.refresh : Icons.play_arrow),
        label: Text(_failed ? t.shared.retry : labels.play),
      );
    }
    final duration = player.value.duration.inMilliseconds;
    final position = player.value.position.inMilliseconds.clamp(0, duration);
    String clock(int value) {
      final seconds = value ~/ 1000;
      return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.mimeType.startsWith('video/'))
          AspectRatio(
            aspectRatio: player.value.aspectRatio > 0
                ? player.value.aspectRatio
                : 16 / 9,
            child: VideoPlayer(player),
          ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            IconButton(
              tooltip: player.value.isPlaying ? labels.pause : labels.play,
              onPressed: () =>
                  player.value.isPlaying ? player.pause() : player.play(),
              icon: Icon(
                player.value.isPlaying ? Icons.pause : Icons.play_arrow,
              ),
            ),
            Text(
              '${clock(position)} / ${clock(duration)}',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
        Slider(
          label: labels.seek,
          min: 0,
          max: duration > 0 ? duration.toDouble() : 1,
          value: position.toDouble(),
          onChanged: duration > 0
              ? (v) => player.seekTo(Duration(milliseconds: v.round()))
              : null,
        ),
      ],
    );
  }
}
