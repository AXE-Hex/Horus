import 'package:horus/features/messaging/domain/chat_voice_audio.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/messaging/data/models/chat_attachment.dart';
import 'package:horus/features/messaging/data/repositories/chat_media_repository.dart';
import 'package:horus/features/messaging/data/services/chat_local_media_file.dart';
import 'package:horus/features/messaging/data/services/chat_voice_capture.dart';
import 'package:horus/features/messaging/presentation/providers/chat_outbox_provider.dart';
import 'package:horus/features/messaging/presentation/providers/chat_privacy_provider.dart';
import 'package:horus/features/messaging/presentation/providers/chat_voice_provider.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_voice_recorder.dart';
import 'package:http/http.dart' as http;
import '../feed/support/feed_test_backend.dart';
import 'support/chat_platform_fixture.dart';

// Only hardware and transport are simulated; controller, file preparation,
// encrypted-store contract, explicit send and account checks are production code.
class _Capture implements ChatVoiceCapture {
  Completer<void>? permission;
  bool denied = false;
  bool paused = false;
  final levelController = StreamController<double>.broadcast();
  @override
  Stream<double> get levels => levelController.stream;
  @override
  Future<void> pause() async {
    paused = true;
  }

  @override
  Future<void> resume() async {
    paused = false;
  }

  bool disposed = false;
  int releases = 0;
  int stops = 0;
  late void Function(Duration) tick;
  @override
  Future<void> start(
    void Function(Duration) duration,
    void Function() limit,
  ) async {
    tick = duration;
    await permission?.future;
    if (denied) {
      throw const ChatVoiceCaptureException(ChatVoiceFailure.permissionDenied);
    }
  }

  @override
  Future<ChatLocalMediaHandle> stop() async {
    stops++;
    return ChatLocalMediaHandle(
      file: XFile.fromData(
        ChatVoiceAudio.encode(Uint8List(32000)..[0] = 1),
        name: 'voice.wav',
        path: '/synthetic/voice.wav',
        mimeType: 'audio/wav',
      ),
      release: () async {
        releases++;
      },
    );
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    if (!levelController.isClosed) await levelController.close();
  }
}

class _Backend extends FeedTestBackend {
  _Backend() {
    grantMessaging = true;
  }
  @override
  Future<http.Response> respond(http.Request request) async {
    if (request.url.path.endsWith('/rpc/chat_outbox_supported')) {
      return http.Response(
        jsonEncode(true),
        200,
        request: request,
        headers: {'content-type': 'application/json'},
      );
    }
    return super.respond(request);
  }
}

