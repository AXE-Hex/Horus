import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';

Size chatMediaSize(Size source, double maxWidth, {double maxHeight = 380}) {
  if (source.width <= 0 || source.height <= 0) {
    return Size(math.min(160, maxWidth), 120);
  }
  final scale = math.min(
    1.0,
    math.min(maxWidth / source.width, maxHeight / source.height),
  );
  return Size(source.width * scale, source.height * scale);
}

/// Resolves through the existing image cache; intrinsic geometry is widget-local.
class ChatContentImage extends StatefulWidget {
  const ChatContentImage({
    super.key,
    required this.bytes,
    this.footer,
    this.onTap,
    this.label,
    this.tileHeight,
  });
  final Uint8List bytes;
  final Widget? footer;
  final VoidCallback? onTap;
  final String? label;
  final double? tileHeight;
  @override
  State<ChatContentImage> createState() => _ChatContentImageState();
}

class _ChatContentImageState extends State<ChatContentImage> {
  late MemoryImage _image;
  ImageStream? _stream;
  ImageStreamListener? _listener;
  Size? _size;
  bool _failed = false;
  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(covariant ChatContentImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.bytes, widget.bytes)) _resolve();
  }

  void _resolve() {
    if (_listener != null) _stream?.removeListener(_listener!);
    _image = MemoryImage(widget.bytes);
    _size = null;
    _failed = false;
    _stream = _image.resolve(ImageConfiguration.empty);
    _listener = ImageStreamListener(
      (info, synchronous) {
        final size = Size(
          info.image.width.toDouble(),
          info.image.height.toDouble(),
        );
        info.dispose();
        if (!mounted) return;
        if (synchronous) {
          _size = size;
        } else {
          setState(() => _size = size);
        }
      },
      onError: (Object _, StackTrace? _) {
        if (mounted) setState(() => _failed = true);
      },
    );
    _stream!.addListener(_listener!);
  }

  @override
  void dispose() {
    if (_listener != null) _stream?.removeListener(_listener!);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = chatMediaSize(
        _size ?? const Size(160, 120),
        math.min(380, constraints.maxWidth),
      );
      return SizedBox(
        width: widget.tileHeight == null ? size.width : constraints.maxWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GestureDetector(
              onTap: widget.onTap,
              child: SizedBox(
                height: widget.tileHeight ?? size.height,
                child: _failed
                    ? const Center(child: Icon(Icons.broken_image_outlined))
                    : Image(
                        image: _image,
                        fit: widget.tileHeight == null
                            ? BoxFit.contain
                            : BoxFit.cover,
                        semanticLabel: widget.label,
                      ),
              ),
            ),
            if (widget.footer != null) widget.footer!,
          ],
        ),
      );
    },
  );
}

/// Bounded PCM16 peak bins. Non-PCM/unknown data returns no invented waveform.
List<double> chatPcmWaveform(Uint8List bytes, {int bins = 48}) {
  if (bytes.length < 44 ||
      String.fromCharCodes(bytes.sublist(0, 4)) != 'RIFF' ||
      String.fromCharCodes(bytes.sublist(8, 12)) != 'WAVE') {
    return const [];
  }
  final data = ByteData.sublistView(bytes);
  var offset = 12;
  int? start, length;
  var pcm16 = false;
  while (offset + 8 <= bytes.length) {
    final id = String.fromCharCodes(bytes.sublist(offset, offset + 4));
    final size = data.getUint32(offset + 4, Endian.little);
    final next = offset + 8 + size;
    if (next > bytes.length) return const [];
    if (id == 'fmt ' && size >= 16) {
      pcm16 =
          data.getUint16(offset + 8, Endian.little) == 1 &&
          data.getUint16(offset + 22, Endian.little) == 16;
    }
    if (id == 'data') {
      start = offset + 8;
      length = size;
      break;
    }
    offset = next + (size.isOdd ? 1 : 0);
  }
  if (!pcm16 || start == null || length == null || length < 2) return const [];
  final samples = length ~/ 2;
  final count = math.min(bins, samples);
  return List.generate(count, (bin) {
    final from = bin * samples ~/ count, to = (bin + 1) * samples ~/ count;
    double peak = 0;
    for (var i = from; i < to; i += math.max(1, (to - from) ~/ 256)) {
      peak = math.max(
        peak,
        data.getInt16(start! + i * 2, Endian.little).abs() / 32768,
      );
    }
    return peak.clamp(0, 1);
  });
}

class ChatWaveform extends StatelessWidget {
  const ChatWaveform({
    super.key,
    required this.levels,
    this.progress = 0,
    this.color,
  });
  final List<double> levels;
  final double progress;
  final Color? color;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: const Size(double.infinity, 28),
      painter: _WavePainter(
        levels,
        progress,
        color ?? Theme.of(context).colorScheme.primary,
        (color ?? Theme.of(context).colorScheme.onSurfaceVariant).withValues(
          alpha: .5,
        ),
        Directionality.of(context),
      ),
    ),
  );
}

class _WavePainter extends CustomPainter {
  _WavePainter(
    this.levels,
    this.progress,
    this.active,
    this.inactive,
    this.direction,
  );
  final List<double> levels;
  final double progress;
  final Color active, inactive;
  final TextDirection direction;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final count = math.min(
      levels.isEmpty ? 1 : levels.length,
      math.max(1, size.width ~/ 4),
    );
    if (levels.isEmpty) {
      paint.color = inactive;
      canvas.drawLine(
        Offset(0, size.height / 2),
        Offset(size.width, size.height / 2),
        paint,
      );
      return;
    }
    for (var i = 0; i < count; i++) {
      final level = levels[i * levels.length ~/ count];
      final height = 2 + level * 22;
      var x = (i + .5) * size.width / count;
      if (direction == TextDirection.rtl) x = size.width - x;
      paint.color = (i / count <= progress) ? active : inactive;
      canvas.drawLine(
        Offset(x, (size.height - height) / 2),
        Offset(x, (size.height + height) / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter old) =>
      !identical(old.levels, levels) ||
      old.progress != progress ||
      old.active != active ||
      old.inactive != inactive ||
      old.direction != direction;
}
