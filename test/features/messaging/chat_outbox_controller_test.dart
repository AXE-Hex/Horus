import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_outbox_panel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:horus/features/messaging/data/services/chat_local_draft.dart';
import 'package:horus/features/messaging/presentation/providers/chat_outbox_provider.dart';
import '../feed/support/feed_test_backend.dart';
import 'support/chat_platform_fixture.dart';

class _QueueBackend extends FeedTestBackend {
  _QueueBackend() {
    grantMessaging = true;
  }
  bool offline = true;
  Completer<void>? hold;
  final sends = <Map<String, dynamic>>[];
  @override
  Future<http.Response> respond(http.Request request) async {
    if (request.url.path.endsWith('/rpc/chat_outbox_supported')) {
      return http.Response(
        'true',
        200,
        request: request,
        headers: {'content-type': 'application/json'},
      );
    }
    if (request.url.path.endsWith('/rpc/send_chat_message_once')) {
      final body = Map<String, dynamic>.from(jsonDecode(request.body) as Map);
      sends.add(body);
      if (offline) throw http.ClientException('Synthetic offline transport');
      if (hold != null) await hold!.future;
      return http.Response(
        jsonEncode({
          'id': body['p_operation_id'],
          'conversation_id': body['p_conversation_id'],
          'sender_id': body['p_expected_actor'],
          'content': body['p_content'],
          'reply_to_id': body['p_reply_to_id'],
          'created_at': '2026-11-01T08:00:00Z',
          'status': 'sent',
        }),
        200,
        request: request,
        headers: {'content-type': 'application/json'},
      );
    }
    return super.respond(request);
  }
}

