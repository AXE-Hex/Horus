import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';

import '../../application/media/chat_image_annotations.dart';

export '../../application/media/chat_image_annotations.dart'
    show ChatImageStroke, paintChatImageStrokes;

class ChatImageDrawing extends StatefulWidget {
  const ChatImageDrawing({
    super.key,
    required this.bytes,
    required this.source,
    required this.strokes,
    required this.onChanged,
    required this.color,
  });
  final Uint8List bytes;
  final Size source;
  final List<ChatImageStroke> strokes;
  final ValueChanged<List<ChatImageStroke>> onChanged;
  final Color color;
  @override
  State<ChatImageDrawing> createState() => _ChatImageDrawingState();
}

class _ChatImageDrawingState extends State<ChatImageDrawing> {
  bool _drawing = false;
  void _point(Offset local, Size size, {bool start = false}) {
    final point = Offset(
      (local.dx / size.width).clamp(0, 1),
      (local.dy / size.height).clamp(0, 1),
    );
    final strokes = List<ChatImageStroke>.of(widget.strokes);
    if (strokes.fold<int>(0, (sum, s) => sum + s.points.length) >= 8192) return;
    if (start) {
      if (strokes.length >= 32) return;
      _drawing = true;
      strokes.add(ChatImageStroke([point], widget.color));
    } else {
      if (!_drawing || strokes.isEmpty) return;
      final previous = strokes.removeLast();
      strokes.add(ChatImageStroke([...previous.points, point], previous.color));
    }
    widget.onChanged(strokes);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final scale = math.min(
        c.maxWidth / widget.source.width,
        c.maxHeight / widget.source.height,
      );
      final size = Size(
        widget.source.width * scale,
        widget.source.height * scale,
      );
      return Center(
        child: SizedBox.fromSize(
          size: size,
          child: GestureDetector(
            key: const ValueKey('chat-drawing-canvas'),
            onPanStart: (d) => _point(d.localPosition, size, start: true),
            onPanUpdate: (d) => _point(d.localPosition, size),
            onPanEnd: (_) => _drawing = false,
            onPanCancel: () => _drawing = false,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.memory(
                  widget.bytes,
                  fit: BoxFit.contain,
                  semanticLabel: t.messaging.media.preview,
                ),
                CustomPaint(painter: _DrawingPainter(widget.strokes)),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _DrawingPainter extends CustomPainter {
  const _DrawingPainter(this.strokes);
  final List<ChatImageStroke> strokes;
  @override
  void paint(Canvas canvas, Size size) =>
      paintChatImageStrokes(canvas, size, strokes);
  @override
  bool shouldRepaint(_DrawingPainter old) => old.strokes != strokes;
}
