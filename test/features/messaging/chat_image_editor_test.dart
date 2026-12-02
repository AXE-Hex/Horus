import 'package:horus/features/messaging/presentation/widgets/chat_crop_selection.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_image_drawing.dart';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/messaging/data/services/chat_local_media_handle.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_image_editor.dart';

Future<Uint8List> fixture() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 1, 1),
    Paint()..color = const Color(0xffff0000),
  );
  canvas.drawRect(
    const Rect.fromLTWH(1, 0, 1, 1),
    Paint()..color = const Color(0xff00ff00),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(2, 1);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  return data!.buffer.asUint8List();
}

Future<(int, int, List<int>)> pixels(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  final image = (await codec.getNextFrame()).image;
  final rgba = await image.toByteData();
  final result = (
    image.width,
    image.height,
    rgba!.buffer.asUint8List().toList(),
  );
  image.dispose();
  codec.dispose();
  return result;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'edits transform actual encoded pixels without changing source bytes',
    () async {
      final original = await fixture();
      final before = List<int>.of(original);
      final rotated = await pixels(
        await editChatImage(original, ChatImageEdit.rotate),
      );
      expect((rotated.$1, rotated.$2), (1, 2));
      expect(rotated.$3, [255, 0, 0, 255, 0, 255, 0, 255]);
      final mirrored = await pixels(
        await editChatImage(original, ChatImageEdit.mirror),
      );
      expect(mirrored.$3, [0, 255, 0, 255, 255, 0, 0, 255]);
      final cropped = await pixels(
        await editChatImage(original, ChatImageEdit.square),
      );
      expect((cropped.$1, cropped.$2), (1, 1));
      final selected = await pixels(
        await editChatImage(
          original,
          ChatImageEdit.crop,
          selection: const Rect.fromLTRB(.5, 0, 1, 1),
        ),
      );
      expect((selected.$1, selected.$2), (1, 1));
      expect(selected.$3, [0, 255, 0, 255]);
      for (final rect in [
        const Rect.fromLTRB(-.1, 0, 1, 1),
        const Rect.fromLTRB(0, 0, 0, 1),
        const Rect.fromLTRB(0, 0, 1.1, 1),
      ]) {
        await expectLater(
          editChatImage(original, ChatImageEdit.crop, selection: rect),
          throwsArgumentError,
        );
      }
      final drawn = await pixels(
        await editChatImage(
          original,
          ChatImageEdit.draw,
          strokes: [
            ChatImageStroke([
              const Offset(0, .5),
              const Offset(1, .5),
            ], const Color(0xff0000ff)),
          ],
        ),
      );
      expect(drawn.$3, [0, 0, 255, 255, 0, 0, 255, 255]);
      await expectLater(
        editChatImage(
          original,
          ChatImageEdit.draw,
          strokes: [
            ChatImageStroke([const Offset(-1, 0)], const Color(0xff0000ff)),
          ],
        ),
        throwsArgumentError,
      );
      expect(original, before);
      expect(chatLocalMediaExtension('image/png'), 'png');
      await expectLater(
        editChatImage(Uint8List.fromList([1, 2, 3]), ChatImageEdit.rotate),
        throwsA(anything),
      );
    },
  );
  testWidgets('editor undo redo and apply return actual modified pixels', (
    tester,
  ) async {
    final original = (await tester.runAsync(fixture))!;
    Uint8List? applied;
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  applied = await Navigator.of(context).push<Uint8List>(
                    MaterialPageRoute(
                      builder: (_) => ChatImageEditor(
                        bytes: original,
                        authorized: () => true,
                      ),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );

    Future<void> edit(String action) async {
      await tester.runAsync(() => tester.tap(find.byKey(ValueKey(action))));
      await tester.pump();
      final busy = find.byType(LinearProgressIndicator);
      final elapsed = Stopwatch()..start();
      // Image decode and encode complete on real engine time.
      while (busy.evaluate().isNotEmpty &&
          elapsed.elapsed < const Duration(seconds: 5)) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 16)),
        );
        await tester.pump();
      }
      expect(busy, findsNothing, reason: '$action did not finish');
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await edit('chat-image-crop');
    expect(find.byType(ChatCropSelection), findsOneWidget);
    await edit('chat-image-apply');
    expect(find.byType(ChatImageEditor), findsOneWidget);
    expect(find.byType(ChatCropSelection), findsNothing);
    await tester.tap(find.byKey(const ValueKey('chat-image-undo')));
    await tester.pump();

    await edit('chat-image-rotate');
    expect(
      tester
          .widget<IconButton>(find.byKey(const ValueKey('chat-image-undo')))
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.byKey(const ValueKey('chat-image-undo')));
    await tester.pump();
    expect(
      tester
          .widget<IconButton>(find.byKey(const ValueKey('chat-image-redo')))
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.byKey(const ValueKey('chat-image-redo')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('chat-image-apply')));
    await tester.pumpAndSettle();
    expect(applied, isNotNull);
    final edited = (await tester.runAsync(() => pixels(applied!)))!;
    expect((edited.$1, edited.$2), (1, 2));
    expect(tester.takeException(), isNull);
  });
  testWidgets('revoked identity cannot apply private edited bytes', (
    tester,
  ) async {
    final original = (await tester.runAsync(fixture))!;
    var allowed = true;
    Uint8List? applied;
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  applied = await Navigator.of(context).push<Uint8List>(
                    MaterialPageRoute(
                      builder: (_) => ChatImageEditor(
                        bytes: original,
                        authorized: () => allowed,
                      ),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    allowed = false;
    await tester.tap(find.byKey(const ValueKey('chat-image-apply')));
    await tester.pump();
    expect(find.byType(ChatImageEditor), findsOneWidget);
    expect(applied, isNull);
    await tester.tap(find.byTooltip(t.shared.close));
    await tester.pumpAndSettle();
    expect(applied, isNull);
  });
  testWidgets(
    'crop drag and range controls select normalized source coordinates',
    (tester) async {
      final original = (await tester.runAsync(fixture))!;
      var selection = const Rect.fromLTRB(.1, .1, .9, .9);
      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, update) => ChatCropSelection(
                  bytes: original,
                  source: const Size(2, 1),
                  selection: selection,
                  onChanged: (r) => update(() => selection = r),
                ),
              ),
            ),
          ),
        ),
      );
      final canvas = find.byKey(const ValueKey('chat-crop-canvas'));
      final rect = tester.getRect(canvas);
      final gesture = await tester.startGesture(
        rect.topLeft + Offset(rect.width * .2, rect.height * .2),
      );
      await gesture.moveTo(
        rect.topLeft + Offset(rect.width * .8, rect.height * .8),
      );
      await gesture.up();
      await tester.pump();
      expect(selection.left, closeTo(.2, .01));
      expect(selection.right, closeTo(.8, .01));
      tester
          .widget<RangeSlider>(
            find.byKey(const ValueKey('chat-crop-horizontal')),
          )
          .onChanged!(const RangeValues(.3, .7));
      await tester.pump();
      expect(selection.left, .3);
      expect(selection.right, .7);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'drawing gestures commit normalized strokes and Apply keeps editor open',
    (tester) async {
      final original = (await tester.runAsync(fixture))!;
      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            home: ChatImageEditor(bytes: original, authorized: () => true),
          ),
        ),
      );
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const ValueKey('chat-image-draw')));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
      final canvas = find.byKey(const ValueKey('chat-drawing-canvas'));
      final bounds = tester.getRect(canvas);
      await tester.dragFrom(
        bounds.centerLeft + const Offset(2, 0),
        Offset(bounds.width - 4, 0),
      );
      await tester.pump();
      expect(
        tester.widget<ChatImageDrawing>(find.byType(ChatImageDrawing)).strokes,
        hasLength(1),
      );
      await tester.tap(find.byKey(const ValueKey('chat-image-undo')));
      await tester.pump();
      expect(
        tester.widget<ChatImageDrawing>(find.byType(ChatImageDrawing)).strokes,
        isEmpty,
      );
      await tester.dragFrom(
        bounds.centerLeft + const Offset(2, 0),
        Offset(bounds.width - 4, 0),
      );
      await tester.pump();
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const ValueKey('chat-image-apply')));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
      expect(find.byType(ChatImageDrawing), findsNothing);
      expect(find.byType(ChatImageEditor), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(find.byKey(const ValueKey('chat-image-undo')))
            .onPressed,
        isNotNull,
      );
      expect(tester.takeException(), isNull);
    },
  );
  for (final tool in ['crop', 'draw']) {
    testWidgets(
      'closing $tool during encoding cannot commit a cancelled edit',
      (tester) async {
        final original = (await tester.runAsync(fixture))!;
        await tester.pumpWidget(
          TranslationProvider(
            child: MaterialApp(
              home: ChatImageEditor(bytes: original, authorized: () => true),
            ),
          ),
        );
        await tester.runAsync(() async {
          await tester.tap(find.byKey(ValueKey('chat-image-$tool')));
          await Future<void>.delayed(const Duration(milliseconds: 100));
        });
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('chat-image-apply')));
        await tester.tap(find.byTooltip(t.shared.close));
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 20));
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
        }
        await tester.pumpAndSettle();
        expect(find.byType(ChatImageEditor), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsNothing);
        expect(
          tester
              .widget<IconButton>(find.byKey(const ValueKey('chat-image-undo')))
              .onPressed,
          isNull,
          reason: 'Cancelled processing must not publish a history entry',
        );
        expect(
          (tester.widget<Image>(find.byType(Image)).image as MemoryImage).bytes,
          same(original),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'active text annotation cannot be discarded by another editing tool',
    (tester) async {
      final original = (await tester.runAsync(fixture))!;
      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            home: ChatImageEditor(bytes: original, authorized: () => true),
          ),
        ),
      );
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const ValueKey('chat-image-text')));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('chat-image-annotation-input')),
        'Preserve this annotation',
      );
      await tester.pump();
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const ValueKey('chat-image-rotate')));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('chat-image-annotation-input')),
        findsOneWidget,
      );
      expect(
        tester
            .widget<TextField>(
              find.byKey(const ValueKey('chat-image-annotation-input')),
            )
            .controller!
            .text,
        'Preserve this annotation',
      );
      for (final tool in ['crop', 'draw', 'rotate', 'mirror', 'square']) {
        expect(
          tester
              .widget<IconButton>(find.byKey(ValueKey('chat-image-$tool')))
              .onPressed,
          isNull,
          reason: '$tool must not replace an uncommitted annotation',
        );
      }
      await tester.tap(find.byTooltip(t.shared.close));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('chat-image-annotation-input')),
        findsNothing,
      );
      expect(
        tester
            .widget<IconButton>(find.byKey(const ValueKey('chat-image-undo')))
            .onPressed,
        isNull,
      );
      expect(
        (tester.widget<Image>(find.byType(Image)).image as MemoryImage).bytes,
        same(original),
      );
      expect(tester.takeException(), isNull);
    },
  );
}
