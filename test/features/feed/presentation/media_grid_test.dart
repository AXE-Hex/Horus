import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/feed/domain/feed_media.dart';
import 'package:horus/features/feed/presentation/widgets/full_screen_gallery.dart';
import 'package:horus/features/feed/presentation/widgets/media_grid.dart';

void main() {
  testWidgets('mosaic opens the selected image and shows remaining count', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            child: MediaGrid(
              mosaic: true,
              mediaUrls: List.generate(
                6,
                (index) => 'https://example.test/$index.png',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(CachedNetworkImage), findsNWidgets(4));
    expect(find.text('+2'), findsOneWidget);
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is CachedNetworkImage &&
            widget.imageUrl == 'https://example.test/2.png',
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(FullScreenGallery), findsOneWidget);
    expect(find.text('3 / 6'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final direction in [TextDirection.ltr, TextDirection.rtl]) {
    testWidgets('gallery thumbnail navigation works in $direction', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: direction,
            child: const FullScreenGallery(
              mediaUrls: [
                'https://example.test/one.png',
                'https://example.test/two.png',
                'https://example.test/three.png',
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Open media 3 / 3'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('3 / 3'), findsOneWidget);
      await tester.tap(find.byTooltip('Previous'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('2 / 3'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('empty media renders no feed media control', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: MediaGrid(mediaUrls: [])),
      ),
    );

    expect(find.byType(MediaGrid), findsOneWidget);
    expect(find.byType(AspectRatio), findsNothing);
  });

  testWidgets('seven attachments have connected next and previous controls', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            height: 280,
            child: MediaGrid(
              mediaUrls: List.generate(
                7,
                (index) => 'https://example.test/$index.png',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('1 / 7'), findsOneWidget);
    for (var index = 2; index <= 7; index++) {
      await tester.tap(find.byTooltip('Next'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('$index / 7'), findsOneWidget);
      expect(
        find
            .byWidgetPredicate(
              (widget) =>
                  widget is CachedNetworkImage &&
                  widget.imageUrl == 'https://example.test/${index - 1}.png',
            )
            .hitTestable(),
        findsOneWidget,
      );
    }
    await tester.tap(find.byTooltip('Previous'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('6 / 7'), findsOneWidget);
  });

  testWidgets(
    'mouse drag reaches the next attachment and fullscreen keeps its index',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 360,
              height: 280,
              child: MediaGrid(
                mediaUrls: List.generate(
                  7,
                  (index) => 'https://example.test/$index.png',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.drag(
        find.byType(PageView),
        const Offset(-250, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('2 / 7'), findsOneWidget);
      await tester.tapAt(
        tester.getCenter(
          find.byWidgetPredicate(
            (widget) =>
                widget is CachedNetworkImage &&
                widget.imageUrl == 'https://example.test/1.png',
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(FullScreenGallery), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(FullScreenGallery),
          matching: find.text('2 / 7'),
        ),
        findsOneWidget,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.descendant(
          of: find.byType(FullScreenGallery),
          matching: find.text('3 / 7'),
        ),
        findsOneWidget,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(FullScreenGallery), findsNothing);
      expect(find.text('2 / 7'), findsOneWidget);
    },
  );

  testWidgets('RTL next advances and independent post state is preserved', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: Column(
            children: [
              const SizedBox(
                width: 360,
                height: 200,
                child: MediaGrid(
                  mediaUrls: [
                    'https://example.test/a.png',
                    'https://example.test/b.png',
                  ],
                ),
              ),
              const SizedBox(
                width: 360,
                height: 200,
                child: MediaGrid(
                  mediaUrls: [
                    'https://example.test/c.png',
                    'https://example.test/d.png',
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Next').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);
  });

  testWidgets(
    'single attachment has no paging controls and empty fullscreen is safe',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MediaGrid(mediaUrls: ['https://example.test/single.png']),
          ),
        ),
      );
      expect(find.byTooltip('Next'), findsNothing);
      await tester.pumpWidget(
        const MaterialApp(
          home: FullScreenGallery(mediaUrls: [], initialIndex: 20),
        ),
      );
      expect(find.text('Media unavailable'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('failed signed video shows retry and can navigate to its image', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            height: 280,
            child: MediaGrid(
              mediaUrls: [
                'https://example.test/unavailable.MP4?token=test',
                'https://example.test/photo.png',
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Media unavailable'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.text('Media unavailable'), findsOneWidget);
    await tester.tap(find.byTooltip('Next'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('2 / 2'), findsOneWidget);
    expect(
      find
          .byWidgetPredicate(
            (widget) =>
                widget is CachedNetworkImage &&
                widget.imageUrl == 'https://example.test/photo.png',
          )
          .hitTestable(),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  test('signed and uppercase videos retain classification', () {
    for (final url in [
      'https://example.test/clip.MP4?token=test',
      'https://example.test/clip.webm#preview',
      'https://example.test/clip.mov',
    ]) {
      expect(isVideoMediaUrl(url), isTrue, reason: url);
    }
    expect(
      isVideoMediaUrl('https://example.test/image.png?name=clip.mp4'),
      isFalse,
    );
  });
}
