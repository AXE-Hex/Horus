import 'dart:io';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/messaging/data/models/chat_attachment.dart';
import 'package:horus/features/messaging/presentation/providers/chat_media_provider.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_message_attachments.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import '../feed/support/feed_test_backend.dart';

// Read-model fixtures isolate layout/viewer behavior, not backend authorization.
// The real private Auth/Storage/media contract is exercised by browser/API tests.
void main() {
  setUpAll(() async {
    for (final (family, asset) in [
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
      ('Cairo', 'assets/fonts/Cairo-Regular.ttf'),
      ('Inter', 'assets/fonts/Inter-Regular.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });
  for (final (width, locale, scale, count) in [
    (320.0, AppLocale.ar, 2.0, 2),
    (768.0, AppLocale.en, 1.5, 2),
    (1440.0, AppLocale.en, 1.0, 2),
    (390.0, AppLocale.en, 2.0, 7),
    (600.0, AppLocale.en, 1.5, 1),
    (1024.0, AppLocale.ar, 1.0, 4),
    (768.0, AppLocale.en, 1.0, 3),
    (390.0, AppLocale.ar, 1.0, 5),
    (1440.0, AppLocale.en, 1.0, 13),
  ]) {
    testWidgets(
      'grouped $count images and document/audio rows fit $width and open real gallery',
      (tester) async {
        tester.view.physicalSize = Size(width, 1200);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.runAsync(() => LocaleSettings.setLocale(locale));
        addTearDown(() => LocaleSettings.setLocale(AppLocale.en));
        final bytes = (await tester.runAsync(
          () => File('assets/images/Logo_dark.png').readAsBytes(),
        ))!;
        final backend = FeedTestBackend()..grantMessaging = true;
        final client = (await tester.runAsync(
          () async => backend.createClient(),
        ))!;
        final container = (await tester.runAsync(
          () => feedTestContainer(client),
        ))!;
        final assets = [
          for (var i = 0; i < count; i++)
            ChatAttachment(
              id: i == 0
                  ? 'one'
                  : i == 1
                  ? 'two'
                  : 'image-$i',
              filename: i == 0
                  ? 'one.png'
                  : i == 1
                  ? 'two.png'
                  : 'image-$i.png',
              mimeType: 'image/png',
              byteCount: 100,
            ),
          const ChatAttachment(
            id: 'document',
            filename: 'notes.pdf',
            mimeType: 'application/pdf',
            byteCount: 100,
          ),
          const ChatAttachment(
            id: 'audio',
            filename: 'lecture.wav',
            mimeType: 'audio/wav',
            byteCount: 32044,
            durationMs: 2000,
          ),
        ];
        final view = ProviderContainer(
          parent: container,
          overrides: [
            chatMediaSupportedProvider.overrideWith((ref) async => true),
            chatAttachmentIndexProvider.overrideWith(
              (ref, conversation) async => {'message': assets},
            ),
            chatAttachmentBytesProvider.overrideWith((ref, id) async => bytes),
          ],
        );
        final message = MessageRecord(
          id: 'message',
          conversationId: 'conversation',
          senderId: firstFeedUser,
          content: 'Media',
          status: MessageStatus.read,
          isEdited: false,
          createdAt: DateTime.utc(2026),
        );
        final captureKey = GlobalKey();
        try {
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: view,
              child: TranslationProvider(
                child: MaterialApp(
                  theme: AppTheme.darkTheme,
                  locale: locale.flutterLocale,
                  supportedLocales: AppLocaleUtils.supportedLocales,
                  localizationsDelegates: GlobalMaterialLocalizations.delegates,
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: TextScaler.linear(scale)),
                    child: child!,
                  ),
                  home: Scaffold(
                    body: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: RepaintBoundary(
                            key: captureKey,
                            child: ChatMessageAttachments(message: message),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('notes.pdf'), findsOneWidget);
          expect(find.text('lecture.wav'), findsOneWidget);
          expect(find.text(t.messaging.media.not_scanned), findsOneWidget);
          final images = find.byType(Image);
          expect(images, findsNWidgets(count > 4 ? 4 : count));
          if (count > 4) expect(find.text('+${count - 4}'), findsOneWidget);
          if (count == 3) {
            expect(
              tester.getTopLeft(images.first).dy,
              lessThan(tester.getTopLeft(images.at(1)).dy),
            );
            expect(
              tester.getSize(images.first).width,
              greaterThan(tester.getSize(images.at(1)).width),
            );
            expect(
              tester.getTopLeft(images.at(1)).dy,
              tester.getTopLeft(images.at(2)).dy,
            );
          } else if (count > 1) {
            expect(
              tester.getTopLeft(images.first).dy,
              tester.getTopLeft(images.at(1)).dy,
            );
          }
          final evidence = Platform.environment['HORUS_VISUAL_EVIDENCE'];
          if (evidence != null) {
            await tester.runAsync(() async {
              final boundary =
                  captureKey.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary;
              final image = await boundary.toImage();
              final png = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              await File(
                '$evidence/collage-$count-${width.toInt()}.png',
              ).writeAsBytes(png!.buffer.asUint8List());
              image.dispose();
            });
          }
          await tester.tap(images.first);
          await tester.pumpAndSettle();
          expect(find.text('one.png'), findsOneWidget);
          expect(
            find.text('1 / $count'),
            count > 1 ? findsOneWidget : findsNothing,
          );
          if (count > 1) {
            await tester.tap(find.byTooltip(t.extracted.next));
            await tester.pumpAndSettle();
            expect(find.text('two.png'), findsOneWidget);
            expect(find.text('2 / $count'), findsOneWidget);
          }
          await tester.tap(find.byType(BackButton));
          await tester.pumpAndSettle();
          expect(find.text('notes.pdf'), findsOneWidget);
          expect(tester.takeException(), isNull);
        } finally {
          await tester.pumpWidget(const SizedBox.shrink());
          view.dispose();
          container.dispose();
          await tester.runAsync(client.dispose);
        }
      },
    );
  }
}
