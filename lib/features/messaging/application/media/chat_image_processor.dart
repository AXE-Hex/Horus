import 'package:horus/features/messaging/domain/chat_message_limits.dart';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'chat_image_annotations.dart';

Future<Size> chatImageDimensions(Uint8List bytes) async {
  final buffer = await ImmutableBuffer.fromUint8List(bytes);
  ImageDescriptor? descriptor;
  try {
    descriptor = await ImageDescriptor.encoded(buffer);
    return Size(descriptor.width.toDouble(), descriptor.height.toDouble());
  } finally {
    descriptor?.dispose();
    buffer.dispose();
  }
}

enum ChatImageEdit { rotate, mirror, square, crop, draw, text }

/// Bounded local pixel edits; the original picker file is never overwritten.
Future<Uint8List> editChatImage(
  Uint8List bytes,
  ChatImageEdit edit, {
  Rect? selection,
  ChatImageText? annotation,
  List<ChatImageStroke> strokes = const [],
}) async {
  final buffer = await ImmutableBuffer.fromUint8List(bytes);
  ImageDescriptor? descriptor;
  Codec? codec;
  Image? source, output;
  Picture? picture;
  PictureRecorder? recorder;
  try {
    descriptor = await ImageDescriptor.encoded(buffer);
    if (descriptor.width * descriptor.height > 16000000) {
      throw StateError('Image exceeds editing pixel budget');
    }
    final scale = math.min(
      1.0,
      1920 / math.max(descriptor.width, descriptor.height),
    );
    codec = await descriptor.instantiateCodec(
      targetWidth: math.max(1, (descriptor.width * scale).round()),
      targetHeight: math.max(1, (descriptor.height * scale).round()),
    );
    source = (await codec.getNextFrame()).image;
    final width = source.width, height = source.height;
    final square = math.min(width, height);
    Rect? crop;
    if (edit == ChatImageEdit.crop) {
      final r = selection;
      if (r == null ||
          ![r.left, r.top, r.right, r.bottom].every((v) => v.isFinite) ||
          r.left < 0 ||
          r.top < 0 ||
          r.right > 1 ||
          r.bottom > 1 ||
          r.width <= 0 ||
          r.height <= 0) {
        throw ArgumentError('Invalid crop bounds');
      }
      crop = Rect.fromLTRB(
        (r.left * width).floorToDouble(),
        (r.top * height).floorToDouble(),
        (r.right * width).ceilToDouble(),
        (r.bottom * height).ceilToDouble(),
      );
    }
    final outWidth = crop != null
        ? crop.width.toInt()
        : edit == ChatImageEdit.rotate
        ? height
        : edit == ChatImageEdit.square
        ? square
        : width;
    final outHeight = crop != null
        ? crop.height.toInt()
        : edit == ChatImageEdit.rotate
        ? width
        : edit == ChatImageEdit.square
        ? square
        : height;
    recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    if (edit == ChatImageEdit.rotate) {
      canvas.translate(height.toDouble(), 0);
      canvas.rotate(math.pi / 2);
    } else if (edit == ChatImageEdit.mirror) {
      canvas.translate(width.toDouble(), 0);
      canvas.scale(-1, 1);
    } else if (crop != null) {
      canvas.translate(-crop.left, -crop.top);
    } else if (edit == ChatImageEdit.square) {
      canvas.translate(-(width - square) / 2, -(height - square) / 2);
    }
    canvas.drawImage(source, Offset.zero, Paint());
    if (edit == ChatImageEdit.draw) {
      paintChatImageStrokes(
        canvas,
        Size(width.toDouble(), height.toDouble()),
        strokes,
      );
    }
    if (edit == ChatImageEdit.text) {
      if (annotation == null) throw ArgumentError('Missing image annotation');
      paintChatImageText(
        canvas,
        Size(width.toDouble(), height.toDouble()),
        annotation,
      );
    }
    picture = recorder.endRecording();
    output = await picture.toImage(outWidth, outHeight);
    final png = await output.toByteData(format: ImageByteFormat.png);
    if (png == null || png.lengthInBytes > ChatMessageLimits.attachmentBytes) {
      throw StateError('Edited image exceeds attachment budget');
    }
    return png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes);
  } finally {
    if (recorder?.isRecording == true) recorder!.endRecording().dispose();
    output?.dispose();
    picture?.dispose();
    source?.dispose();
    codec?.dispose();
    descriptor?.dispose();
    buffer.dispose();
  }
}
