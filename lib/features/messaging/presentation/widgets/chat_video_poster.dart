import 'dart:math' as math;
import 'package:horus/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'chat_media_presentation.dart';

class ChatVideoPoster extends StatelessWidget {
  const ChatVideoPoster({
    super.key,
    required this.player,
    this.height,
    this.onOpen,
    this.footer,
    this.timestamp,
  });
  final VideoPlayerController player;
  final double? height;
  final VoidCallback? onOpen;
  final Widget? footer, timestamp;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final source = player.value.size;
      final size = chatMediaSize(source, math.min(380, c.maxWidth));
      final duration = player.value.duration.inSeconds;
      return SizedBox(
        width: height == null ? size.width : c.maxWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GestureDetector(
              onTap: onOpen,
              child: SizedBox(
                height: height ?? size.height,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRect(
                      child: FittedBox(
                        fit: height == null ? BoxFit.contain : BoxFit.cover,
                        child: SizedBox(
                          width: source.width,
                          height: source.height,
                          child: VideoPlayer(player),
                        ),
                      ),
                    ),
                    Center(
                      child: IconButton.filled(
                        tooltip: t.messaging.media.play,
                        onPressed: onOpen,
                        icon: const Icon(Icons.play_arrow),
                      ),
                    ),
                    PositionedDirectional(
                      bottom: 2,
                      start: 4,
                      end: 4,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.scrim.withValues(alpha: .65),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 4,
                            children: [
                              Text(
                                '${duration ~/ 60}:${(duration % 60).toString().padLeft(2, '0')}',
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(color: AppColors.neutral100),
                              ),
                              ?timestamp,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ?footer,
          ],
        ),
      );
    },
  );
}
