import 'dart:math' as math;
import 'dart:ui';

class ChatImageStroke {
  ChatImageStroke(Iterable<Offset> points, this.color)
    : points = List.unmodifiable(points);
  final List<Offset> points;
  final Color color;
}

void paintChatImageStrokes(
  Canvas canvas,
  Size size,
  List<ChatImageStroke> strokes,
) {
  if (strokes.length > 32 ||
      strokes.fold<int>(0, (sum, s) => sum + s.points.length) > 8192) {
    throw ArgumentError('Drawing exceeds point budget');
  }
  for (final stroke in strokes) {
    if (stroke.points.any(
      (p) =>
          !p.dx.isFinite ||
          !p.dy.isFinite ||
          p.dx < 0 ||
          p.dy < 0 ||
          p.dx > 1 ||
          p.dy > 1,
    )) {
      throw ArgumentError('Invalid drawing coordinates');
    }
    final paint = Paint()
      ..color = stroke.color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = math.max(1, size.shortestSide * .008);
    final points = stroke.points
        .map((p) => Offset(p.dx * size.width, p.dy * size.height))
        .toList();
    if (points.isEmpty) continue;
    if (points.length == 1) {
      canvas.drawCircle(
        points.first,
        paint.strokeWidth / 2,
        Paint()..color = stroke.color,
      );
      continue;
    }
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, paint);
  }
}

class ChatImageText {
  const ChatImageText({
    required this.text,
    required this.position,
    required this.color,
    required this.background,
    required this.direction,
    this.fontFamily,
  });
  final String text;
  final Offset position;
  final Color color, background;
  final TextDirection direction;
  final String? fontFamily;
}

void paintChatImageText(Canvas canvas, Size size, ChatImageText annotation) {
  final p = annotation.position;
  if (annotation.text.trim().isEmpty ||
      annotation.text.length > 500 ||
      !p.dx.isFinite ||
      !p.dy.isFinite ||
      p.dx < 0 ||
      p.dy < 0 ||
      p.dx > .9 ||
      p.dy > .9) {
    throw ArgumentError('Invalid image annotation');
  }
  final fontSize = math.max(1.0, size.shortestSide * .06);
  final builder =
      ParagraphBuilder(
          ParagraphStyle(
            textDirection: annotation.direction,
            maxLines: 3,
            fontFamily: annotation.fontFamily,
            fontSize: fontSize,
          ),
        )
        ..pushStyle(
          TextStyle(color: annotation.color, fontWeight: FontWeight.w600),
        )
        ..addText(annotation.text);
  final paragraph = builder.build();
  try {
    paragraph.layout(ParagraphConstraints(width: size.width * (1 - p.dx)));
    final origin = Offset(p.dx * size.width, p.dy * size.height);
    canvas.drawRect(
      origin &
          Size(
            math.min(paragraph.longestLine, paragraph.width),
            paragraph.height,
          ),
      Paint()..color = annotation.background,
    );
    canvas.drawParagraph(paragraph, origin);
  } finally {
    paragraph.dispose();
  }
}