class _HeldUpload extends ChatMediaRepository {
  _HeldUpload(super.client);
  int uploads = 0;
  @override
  Future<bool> supported() async => true;
  @override
  Future<ChatPendingAttachment> upload({
    required String owner,
    required String conversationId,
    required ChatPendingAttachment attachment,
    required Future<void> abort,
    required Future<void> Function(ChatPendingAttachment) onCheckpoint,
    required void Function(double) onProgress,
  }) async {
    uploads++;
    await abort;
    throw http.RequestAbortedException();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(installChatPlatformFixture);
  for (final (scenario, width, scale, locale) in [
    ('cancel', 320.0, 2.0, AppLocale.ar),
    ('lock-preview', 390.0, 2.0, AppLocale.en),
    ('release-preview', 768.0, 1.5, AppLocale.ar),
    ('locked-preview-send', 1440.0, 1.0, AppLocale.en),
    ('preview-send', 320.0, 2.0, AppLocale.en),
  ]) {
    testWidgets(
      'held microphone $scenario preserves explicit recording intent',
      (tester) async {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.runAsync(() => LocaleSettings.setLocale(locale));
        addTearDown(() => LocaleSettings.setLocale(AppLocale.en));
        final backend = _Backend();
        final client = (await tester.runAsync(
          () async => backend.createClient(),
        ))!;
        final capture = _Capture();
        final media = _HeldUpload(client);
        final container = ProviderContainer(
          overrides: [
            supabaseClientProvider.overrideWithValue(client),
            chatVoiceCaptureFactoryProvider.overrideWithValue((_) => capture),
            chatMediaRepositoryProvider.overrideWithValue(media),
          ],
        );
        await tester.runAsync(() async {
          await recoverFeedUser(client, firstFeedUser);
          await waitForFeedIdentity(container, firstFeedUser);
        });
        final actor = container.read(authControllerProvider);
        final provider = chatVoiceProvider((
          chatAuthorizationStorageOwner(actor),
          'conversation',
        ));
        final subscription = container.listen(provider, (_, _) {});
        try {
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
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
                    body: Align(
                      alignment: Alignment.bottomCenter,
                      child: ChatInlineVoiceComposer(
                        conversationId: 'conversation',
                        builder: (microphone) => Row(
                          children: [
                            const Expanded(child: TextField()),
                            microphone,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final gesture = await tester.startGesture(
            tester.getCenter(
              find.byKey(const ValueKey('chat-composer-microphone')),
            ),
          );
          await tester.pumpAndSettle();
          capture.tick(const Duration(seconds: 2));
          await tester.pump();
          expect(
            find.byKey(const ValueKey('chat-inline-recording')),
            findsOneWidget,
          );
          expect(find.text('0:02'), findsOneWidget);
          if (width >= 768 && scale <= 1.5) {
            final cluster = find.byKey(
              const ValueKey('chat-recording-control-cluster'),
            );
            expect(tester.getSize(cluster).width, lessThanOrEqualTo(520));
            expect(tester.getSize(cluster).height, lessThanOrEqualTo(56));
          }

          expect(find.byType(AlertDialog), findsNothing);
          if (scenario == 'cancel') {
            await gesture.moveBy(
              Offset(locale == AppLocale.ar ? 100 : -100, 0),
            );
            await tester.pumpAndSettle();
            await gesture.up();
            await tester.runAsync(() async {
              for (
                var i = 0;
                i < 100 &&
                    container.read(provider).phase != ChatVoicePhase.idle;
                i++
              ) {
                await Future<void>.delayed(const Duration(milliseconds: 10));
              }
            });
            await tester.pumpAndSettle();
            expect(container.read(provider).phase, ChatVoicePhase.idle);
            expect(capture.disposed, isTrue);
            expect(media.uploads, 0);
          } else {
            if (scenario != 'release-preview') {
              await gesture.moveBy(const Offset(0, -90));
              await tester.pumpAndSettle();
              expect(container.read(provider).locked, isTrue);
            }
            await gesture.up();
            await tester.pumpAndSettle();
            if (scenario == 'lock-preview' || scenario == 'preview-send') {
              expect(container.read(provider).phase, ChatVoicePhase.recording);
              await tester.tap(find.byKey(const ValueKey('chat-voice-stop')));
              await tester.pumpAndSettle();
              expect(container.read(provider).phase, ChatVoicePhase.preview);
              expect(media.uploads, 0);
              if (scenario == 'lock-preview') {
                await tester.tap(
                  find.byKey(const ValueKey('chat-voice-cancel')),
                );
                await tester.runAsync(() async {
                  for (var i = 0; i < 100 && capture.releases == 0; i++) {
                    await Future<void>.delayed(
                      const Duration(milliseconds: 10),
                    );
                  }
                });
                await tester.pumpAndSettle();
                expect(capture.releases, 1);
              } else {
                await tester.runAsync(
                  () => Future.wait([
                    container.read(provider.notifier).send(),
                    container.read(provider.notifier).send(),
                  ]),
                );
                await tester.pumpAndSettle();
                expect(container.read(provider).phase, ChatVoicePhase.idle);
                expect(
                  container.read(chatOutboxProvider).requireValue.entries,
                  hasLength(1),
                );
              }
            } else {
              if (scenario == 'locked-preview-send') {
                expect(
                  find.byKey(const ValueKey('chat-voice-send')),
                  findsNothing,
                );
                await tester.tap(
                  find.byKey(const ValueKey('chat-voice-pause')),
                );
                await tester.pumpAndSettle();
                expect(container.read(provider).phase, ChatVoicePhase.paused);
                expect(capture.paused, isTrue);
                await tester.tap(
                  find.byKey(const ValueKey('chat-voice-pause')),
                );
                await tester.pumpAndSettle();
                expect(
                  container.read(provider).phase,
                  ChatVoicePhase.recording,
                );
                expect(capture.paused, isFalse);
                capture.levelController.add(.7);
                await tester.pump();
                expect(container.read(provider).levels.last, .7);
                await tester.tap(find.byKey(const ValueKey('chat-voice-stop')));
                await tester.pumpAndSettle();
              }
              expect(container.read(provider).phase, ChatVoicePhase.preview);
              expect(media.uploads, 0, reason: 'Stopping must never send');
              await tester.tap(find.byKey(const ValueKey('chat-voice-send')));
              await tester.runAsync(() async {
                for (
                  var i = 0;
                  i < 200 &&
                      container.read(provider).phase != ChatVoicePhase.idle;
                  i++
                ) {
                  await Future<void>.delayed(const Duration(milliseconds: 10));
                }
              });
              await tester.pumpAndSettle();
              expect(container.read(provider).phase, ChatVoicePhase.idle);
              final queue = container
                  .read(chatOutboxProvider)
                  .requireValue
                  .entries;
              expect(queue, hasLength(1));
              expect(queue.single.attachments, hasLength(1));
              expect(queue.single.attachments.single.ownedSource, isTrue);
              expect(
                capture.releases,
                0,
                reason: 'The accepted durable outbox owns the source',
              );
            }
          }
          expect(
            find.byKey(const ValueKey('chat-composer-microphone')),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        } finally {
          await tester.pumpWidget(const SizedBox.shrink());
          subscription.close();
          container.dispose();
          await tester.runAsync(client.dispose);
        }
      },
    );
  }

  for (final scenario in [
    'permission-denied',
    'cancel-before-permission',
    'account-switch',
  ]) {
    test(
      'voice capture $scenario cannot publish stale private media',
      () async {
        final backend = _Backend();
        final client = backend.createClient();
        final capture = _Capture()..denied = scenario == 'permission-denied';
        if (!capture.denied) capture.permission = Completer<void>();
        final container = ProviderContainer(
          overrides: [
            supabaseClientProvider.overrideWithValue(client),
            chatVoiceCaptureFactoryProvider.overrideWithValue((_) => capture),
          ],
        );
        await recoverFeedUser(client, firstFeedUser);
        await waitForFeedIdentity(container, firstFeedUser);
        final actor = container.read(authControllerProvider);
        final provider = chatVoiceProvider((
          chatAuthorizationStorageOwner(actor),
          'conversation',
        ));
        final subscription = container.listen(provider, (_, _) {});
        try {
          final starting = container.read(provider.notifier).start();
          if (scenario == 'cancel-before-permission') {
            await container.read(provider.notifier).cancel();
          } else if (scenario == 'account-switch') {
            await recoverFeedUser(client, secondFeedUser);
            await waitForFeedIdentity(container, secondFeedUser);
          }
          capture.permission?.complete();
          await starting;
          expect(capture.disposed, isTrue);
          expect(
            container.read(provider).phase,
            scenario == 'permission-denied'
                ? ChatVoicePhase.error
                : ChatVoicePhase.idle,
          );
          expect(capture.stops, 0);
        } finally {
          subscription.close();
          container.dispose();
          await client.dispose();
        }
      },
    );
  }
}
