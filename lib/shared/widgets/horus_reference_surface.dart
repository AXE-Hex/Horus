import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:horus/core/theme/app_colors.dart';

/// Shared navy depth and fine gold linework from the approved reference.
class HorusReferenceSurface extends StatelessWidget {
  const HorusReferenceSurface({
    super.key,
    required this.child,
    this.waves = false,
  });
  final Widget child;
  final bool waves;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.referenceSurface(dark),
        ),
      ),
      child: CustomPaint(
        painter: waves ? _ReferenceLines(dark: dark) : null,
        child: child,
      ),
    );
  }
}

class _ReferenceLines extends CustomPainter {
  const _ReferenceLines({required this.dark});
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final paint = Paint()
      ..color = AppColors.referenceLine(dark)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .65;
    for (var line = 0; line < 14; line++) {
      final path = Path();
      for (var x = 0.0; x <= size.width; x += 4) {
        final y =
            size.height * .52 +
            math.sin(x / math.max(size.width, 1) * math.pi * 1.5 + line * .09) *
                size.height *
                .3 +
            line * 3;
        if (x == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ReferenceLines oldDelegate) => oldDelegate.dark != dark;
}
