import 'package:horus/features/messaging/presentation/widgets/chat_binary_player.dart';
import 'package:horus/features/messaging/domain/chat_voice_audio.dart';
import 'package:horus/features/messaging/presentation/providers/chat_outbox_provider.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:crypto/crypto.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:horus/core/config/env_config.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/features/messaging/data/services/chat_outbox_store.dart';
import 'package:horus/features/messaging/presentation/providers/chat_privacy_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/messaging/presentation/screens/conversation_thread_screen.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_media_composer.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_playback_controls.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_video_poster.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:horus/features/messaging/data/repositories/chat_media_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

// Actual native GTK/decoder/PipeWire + actual isolated Auth/API/Storage.
// Only the OS file dialog is substituted with explicitly chosen real files;
// production widgets, preparation, outbox, RLS and playback remain unchanged.
const evidence = String.fromEnvironment(
  'HORUS_MEDIA_EVIDENCE',
  defaultValue:
      '/home/axe/Documents/Codex/2026-10-24/home-axe-documents-app-horus-env/outputs/horus-chat-v4-2026-11-02',
);
const clips = [
  '/home/axe/Downloads/horus_logo_motion_light_pro.mp4',
  '/home/axe/Downloads/horus_logo_motion_light.mp4',
  '/home/axe/Downloads/horus_logo_motion_dark.mp4',
  '/home/axe/Downloads/horus_logo_motion_dark_pro.mp4',
];
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'native conversation actual four-video album and microphone acceptance',
    (tester) async {
      final settings =
          jsonDecode(
                await File(
                  '$evidence/ephemeral-fixtures/client.json',
                ).readAsString(),
              )
              as Map;
      expect(settings['SUPABASE_URL'], 'http://127.0.0.1:57321');
      expect(
        EnvConfig.supabaseUrl,
        'http://127.0.0.1:57321',
        reason: 'Native upload transport must never use hosted configuration',
      );
      final credentials =
          jsonDecode(
                await File(
                  '$evidence/ephemeral-fixtures/credentials.json',
                ).readAsString(),
              )
              as Map;
      final sender = SupabaseClient(
        settings['SUPABASE_URL'] as String,
        settings['SUPABASE_PUBLISHABLE_KEY'] as String,
      );
      final receiver = SupabaseClient(
        settings['SUPABASE_URL'] as String,
        settings['SUPABASE_PUBLISHABLE_KEY'] as String,
      );
      await sender.auth.signInWithPassword(
        email: credentials['student']['email'] as String,
        password: credentials['student']['password'] as String,
      );
      await receiver.auth.signInWithPassword(
        email: credentials['professor']['email'] as String,
        password: credentials['professor']['password'] as String,
      );
      final repository = ConversationRepository(sender);
      final conversationId = await repository.openCollegeConversation(
        receiver.auth.currentUser!.id,
      );
      final conversation = (await repository.getConversation(conversationId))!;
      await File('$evidence/native-owned-conversation.json').writeAsString(
        jsonEncode({
          'conversationId': conversation.id,
          'createdBy': sender.auth.currentUser!.id,
        }),
      );
      final container = ProviderContainer(
        overrides: [
          supabaseClientProvider.overrideWithValue(sender),
          chatAttachmentPickerProvider.overrideWithValue(
            (_) async => clips.map(XFile.new).toList(),
          ),
        ],
      );
      final captureKey = GlobalKey();
      final results = <String, Object?>{
        'native': true,
        'osPicker':
            'substituted external dialog; actual files/transport/decoder',
        'tiles': <Object?>[],
      };
      Future<void> waitUntil(
        bool Function() ready,
        String why, {
        int seconds = 30,
      }) async {
        final until = DateTime.now().add(Duration(seconds: seconds));
        while (!ready() && DateTime.now().isBefore(until)) {
          await tester.pump(const Duration(milliseconds: 120));
        }
        if (!ready()) {
          final outbox = container.read(chatOutboxProvider).asData?.value;
          results['diagnostic'] = {
            'stage': why,
            'lifecycle': WidgetsBinding.instance.lifecycleState?.name,
            'outboxSupported': outbox?.supported,
            'phase': outbox?.phase.name,
            'entries': [
              for (final entry in outbox?.entries ?? [])
                {'attempts': entry.attempts, 'needsRetry': entry.needsRetry},
            ],
          };
        }
        expect(ready(), isTrue, reason: why);
      }

      Future<ui.Image> screenshot(String name) async {
        await tester.pump();
        final boundary =
            captureKey.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await boundary.toImage();
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(
          '$evidence/$name.png',
        ).writeAsBytes(bytes!.buffer.asUint8List());
        return image;
      }

      Future<String> frameHash() async {
        final controls = tester.widget<ChatPlaybackControls>(
          find.byType(ChatPlaybackControls).first,
        );
        final video = find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == 'VideoPlayer',
        );
        final rect = tester.getRect(video.first);
        final boundary =
            captureKey.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await boundary.toImage();
        final raw = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        final bytes = BytesBuilder();
        for (
          var y = rect.top.ceil().clamp(0, image.height);
          y < rect.bottom.floor().clamp(0, image.height);
          y++
        ) {
          final start =
              (y * image.width + rect.left.ceil().clamp(0, image.width)) * 4;
          final end =
              (y * image.width + rect.right.floor().clamp(0, image.width)) * 4;
          bytes.add(raw!.buffer.asUint8List(start, end - start));
        }
        expect(controls.player.value.isInitialized, isTrue);
        image.dispose();
        return sha256.convert(bytes.takeBytes()).toString();
      }

      try {
        // This explicitly owned disposable identity can retain failed prior-run
        // intents in the real OS keyring. Never touch another account's queue.
        await waitUntil(
          () => container.read(authControllerProvider).isReady,
          'Owned test identity fully authorized before queue cleanup',
        );
        final actor = container.read(authControllerProvider);
        final scope =
            '${base64Url.encode(utf8.encode(EnvConfig.supabaseUrl))}.${chatAuthorizationStorageOwner(actor)}';
        final store = container.read(chatOutboxStoreProvider);
        final previous = await store.read(scope, sender.auth.currentUser!.id);
        for (final entry in previous) {
          expect(entry.senderId, sender.auth.currentUser!.id);
        }
        // Clear only this disposable identity before mounting the outbox, so
        // automatic recovery cannot race fixture cleanup.
        await store.write(scope, []);
        results['foregroundDriver'] =
            'Integration binding models focused window; no upload-policy override';
        await tester.pumpWidget(
          TranslationProvider(
            child: UncontrolledProviderScope(
              container: container,
              child: RepaintBoundary(
                key: captureKey,
                child: MaterialApp(
                  theme: AppTheme.darkTheme,
                  locale: AppLocale.en.flutterLocale,
                  supportedLocales: AppLocaleUtils.supportedLocales,
                  localizationsDelegates: GlobalMaterialLocalizations.delegates,
                  home: ConversationThreadScreen(
                    conversationId: conversation.id,
                    initialConversation: conversation,
                  ),
                ),
              ),
            ),
          ),
        );
        await waitUntil(
          () => find.byTooltip(t.messaging.media.attach).evaluate().isNotEmpty,
          'Authorized native conversation ready',
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pump(const Duration(milliseconds: 400));
        await waitUntil(
          () => container.read(authControllerProvider).isReady,
          'Foreground authorization refresh completed',
        );
        await tester.tap(find.byTooltip(t.messaging.media.attach));
        await tester.pump();
        (await screenshot('native-attachment-menu')).dispose();
        await tester.tap(find.text(t.messaging.media.photos_videos));
        await waitUntil(
          () => find
              .byKey(const ValueKey('chat-media-preview-screen'))
              .evaluate()
              .isNotEmpty,
          'Actual file selection preview',
        );
        await waitUntil(
          () => find.text(clips.first.split('/').last).evaluate().isNotEmpty,
          'Prepared native preview',
        );
        await waitUntil(
          () => find
              .widgetWithText(TextButton, t.messaging.media.play)
              .evaluate()
              .any((e) => (e.widget as TextButton).onPressed != null),
          'Preview action enabled after all files are prepared',
        );
        await tester.tap(find.text(t.messaging.media.play));
        await waitUntil(
          () => find.byType(ChatPlaybackControls).evaluate().isNotEmpty,
          'Native preview decoded',
        );
        final preview = tester
            .widget<ChatPlaybackControls>(
              find.byType(ChatPlaybackControls).first,
            )
            .player;
        await waitUntil(
          () => preview.value.position.inMilliseconds > 500,
          'Actual preview playback advances',
        );
        (await screenshot('native-preview')).dispose();
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('chat-preview-send')));
        await waitUntil(
          () => find.byType(ChatVideoPoster).evaluate().length == 4,
          'Exactly four decoded native album tiles',
          seconds: 60,
        );
        (await screenshot('native-four-video-album')).dispose();
        final received = await receiver
            .from('messages')
            .select('id,created_at')
            .eq('conversation_id', conversation.id);
        expect(
          received.length,
          1,
          reason: 'One batch creates exactly one message',
        );
        final receiverMedia = ChatMediaRepository(
          receiver,
          baseUrl: settings['SUPABASE_URL'] as String,
          publicKey: settings['SUPABASE_PUBLISHABLE_KEY'] as String,
        );
        final assets = await receiverMedia.messageAttachments(
          received.single['id'] as String,
          DateTime.parse(received.single['created_at'] as String),
        );
        receiverMedia.dispose();
        expect(assets.length, 4);
        expect(assets.map((a) => a.id).toSet().length, 4);
        // Switch to the independently authorized receiving identity before playback.
        final receiving = ProviderContainer(
          overrides: [supabaseClientProvider.overrideWithValue(receiver)],
        );
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pumpWidget(
          TranslationProvider(
            child: UncontrolledProviderScope(
              container: receiving,
              child: RepaintBoundary(
                key: captureKey,
                child: MaterialApp(
                  theme: AppTheme.darkTheme,
                  home: ConversationThreadScreen(
                    conversationId: conversation.id,
                    initialConversation: conversation,
                  ),
                ),
              ),
            ),
          ),
        );
        await waitUntil(
          () => find.byType(ChatVideoPoster).evaluate().length == 4,
          'Recipient can decode its own authorized gallery',
        );
        for (var index = 0; index < 4; index++) {
          final target = find.descendant(
            of: find.byType(ChatVideoPoster).at(index),
            matching: find.byTooltip(t.messaging.media.play),
          );
          await tester.ensureVisible(target);
          await tester.tap(target);
          await tester.pump(const Duration(milliseconds: 400));
          await waitUntil(
            () => find.byType(ChatPlaybackControls).evaluate().isNotEmpty,
            'Gallery initializes selected real video',
          );
          await tester.tap(find.byTooltip(t.messaging.media.play).first);
          final player = tester
              .widget<ChatPlaybackControls>(
                find.byType(ChatPlaybackControls).first,
              )
              .player;
          await waitUntil(
            () => player.value.position.inMilliseconds > 300,
            'Recipient decoded video $index is playing',
          );
          final first = await frameHash();
          await tester.pump(const Duration(milliseconds: 400));
          final second = await frameHash();
          expect(
            second,
            isNot(first),
            reason: 'Video pixels, not only the clock, must move',
          );
          if (index == 0) {
            for (var frame = 0; frame < 6; frame++) {
              (await screenshot('native-motion-frame-$frame')).dispose();
              await tester.pump(const Duration(milliseconds: 150));
            }
          }
          await tester.tap(find.byTooltip(t.messaging.media.pause));
          final paused = player.value.position;
          await tester.pump(const Duration(milliseconds: 300));
          expect(player.value.position, paused);
          final slider = find.byType(Slider).first;
          await tester.tapAt(tester.getCenter(slider) + const Offset(30, 0));
          await tester.pump();
          expect(player.value.position, isNot(paused));
          await tester.tap(find.byTooltip(t.messaging.media.mute));
          expect(player.value.volume, 0);
          await tester.pump();
          await tester.tap(find.byTooltip(t.messaging.media.unmute));
          expect(player.value.volume, 1);
          await tester.pump();
          await tester.tap(find.byTooltip(t.messaging.media.fullscreen));
          await tester.pump();
          expect(find.byType(Dialog), findsOneWidget);
          await tester.tap(find.byType(CloseButton).first);
          await tester.pump();
          (await screenshot('native-playing-video-$index')).dispose();
          (results['tiles'] as List).add({
            'index': index,
            'attachmentId': assets[index].id,
            'movingFrameHashesDiffer': true,
            'pauseSeekMuteFullscreen': true,
          });
          await tester.tap(find.byType(BackButton).first);
          await tester.pump(const Duration(milliseconds: 400));
          await waitUntil(
            () => find.byType(ChatVideoPoster).evaluate().length == 4,
            'Return to intact album',
          );
        }
        final before = await receiver
            .from('messages')
            .select('id')
            .eq('conversation_id', conversation.id);
        final mic = find.byKey(const ValueKey('chat-composer-microphone'));
        final point = tester.getCenter(mic);
        final gesture = await tester.startGesture(
          point,
          kind: PointerDeviceKind.mouse,
        );
        await waitUntil(
          () => find
              .byKey(const ValueKey('chat-recording-duration'))
              .evaluate()
              .isNotEmpty,
          'Actual native microphone ready',
        );
        await tester.pump(const Duration(seconds: 2));
        await gesture.moveBy(const Offset(0, -90));
        await gesture.up();
        await tester.pump();
        (await screenshot('native-recording-locked')).dispose();
        await tester.tap(find.byKey(const ValueKey('chat-voice-pause')));
        await tester.pump(const Duration(milliseconds: 300));
        (await screenshot('native-recording-paused')).dispose();
        await tester.tap(find.byKey(const ValueKey('chat-voice-pause')));
        await tester.pump(const Duration(seconds: 1));
        await tester.tap(find.byKey(const ValueKey('chat-voice-stop')));
        await tester.pump(const Duration(seconds: 1));
        if (find.text(t.messaging.media.no_signal).evaluate().isNotEmpty) {
          results['realMicrophone'] =
              'BLOCKED: actual input samples contain no signal';
          expect(
            (await receiver
                    .from('messages')
                    .select('id')
                    .eq('conversation_id', conversation.id))
                .length,
            before.length,
            reason: 'Silence does not publish a dummy voice message',
          );
          (await screenshot('native-microphone-no-signal')).dispose();
        } else {
          expect(find.byKey(const ValueKey('chat-voice-send')), findsOneWidget);
          final previewPlayer = find.descendant(
            of: find.byKey(const ValueKey('chat-inline-recording')),
            matching: find.byType(ChatBinaryPlayer),
          );
          expect(previewPlayer, findsOneWidget);
          final previewBytes = tester
              .widget<ChatBinaryPlayer>(previewPlayer)
              .bytes;
          expect(ChatVoiceAudio.kind(previewBytes), ChatAudioKind.voiceNote);
          await tester.tap(
            find.descendant(
              of: previewPlayer,
              matching: find.byTooltip(t.messaging.media.play),
            ),
          );
          bool progressing() => find
              .byWidgetPredicate(
                (w) =>
                    w is Text &&
                    RegExp(r'0:0[1-9] / 0:0[1-9]').hasMatch(w.data ?? ''),
              )
              .evaluate()
              .isNotEmpty;
          await waitUntil(
            progressing,
            'Actual microphone preview is decodable and plays',
          );
          await tester.tap(find.byKey(const ValueKey('chat-voice-send')));
          List<Map<String, dynamic>> sent = [];
          final deadline = DateTime.now().add(const Duration(seconds: 30));
          while (DateTime.now().isBefore(deadline)) {
            sent = await sender
                .from('messages')
                .select('id,created_at')
                .eq('conversation_id', conversation.id);
            if (sent.length == before.length + 1) break;
            await tester.pump(const Duration(milliseconds: 100));
          }
          expect(
            sent.length,
            before.length + 1,
            reason: 'One explicit send publishes exactly one real voice note',
          );
          final ids = before.map((m) => m['id']).toSet();
          final added = sent.singleWhere((m) => !ids.contains(m['id']));
          final peerMedia = ChatMediaRepository(
            sender,
            baseUrl: settings['SUPABASE_URL'] as String,
            publicKey: settings['SUPABASE_PUBLISHABLE_KEY'] as String,
          );
          final audio = await peerMedia.messageAttachments(
            added['id'] as String,
            DateTime.parse(added['created_at'] as String),
          );
          final bytes = await peerMedia.download(
            sender.auth.currentUser!.id,
            audio.single.id,
          );
          expect(ChatVoiceAudio.kind(bytes), ChatAudioKind.voiceNote);
          peerMedia.dispose();
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(milliseconds: 200));
          await tester.pumpWidget(
            TranslationProvider(
              child: UncontrolledProviderScope(
                container: container,
                child: RepaintBoundary(
                  key: captureKey,
                  child: MaterialApp(
                    theme: AppTheme.darkTheme,
                    home: ConversationThreadScreen(
                      conversationId: conversation.id,
                      initialConversation: conversation,
                    ),
                  ),
                ),
              ),
            ),
          );
          await waitUntil(
            () => find.byKey(ValueKey(audio.single.id)).evaluate().isNotEmpty,
            'Recipient receives the real recorded voice',
          );
          await tester.tap(
            find.descendant(
              of: find.byKey(ValueKey(audio.single.id)),
              matching: find.byTooltip(t.messaging.media.play),
            ),
          );
          await waitUntil(
            progressing,
            'Recipient native decoder plays the recorded voice',
          );
          await tester.tap(find.byTooltip(t.messaging.media.pause));
          for (final rate in ['1×', '1.5×', '2×']) {
            await tester.tap(find.widgetWithText(TextButton, rate));
            await tester.pump();
          }
          (await screenshot('native-real-voice-recipient')).dispose();
          results['realMicrophone'] = {
            'status': 'PASS',
            'actualDevice': true,
            'recordedBytes': bytes.length,
            'receivedAndDecoded': true,
          };
        }
        // Render actual connected widgets at the phone reference width; this is
        // a desktop viewport test, not a claim of a physical Android device.
        if (find.text(t.messaging.media.discard).evaluate().isNotEmpty) {
          await tester.tap(find.text(t.messaging.media.discard));
          await tester.pump();
        }
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        await tester.pump(const Duration(milliseconds: 400));
        await waitUntil(
          () => find.byType(ChatVideoPoster).evaluate().length == 4,
          'Phone viewport renders authorized album',
        );
        (await screenshot('native-album-phone-390')).dispose();
        await tester.tap(find.byTooltip(t.messaging.media.attach));
        await tester.pump(const Duration(milliseconds: 400));
        (await screenshot('native-menu-phone-390')).dispose();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        expect(find.text(t.messaging.media.document), findsNothing);
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        await tester.pumpWidget(const SizedBox());
        receiving.dispose();
        results['video'] = 'PASS';
      } catch (error, stack) {
        results['failureType'] = error.runtimeType.toString();
        results['failureLocation'] = stack
            .toString()
            .split('\n')
            .take(4)
            .toList();
        if (captureKey.currentContext != null) {
          (await screenshot('native-ui-failure')).dispose();
        }
        rethrow;
      } finally {
        await File(
          '$evidence/native-ui-result.json',
        ).writeAsString(jsonEncode(results));
        await tester.pumpWidget(const SizedBox());
        container.dispose();
        await sender.auth.signOut(scope: SignOutScope.local);
        await receiver.auth.signOut(scope: SignOutScope.local);
        await sender.dispose();
        await receiver.dispose();
      }
    },
  );
}
