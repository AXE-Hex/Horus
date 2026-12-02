import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';

import '../../application/media/chat_image_annotations.dart';

export '../../application/media/chat_image_annotations.dart'
    show ChatImageText, paintChatImageText;

class ChatImageTextCanvas extends StatelessWidget {
  const ChatImageTextCanvas({
    super.key,
    required this.bytes,
    required this.source,
    required this.annotation,
    required this.onMoved,
  });
  final Uint8List bytes;
  final Size source;
  final ChatImageText annotation;
  final ValueChanged<Offset> onMoved;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final scale = math.min(
        c.maxWidth / source.width,
        c.maxHeight / source.height,
      );
      final size = Size(source.width * scale, source.height * scale);
      return Center(
        child: SizedBox.fromSize(
          size: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.memory(
                bytes,
                fit: BoxFit.contain,
                semanticLabel: t.messaging.media.preview,
              ),
              GestureDetector(
                key: const ValueKey('chat-text-canvas'),
                onPanUpdate: (d) => onMoved(
                  Offset(
                    (annotation.position.dx + d.delta.dx / size.width).clamp(
                      0,
                      .9,
                    ),
                    (annotation.position.dy + d.delta.dy / size.height).clamp(
                      0,
                      .9,
                    ),
                  ),
                ),
                child: CustomPaint(painter: _TextPainter(annotation)),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _TextPainter extends CustomPainter {
  const _TextPainter(this.annotation);
  final ChatImageText annotation;
  @override
  void paint(Canvas canvas, Size size) {
    if (annotation.text.trim().isNotEmpty) {
      paintChatImageText(canvas, size, annotation);
    }
  }

  @override
  bool shouldRepaint(_TextPainter old) => old.annotation != annotation;
}
