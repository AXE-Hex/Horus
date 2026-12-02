import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/messaging/application/media/chat_image_annotations.dart';
import 'package:horus/features/messaging/application/media/chat_image_processor.dart';

Future<Uint8List> _blankImage() async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawColor(const Color(0xff000000), BlendMode.src);
  final picture = recorder.endRecording();
  final image = await picture.toImage(128, 64);
  try {
    final encoded = (await image.toByteData(format: ImageByteFormat.png))!;
    return encoded.buffer.asUint8List();
  } finally {
    image.dispose();
    picture.dispose();
  }
}

Future<Uint8List> _rgba(Uint8List encoded) async {
  final codec = await instantiateImageCodec(encoded);
  final image = (await codec.getNextFrame()).image;
  try {
    final pixels = (await image.toByteData())!;
    return pixels.buffer.asUint8List();
  } finally {
    image.dispose();
    codec.dispose();
  }
}

ChatImageText _annotation(
  String text,
  Offset position,
  TextDirection direction,
) => ChatImageText(
  text: text,
  position: position,
  color: const Color(0xffffffff),
  background: const Color(0xff0000ff),
  direction: direction,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final direction in TextDirection.values) {
    test(
      'text pixels retain position and source bytes in ${direction.name}',
      () async {
        final original = await _blankImage();
        final preserved = Uint8List.fromList(original);
        final edited = await editChatImage(
          original,
          ChatImageEdit.text,
          annotation: _annotation('HORUS', const Offset(.25, .25), direction),
        );
        expect(await chatImageDimensions(edited), const Size(128, 64));
        final rgba = await _rgba(edited);
        expect(rgba.sublist(0, 4), [0, 0, 0, 255]);
        expect(rgba[(16 * 128 + 32) * 4 + 2], 255);
        expect(edited, isNot(orderedEquals(original)));
        expect(original, orderedEquals(preserved));
      },
    );
  }

  test(
    'untrusted text and coordinates fail before an edited image is returned',
    () async {
      final original = await _blankImage();
      final annotations = [
        _annotation(' ', const Offset(.1, .1), TextDirection.ltr),
        _annotation('x' * 501, const Offset(.1, .1), TextDirection.ltr),
        _annotation('valid', const Offset(double.nan, .1), TextDirection.ltr),
        _annotation('valid', const Offset(-.1, .1), TextDirection.ltr),
        _annotation('valid', const Offset(.1, .91), TextDirection.rtl),
      ];
      for (final annotation in annotations) {
        await expectLater(
          editChatImage(original, ChatImageEdit.text, annotation: annotation),
          throwsArgumentError,
        );
      }
      await expectLater(
        editChatImage(original, ChatImageEdit.text),
        throwsArgumentError,
      );
      expect(await chatImageDimensions(original), const Size(128, 64));
    },
  );
}
