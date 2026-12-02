import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';

export '../../application/media/chat_image_processor.dart'
    show chatImageDimensions;

class ChatCropSelection extends StatefulWidget {
  const ChatCropSelection({
    super.key,
    required this.bytes,
    required this.source,
    required this.selection,
    required this.onChanged,
  });
  final Uint8List bytes;
  final Size source;
  final Rect selection;
  final ValueChanged<Rect> onChanged;
  @override
  State<ChatCropSelection> createState() => _ChatCropSelectionState();
}

class _ChatCropSelectionState extends State<ChatCropSelection> {
  Offset? _origin;
  @override
  Widget build(BuildContext context) {
    final labels = t.messaging.media;
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) {
              final scale = math.min(
                c.maxWidth / widget.source.width,
                c.maxHeight / widget.source.height,
              );
              final width = widget.source.width * scale,
                  height = widget.source.height * scale;
              return Center(
                child: SizedBox(
                  width: width,
                  height: height,
                  child: GestureDetector(
                    key: const ValueKey('chat-crop-canvas'),
                    onPanStart: (d) => _origin = Offset(
                      (d.localPosition.dx / width).clamp(0, 1),
                      (d.localPosition.dy / height).clamp(0, 1),
                    ),
                    onPanUpdate: (d) {
                      if (_origin == null) return;
                      final end = Offset(
                        (d.localPosition.dx / width).clamp(0, 1),
                        (d.localPosition.dy / height).clamp(0, 1),
                      );
                      final rect = Rect.fromPoints(_origin!, end);
                      if (rect.width >= .05 && rect.height >= .05) {
                        widget.onChanged(rect);
                      }
                    },
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.memory(
                          widget.bytes,
                          fit: BoxFit.contain,
                          semanticLabel: labels.preview,
                        ),
                        CustomPaint(
                          painter: _CropOutline(
                            widget.selection,
                            Theme.of(context).colorScheme,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Text(labels.crop_horizontal),
        Semantics(
          label: labels.crop_horizontal,
          child: RangeSlider(
            key: const ValueKey('chat-crop-horizontal'),
            values: RangeValues(widget.selection.left, widget.selection.right),
            onChanged: (v) {
              if (v.end - v.start >= .05) {
                widget.onChanged(
                  Rect.fromLTRB(
                    v.start,
                    widget.selection.top,
                    v.end,
                    widget.selection.bottom,
                  ),
                );
              }
            },
          ),
        ),
        Text(labels.crop_vertical),
        Semantics(
          label: labels.crop_vertical,
          child: RangeSlider(
            key: const ValueKey('chat-crop-vertical'),
            values: RangeValues(widget.selection.top, widget.selection.bottom),
            onChanged: (v) {
              if (v.end - v.start >= .05) {
                widget.onChanged(
                  Rect.fromLTRB(
                    widget.selection.left,
                    v.start,
                    widget.selection.right,
                    v.end,
                  ),
                );
              }
            },
          ),
        ),
      ],
    );
  }
}

class _CropOutline extends CustomPainter {
  const _CropOutline(this.selection, this.colors);
  final Rect selection;
  final ColorScheme colors;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTRB(
      selection.left * size.width,
      selection.top * size.height,
      selection.right * size.width,
      selection.bottom * size.height,
    );
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRect(rect);
    canvas.drawPath(
      outside,
      Paint()..color = colors.scrim.withValues(alpha: .55),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..color = colors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_CropOutline old) =>
      old.selection != selection || old.colors != colors;
}
