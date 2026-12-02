import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_media_presentation.dart';
import 'package:horus/features/messaging/domain/chat_voice_audio.dart';

void main() {
  test(
    'intrinsic bounds preserve portrait, landscape, square and small media',
    () {
      for (final source in [
        const Size(240, 800),
        const Size(800, 240),
        const Size(800, 800),
        const Size(64, 32),
      ]) {
        for (final width in [160.0, 240.0, 380.0]) {
          final result = chatMediaSize(source, width);
          expect(result.width, lessThanOrEqualTo(width));
          expect(result.height, lessThanOrEqualTo(380));
          expect(
            result.width / result.height,
            closeTo(source.width / source.height, .00001),
          );
          expect(result.width, lessThanOrEqualTo(source.width));
        }
      }
    },
  );
  test(
    'explicit WAV voice metadata cannot be inferred from captions or filenames',
    () {
      final pcm = Uint8List.fromList([1, 0, 2, 0, 3, 0]);
      final voice = ChatVoiceAudio.encode(pcm);
      expect(ChatVoiceAudio.kind(voice), ChatAudioKind.voiceNote);
      final unmarked = Uint8List.fromList(voice.sublist(0, 44 + pcm.length));
      ByteData.sublistView(
        unmarked,
      ).setUint32(4, unmarked.length - 8, Endian.little);
      expect(
        ChatVoiceAudio.kind(unmarked),
        ChatAudioKind.audioFile,
        reason:
            'Old/generic WAV remains playable without pretending its caption proves a voice note',
      );
      final corrupt = Uint8List.fromList(voice)..last = 255;
      expect(
        ChatVoiceAudio.kind(corrupt),
        ChatAudioKind.voiceNote,
        reason: 'RIFF alignment padding is not content metadata',
      );
      corrupt[corrupt.length - 2] = 0;
      expect(ChatVoiceAudio.kind(corrupt), ChatAudioKind.audioFile);
      expect(ChatVoiceAudio.kind(Uint8List(44)), ChatAudioKind.audioFile);
      expect(() => ChatVoiceAudio.encode(Uint8List(0)), throwsFormatException);
    },
  );
  test(
    'PCM waveform uses real bounded samples and rejects corrupt formats',
    () {
      final bytes = Uint8List(44 + 96 * 2);
      final data = ByteData.sublistView(bytes);
      bytes.setRange(0, 4, 'RIFF'.codeUnits);
      bytes.setRange(8, 12, 'WAVE'.codeUnits);
      bytes.setRange(12, 16, 'fmt '.codeUnits);
      data.setUint32(16, 16, Endian.little);
      data.setUint16(20, 1, Endian.little);
      data.setUint16(34, 16, Endian.little);
      bytes.setRange(36, 40, 'data'.codeUnits);
      data.setUint32(40, 192, Endian.little);
      data.setInt16(44, 16384, Endian.little);
      final levels = chatPcmWaveform(bytes);
      expect(levels.length, 48);
      expect(levels.first, .5);
      expect(levels.skip(1), everyElement(0));
      expect(chatPcmWaveform(Uint8List(10)), isEmpty);
      data.setUint32(40, 100000, Endian.little);
      expect(chatPcmWaveform(bytes), isEmpty);
    },
  );
  for (final width in [320.0, 390.0, 600.0, 768.0, 1024.0, 1285.0, 1440.0]) {
    for (final (name, size) in [
      ('portrait', const Size(240, 800)),
      ('landscape', const Size(800, 240)),
      ('square', const Size(800, 800)),
    ]) {
      testWidgets(
        'intrinsic $name at $width, scalable RTL/LTR, has no blank frame',
        (tester) async {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final bytes = (await tester.runAsync(() async {
            final recorder = ui.PictureRecorder();
            final canvas = Canvas(recorder);
            canvas.drawRect(
              Offset.zero & size,
              Paint()..color = AppTheme.darkTheme.colorScheme.primary,
            );
            final picture = recorder.endRecording();
            final image = await picture.toImage(
              size.width.toInt(),
              size.height.toInt(),
            );
            final result = (await image.toByteData(
              format: ui.ImageByteFormat.png,
            ))!.buffer.asUint8List();
            image.dispose();
            picture.dispose();
            return result;
          }))!;
          final key = GlobalKey();
          await tester.pumpWidget(
            MaterialApp(
              theme: width < 600 ? AppTheme.darkTheme : AppTheme.lightTheme,
              home: Scaffold(
                body: Directionality(
                  textDirection: width == 320 || width == 768
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  child: MediaQuery(
                    data: MediaQueryData(
                      textScaler: TextScaler.linear(
                        width == 320
                            ? 2
                            : width == 768
                            ? 1.5
                            : 1,
                      ),
                    ),
                    child: Center(
                      child: RepaintBoundary(
                        key: key,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: width * .78 > 380 ? 380 : width * .78,
                          ),
                          child: ChatContentImage(bytes: bytes, label: name),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.runAsync(() async {
            await Future<void>.delayed(const Duration(milliseconds: 80));
          });
          await tester.pumpAndSettle();
          final rendered = tester.getSize(find.byType(Image));
          expect(
            rendered.width / rendered.height,
            closeTo(size.width / size.height, .001),
          );
          expect(rendered.width, lessThanOrEqualTo(width * .78));
          expect(rendered.width, lessThanOrEqualTo(380));
          expect(tester.getSize(find.byType(ChatContentImage)), rendered);
          expect(tester.takeException(), isNull);
          final evidence = Platform.environment['HORUS_VISUAL_EVIDENCE'];
          if (evidence != null) {
            await tester.runAsync(() async {
              final boundary =
                  key.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary;
              final image = await boundary.toImage();
              final png = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              await Directory(evidence).create(recursive: true);
              await File(
                '$evidence/$name-${width.toInt()}.png',
              ).writeAsBytes(png!.buffer.asUint8List());
              image.dispose();
            });
          }
        },
      );
    }
  }
}
