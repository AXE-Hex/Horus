import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:horus/core/i18n/strings.g.dart';

class ChatPlaybackControls extends StatelessWidget {
  const ChatPlaybackControls({
    super.key,
    required this.player,
    required this.onPlay,
    this.onFullscreen,
    this.allowSpeed = false,
  });
  final VideoPlayerController player;
  final VoidCallback onPlay;
  final VoidCallback? onFullscreen;
  final bool allowSpeed;
  @override
  Widget build(BuildContext context) {
    final value = player.value;
    final total = value.duration.inMilliseconds;
    final current = value.position.inMilliseconds.clamp(0, total);
    String clock(int n) =>
        '${n ~/ 60000}:${(n ~/ 1000 % 60).toString().padLeft(2, '0')}';
    final labels = t.messaging.media;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            IconButton(
              tooltip: value.isPlaying ? labels.pause : labels.play,
              onPressed: onPlay,
              icon: Icon(value.isPlaying ? Icons.pause : Icons.play_arrow),
            ),
            Text(
              '${clock(current)} / ${clock(total)}',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            IconButton(
              tooltip: value.volume > 0 ? labels.mute : labels.unmute,
              onPressed: () => player.setVolume(value.volume > 0 ? 0 : 1),
              icon: Icon(
                value.volume > 0
                    ? Icons.volume_up_outlined
                    : Icons.volume_off_outlined,
              ),
            ),
            if (allowSpeed) ChatPlaybackSpeedButton(player: player),
            if (onFullscreen != null)
              IconButton(
                tooltip: labels.fullscreen,
                onPressed: onFullscreen,
                icon: const Icon(Icons.fullscreen),
              ),
          ],
        ),
        Semantics(
          label: labels.seek,
          child: Slider(
            min: 0,
            max: total > 0 ? total.toDouble() : 1,
            value: current.toDouble(),
            onChanged: total > 0
                ? (v) => player.seekTo(Duration(milliseconds: v.round()))
                : null,
          ),
        ),
        if (total > 0)
          LinearProgressIndicator(
            value: value.buffered.isEmpty
                ? 0
                : (value.buffered.last.end.inMilliseconds / total).clamp(0, 1),
            minHeight: 2,
            semanticsLabel: labels.buffered,
          ),
      ],
    );
  }
}

/// Also available for legacy unmarked audio: playback capabilities must not
/// depend on guessing a voice-note identity from user-authored captions.
class ChatPlaybackSpeedButton extends StatelessWidget {
  const ChatPlaybackSpeedButton({
    super.key,
    required this.player,
    this.foreground,
  });
  final VideoPlayerController? player;
  final Color? foreground;
  @override
  Widget build(BuildContext context) {
    final speed = player?.value.playbackSpeed ?? 1;
    return SizedBox(
      width: 48,
      child: TextButton(
        style: TextButton.styleFrom(
          foregroundColor: foreground,
          padding: const EdgeInsets.symmetric(horizontal: 2),
        ),
        onPressed: player == null
            ? null
            : () async {
                try {
                  await player!.setPlaybackSpeed(
                    speed < 1.5
                        ? 1.5
                        : speed < 2
                        ? 2
                        : 1,
                  );
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(t.messaging.action_failed)),
                    );
                  }
                }
              },
        child: Text(
          '${speed == speed.roundToDouble() ? speed.toInt() : speed}×',
          semanticsLabel: '${t.messaging.workspace.playback_speed}: $speed×',
        ),
      ),
    );
  }
}
