import 'dart:io';
import 'dart:ui' as ui;
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/messaging/presentation/providers/chat_media_provider.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_media_composer.dart';
import '../feed/support/feed_test_backend.dart';
import 'support/chat_platform_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(installChatPlatformFixture);
  setUpAll(() async {
    for (final family in ['Cairo', 'Inter']) {
      await (FontLoader(
        family,
      )..addFont(rootBundle.load('assets/fonts/$family-Regular.ttf'))).load();
    }
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  for (final (width, height, locale, scale, dark) in [
    (320.0, 568.0, AppLocale.ar, 2.0, true),
    (390.0, 844.0, AppLocale.en, 2.0, false),
    (768.0, 1024.0, AppLocale.ar, 1.5, false),
    (1440.0, 900.0, AppLocale.en, 1.0, true),
  ]) {
    testWidgets('selected media uses full canvas and bottom filmstrip at $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, height);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      await tester.runAsync(() => LocaleSettings.setLocale(locale));
      addTearDown(() => LocaleSettings.setLocale(AppLocale.en));
      final backend = FeedTestBackend()..grantMessaging = true;
      final client = (await tester.runAsync(
        () async => backend.createClient(),
      ))!;
      final bytes = (await tester.runAsync(
        () => File(
          'assets/images/faculty-medicine-university-horus.png',
        ).readAsBytes(),
      ))!;
      Directory? editorCache;
      if (width == 1440) {
        editorCache = await tester.runAsync(
          () => Directory.systemTemp.createTemp('horus-editor-ui-'),
        );
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              const MethodChannel('plugins.flutter.io/path_provider'),
              (call) async {
                if (call.method == 'getTemporaryDirectory') {
                  return editorCache!.path;
                }
                throw PlatformException(code: 'unexpected_path_call');
              },
            );
        addTearDown(() async {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(
                const MethodChannel('plugins.flutter.io/path_provider'),
                null,
              );
          await tester.runAsync(() async {
            final ownedCache = editorCache!;
            if (await ownedCache.exists()) {
              await ownedCache.delete(recursive: true);
            }
          });
        });
      }
      final container = ProviderContainer(
        overrides: [
          supabaseClientProvider.overrideWithValue(client),
          chatMediaSupportedProvider.overrideWith((_) async => true),
          // Only the OS picker is replaced. Auth, media validation, selection and
          // preview state use production implementations and a transport fixture.
          chatAttachmentPickerProvider.overrideWithValue(
            (kind) async => kind == 0
                ? [
                    for (final name in ['first.png', 'second.png'])
                      XFile.fromData(
                        bytes,
                        name: name,
                        path: "/synthetic/$name",
                        mimeType: 'image/png',
                      ),
                  ]
                : [
                    XFile.fromData(
                      Uint8List.fromList([37, 80, 68, 70]),
                      name: 'notes.pdf',
                      path: '/synthetic/notes.pdf',
                      mimeType: 'application/pdf',
                    ),
                  ],
          ),
        ],
      );
      await tester.runAsync(() async {
        await recoverFeedUser(client, firstFeedUser);
        await waitForFeedIdentity(container, firstFeedUser);
      });
      final capture = GlobalKey();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TranslationProvider(
            child: RepaintBoundary(
              key: capture,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
                locale: locale.flutterLocale,
                supportedLocales: AppLocaleUtils.supportedLocales,
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!,
                ),
                home: const Scaffold(
                  body: ChatMediaComposerButton(conversationId: 'conversation'),
                ),
              ),
            ),
          ),
        ),
      );
      try {
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(t.messaging.media.attach));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('chat-attach-media')));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pumpAndSettle();
        final screen = find.byKey(const ValueKey('chat-media-preview-screen'));
        expect(screen, findsOneWidget);
        expect(tester.getSize(screen).width, width);
        expect(tester.getSize(screen).height, height);
        final canvas = find.byKey(const ValueKey('chat-preview-canvas'));
        final strip = find.byKey(const ValueKey('chat-preview-filmstrip'));
        expect(tester.getSize(canvas).height, greaterThan(height * .25));
        expect(
          tester.getBottomLeft(canvas).dy,
          lessThan(tester.getTopLeft(strip).dy),
        );
        expect(
          find.byKey(const ValueKey('chat-preview-thumbnail-1')),
          findsOneWidget,
        );
        await tester.tap(find.byTooltip(t.messaging.media.limits));
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.textContaining(t.messaging.media.limits),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await tester.tap(find.text(t.shared.close));
        await tester.pumpAndSettle();
        final caption = find.byKey(const ValueKey('chat-preview-caption'));
        await tester.enterText(caption, 'Preview draft');
        tester.view.viewInsets = const FakeViewPadding(bottom: 280);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          tester
              .getBottomLeft(find.byKey(const ValueKey('chat-preview-send')))
              .dy,
          lessThanOrEqualTo(height - 280),
        );
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
        tester.testTextInput.hide();
        await tester.tap(
          find.byKey(const ValueKey('chat-preview-thumbnail-1')),
        );
        await tester.pumpAndSettle();
        expect(find.text('second.png'), findsOneWidget);
        expect(find.text('Preview draft'), findsOneWidget);
        expect(tester.takeException(), isNull);
        for (final image
            in tester.widgetList<Image>(find.byType(Image)).toList()) {
          await tester.runAsync(
            () => precacheImage(image.image, tester.element(screen)),
          );
        }
        await tester.pumpAndSettle();
        final evidence = Platform.environment['HORUS_VISUAL_EVIDENCE'];
        if (evidence != null) {
          await tester.runAsync(() async {
            final boundary =
                capture.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final image = await boundary.toImage();
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            await File(
              '$evidence/selection-${width.toInt()}.png',
            ).writeAsBytes(png!.buffer.asUint8List());
            image.dispose();
          });
        }
        File? editedFile;
        if (editorCache != null) {
          await tester.tap(
            find.byKey(const ValueKey('chat-preview-edit-image')),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const ValueKey('chat-image-mirror')));
          final undo = find.byKey(const ValueKey('chat-image-undo'));
          // The native codec needs the real event loop; fake-time settling can
          // otherwise spin forever on its loading indicator under CPU load.
          final deadline = Stopwatch()..start();
          while (tester.widget<IconButton>(undo).onPressed == null &&
              deadline.elapsed < const Duration(seconds: 10)) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 20)),
            );
            await tester.pump();
          }
          expect(
            tester.widget<IconButton>(undo).onPressed,
            isNotNull,
            reason: 'Mirror must finish and publish an undoable image edit',
          );
          expect(find.byType(LinearProgressIndicator), findsNothing);
          await tester.pumpAndSettle();
          expect(
            tester.getCenter(find.byType(Image).last).dx,
            closeTo(width / 2, .5),
            reason: 'The editor canvas stays centered across the full window',
          );
          if (evidence != null) {
            for (final image
                in tester.widgetList<Image>(find.byType(Image)).toList()) {
              await tester.runAsync(
                () => precacheImage(
                  image.image,
                  tester.element(
                    find.byKey(const ValueKey('chat-image-apply')),
                  ),
                ),
              );
            }
            await tester.pumpAndSettle();
            await tester.runAsync(() async {
              final boundary =
                  capture.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary;
              final image = await boundary.toImage();
              final png = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              await File(
                '$evidence/editor-1440.png',
              ).writeAsBytes(png!.buffer.asUint8List());
              image.dispose();
            });
          }
          await tester.runAsync(() async {
            await tester.tap(find.byKey(const ValueKey('chat-image-apply')));
            await Future<void>.delayed(const Duration(milliseconds: 300));
          });
          // File I/O must run on the real event loop between route frames.
          for (var attempt = 0; attempt < 40; attempt++) {
            await tester.pump(const Duration(milliseconds: 100));
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 50)),
            );
            if (find.byType(LinearProgressIndicator).evaluate().isEmpty) break;
          }
          expect(find.byType(LinearProgressIndicator), findsNothing);
          await tester.pumpAndSettle();
          final prepared = (await tester.runAsync(
            () => editorCache!
                .list(recursive: true)
                .where((entry) => entry is File && entry.path.endsWith('.png'))
                .toList(),
          ))!;
          expect(
            prepared,
            hasLength(1),
            reason:
                'Apply creates exactly one real account-owned upload source',
          );
          editedFile = File(prepared.single.path);
          expect(
            editedFile.path,
            contains('/horus-chat-media/$firstFeedUser/'),
          );
          final editedBytes = (await tester.runAsync(editedFile.readAsBytes))!;
          expect(editedBytes, isNot(orderedEquals(bytes)));
          expect(find.text('Preview draft'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
        await tester.tap(find.byKey(const ValueKey('chat-preview-discard')));
        if (editedFile != null) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)),
          );
          for (var attempt = 0; attempt < 40; attempt++) {
            await tester.pump();
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 50)),
            );
            if (await tester.runAsync(editedFile.exists) == false) break;
          }
          expect(
            await tester.runAsync(editedFile.exists),
            isFalse,
            reason: 'Discard releases only the edited owned temporary source',
          );
        }
        await tester.pumpAndSettle();
        expect(find.text('first.png'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('chat-preview-thumbnail-1')),
          findsNothing,
        );
        await tester.tap(find.byKey(const ValueKey('chat-preview-add')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.messaging.media.documents));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('chat-preview-thumbnail-1')),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const ValueKey('chat-preview-thumbnail-1')),
        );
        await tester.pumpAndSettle();
        expect(find.text('notes.pdf'), findsOneWidget);
        expect(find.text('Preview draft'), findsOneWidget);
        await tester.runAsync(() async {
          await recoverFeedUser(client, secondFeedUser);
          await waitForFeedIdentity(container, secondFeedUser);
        });
        await tester.pumpAndSettle();
        expect(find.text('notes.pdf'), findsNothing);
        expect(find.text('Preview draft'), findsNothing);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(screen, findsNothing);

        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await tester.runAsync(client.dispose);
      }
    });
  }
}