Future<void> _until(bool Function() ready) async {
  final limit = DateTime.now().add(const Duration(seconds: 5));
  while (!ready()) {
    if (DateTime.now().isAfter(limit)) {
      fail('Timed out waiting for outbox state');
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

ProviderSubscription<AsyncValue<ChatOutboxState>> _listen(
  ProviderContainer container,
) => container.listen(chatOutboxProvider, (_, _) {});

void main() {
  test(
    'offline explicit send survives recreation with the same operation; drafts are not sent',
    () async {
      final backend = _QueueBackend();
      final client = backend.createClient();
      var container = await feedTestContainer(client);
      var subscription = _listen(container);
      try {
        await container.read(chatOutboxProvider.future);
        await ChatLocalDraft().save(
          'draft-owner',
          'conversation',
          'Never sent draft',
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(backend.sends, isEmpty);
        await container
            .read(chatOutboxProvider.notifier)
            .enqueue(conversationId: 'conversation', content: 'Explicit send');
        await _until(
          () =>
              backend.sends.length == 1 &&
              container
                      .read(chatOutboxProvider)
                      .asData
                      ?.value
                      .sendingOperation ==
                  null,
        );
        final operation = backend.sends.single['p_operation_id'];
        expect(
          container
              .read(chatOutboxProvider)
              .requireValue
              .entries
              .single
              .content,
          'Explicit send',
        );
        subscription.close();
        container.dispose();
        backend.offline = false;
        container = await feedTestContainer(client);
        subscription = _listen(container);
        await container.read(chatOutboxProvider.future);
        await _until(
          () =>
              backend.sends.length == 2 &&
              container
                      .read(chatOutboxProvider)
                      .asData
                      ?.value
                      .entries
                      .isEmpty ==
                  true,
        );
        expect(backend.sends.last['p_operation_id'], operation);
        expect(
          await ChatLocalDraft().read('draft-owner', 'conversation'),
          'Never sent draft',
        );
      } finally {
        subscription.close();
        container.dispose();
        await client.dispose();
      }
    },
  );
  test(
    'late acknowledgement cannot display or remove another account queue',
    () async {
      final backend = _QueueBackend()
        ..offline = false
        ..hold = Completer<void>();
      final client = backend.createClient();
      final container = await feedTestContainer(client);
      final subscription = _listen(container);
      try {
        await container.read(chatOutboxProvider.future);
        await container
            .read(chatOutboxProvider.notifier)
            .enqueue(
              conversationId: 'conversation',
              content: 'First account private send',
            );
        await _until(() => backend.sends.length == 1);
        final operation = backend.sends.single['p_operation_id'];
        await recoverFeedUser(client, secondFeedUser);
        await waitForFeedIdentity(container, secondFeedUser);
        await container.read(chatOutboxProvider.future);
        backend.hold!.complete();
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(
          container.read(chatOutboxProvider).requireValue.entries,
          isEmpty,
        );
        expect(backend.sends, hasLength(1));
        expect(
          chatSecureStorageFixture.values.any(
            (raw) => raw.contains(operation as String),
          ),
          isTrue,
        );
        await recoverFeedUser(client, firstFeedUser);
        await waitForFeedIdentity(container, firstFeedUser);
        await container.read(chatOutboxProvider.future);
        await _until(
          () =>
              backend.sends.length == 2 &&
              container
                      .read(chatOutboxProvider)
                      .asData
                      ?.value
                      .entries
                      .isEmpty ==
                  true,
        );
        expect(backend.sends.last['p_operation_id'], operation);
        expect(
          backend.sends.every(
            (body) => body['p_expected_actor'] == firstFeedUser,
          ),
          isTrue,
        );
      } finally {
        if (!backend.hold!.isCompleted) backend.hold!.complete();
        subscription.close();
        container.dispose();
        await client.dispose();
      }
    },
  );
  test('secure persistence failure never starts a network send', () async {
    final backend = _QueueBackend()..offline = false;
    final client = backend.createClient();
    final container = await feedTestContainer(client);
    final subscription = _listen(container);
    try {
      await container.read(chatOutboxProvider.future);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
            (call) async {
              if (call.method == 'read') return null;
              throw PlatformException(
                code: 'synthetic_secure_storage_unavailable',
              );
            },
          );
      await expectLater(
        container
            .read(chatOutboxProvider.notifier)
            .enqueue(
              conversationId: 'conversation',
              content: 'Keep this draft',
            ),
        throwsA(isA<PlatformException>()),
      );
      expect(backend.sends, isEmpty);
      expect(container.read(chatOutboxProvider).requireValue.entries, isEmpty);
    } finally {
      subscription.close();
      container.dispose();
      await client.dispose();
    }
  });
  for (final rtl in [false, true]) {
    testWidgets(
      'pending outbox sheet hides private content after account switch RTL $rtl',
      (tester) async {
        tester.view.physicalSize = const Size(320, 700);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final backend = _QueueBackend();
        final client = (await tester.runAsync(
          () async => backend.createClient(),
        ))!;
        late ProviderContainer container;
        late ProviderSubscription<AsyncValue<ChatOutboxState>> subscription;
        await tester.runAsync(() async {
          container = await feedTestContainer(client);
          subscription = _listen(container);
          await container.read(chatOutboxProvider.future);
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await container
              .read(chatOutboxProvider.notifier)
              .enqueue(
                conversationId: 'conversation',
                content: 'Private queued draft · مسودة خاصة',
              );
          await _until(
            () =>
                backend.sends.length == 1 &&
                container
                        .read(chatOutboxProvider)
                        .requireValue
                        .sendingOperation ==
                    null,
          );
        });
        try {
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                theme: AppTheme.darkTheme,
                builder: (context, child) => Directionality(
                  textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                  child: MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: const TextScaler.linear(2)),
                    child: child!,
                  ),
                ),
                home: const Scaffold(
                  body: ChatOutboxPanel(conversationId: 'conversation'),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text(t.messaging.outbox_count(count: 1)));
          await tester.pumpAndSettle();
          expect(
            find.text('Private queued draft · مسودة خاصة'),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
          await tester.runAsync(() async {
            await recoverFeedUser(client, secondFeedUser);
            await waitForFeedIdentity(container, secondFeedUser);
            await container.read(chatOutboxProvider.future);
          });
          await tester.pumpAndSettle();
          expect(find.text('Private queued draft · مسودة خاصة'), findsNothing);
          expect(find.text(t.messaging.outbox_empty), findsOneWidget);
          expect(tester.takeException(), isNull);
        } finally {
          await tester.pumpWidget(const SizedBox());
          await tester.runAsync(() async {
            subscription.close();
            container.dispose();
            await client.dispose();
          });
        }
      },
    );
  }
  test(
    'automatic retries stop after five attempts until explicit user retry',
    () async {
      final backend = _QueueBackend();
      final client = backend.createClient();
      final container = await feedTestContainer(client);
      final subscription = _listen(container);
      try {
        await container.read(chatOutboxProvider.future);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await container
            .read(chatOutboxProvider.notifier)
            .enqueue(conversationId: 'conversation', content: 'Bounded retry');
        final deadline = DateTime.now().add(const Duration(seconds: 40));
        while (container
                .read(chatOutboxProvider)
                .requireValue
                .entries
                .single
                .needsRetry ==
            false) {
          if (DateTime.now().isAfter(deadline)) {
            fail('Retry budget did not finish');
          }
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
        expect(backend.sends, hasLength(5));
        await Future<void>.delayed(const Duration(minutes: 2));
        expect(backend.sends, hasLength(5));
        backend.offline = false;
        final pending = container
            .read(chatOutboxProvider)
            .requireValue
            .entries
            .single;
        await container.read(chatOutboxProvider.notifier).retry(pending);
        await _until(
          () => container.read(chatOutboxProvider).requireValue.entries.isEmpty,
        );
        expect(backend.sends, hasLength(6));
      } finally {
        subscription.close();
        container.dispose();
        await client.dispose();
      }
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
