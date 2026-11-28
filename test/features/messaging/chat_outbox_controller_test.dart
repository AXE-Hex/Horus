import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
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
  final deniedConversations = <String>{};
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
      if (deniedConversations.contains(body['p_conversation_id'])) {
        return http.Response(
          jsonEncode({'code': '42501', 'message': 'Access denied'}),
          403,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }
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

class _ScheduledRetry implements Timer {
  _ScheduledRetry(this.deadline, this.callback);

  final Duration deadline;
  final void Function() callback;
  bool _cancelled = false;
  int _tick = 0;

  @override
  bool get isActive => !_cancelled && _tick == 0;

  @override
  int get tick => _tick;

  @override
  void cancel() => _cancelled = true;

  void fire() {
    if (!isActive) return;
    _tick++;
    callback();
  }
}

class _RetryClock {
  Duration elapsed = Duration.zero;
  final scheduled = <_ScheduledRetry>[];

  Timer schedule(Duration delay, void Function() callback) {
    final retry = _ScheduledRetry(elapsed + delay, callback);
    scheduled.add(retry);
    return retry;
  }

  void advance(Duration duration) {
    elapsed += duration;
    for (final retry in scheduled.toList()) {
      if (retry.deadline <= elapsed) retry.fire();
    }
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
    'terminally denied pending send does not block a different authorized conversation',
    () async {
      final backend = _QueueBackend()
        ..offline = false
        ..hold = Completer<void>();
      backend.deniedConversations.add('revoked-conversation');
      final client = backend.createClient();
      final container = await feedTestContainer(client);
      final subscription = _listen(container);
      try {
        await container.read(chatOutboxProvider.future);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        final controller = container.read(chatOutboxProvider.notifier);
        await controller.enqueue(
          conversationId: 'revoked-conversation',
          content: 'Retain denied intent',
        );
        await _until(() => backend.sends.length == 1);
        await controller.enqueue(
          conversationId: 'authorized-conversation',
          content: 'Deliver authorized intent',
        );
        backend.hold!.complete();
        await _until(
          () =>
              backend.sends.length == 2 &&
              container
                      .read(chatOutboxProvider)
                      .requireValue
                      .sendingOperation ==
                  null,
        );
        final remaining = container
            .read(chatOutboxProvider)
            .requireValue
            .entries;
        expect(remaining, hasLength(1));
        expect(remaining.single.conversationId, 'revoked-conversation');
        expect(remaining.single.needsRetry, isTrue);
        expect(
          backend.sends.last['p_conversation_id'],
          'authorized-conversation',
        );
      } finally {
        subscription.close();
        container.dispose();
        await client.dispose();
      }
    },
  );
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
      final clock = _RetryClock();
      final container = ProviderContainer(
        overrides: [
          supabaseClientProvider.overrideWithValue(client),
          chatOutboxRetryTimerProvider.overrideWithValue(clock.schedule),
        ],
      );
      await recoverFeedUser(client, firstFeedUser);
      await waitForFeedIdentity(container, firstFeedUser);
      expect(container.read(authControllerProvider).isReady, isTrue);
      final subscription = _listen(container);
      try {
        await container.read(chatOutboxProvider.future);
        final controller = container.read(chatOutboxProvider.notifier);
        await controller.enqueue(
          conversationId: 'conversation',
          content: 'Bounded retry',
        );
        await _until(() => clock.scheduled.length == 1);
        expect(backend.sends, hasLength(1));

        var deadline = Duration.zero;
        for (final (index, seconds) in [2, 4, 8, 16].indexed) {
          final delay = Duration(seconds: seconds);
          deadline += delay;
          expect(clock.scheduled[index].deadline, deadline);
          clock.advance(delay - const Duration(milliseconds: 1));
          expect(backend.sends, hasLength(index + 1));
          clock.advance(const Duration(milliseconds: 1));
          if (index < 3) {
            await _until(() => clock.scheduled.length == index + 2);
          } else {
            await _until(
              () => container
                  .read(chatOutboxProvider)
                  .requireValue
                  .entries
                  .single
                  .needsRetry,
            );
          }
          expect(backend.sends, hasLength(index + 2));
        }

        final pending = container
            .read(chatOutboxProvider)
            .requireValue
            .entries
            .single;
        expect(pending.needsRetry, isTrue);
        expect(pending.attempts, 5);
        expect(clock.scheduled.where((retry) => retry.isActive), isEmpty);
        clock.advance(const Duration(minutes: 2));
        expect(backend.sends, hasLength(5));

        backend.offline = false;
        await controller.retry(pending);
        await _until(
          () => container.read(chatOutboxProvider).requireValue.entries.isEmpty,
        );
        expect(backend.sends, hasLength(6));
        expect(backend.sends.last['p_operation_id'], pending.operationId);
      } finally {
        subscription.close();
        container.dispose();
        await client.dispose();
      }
    },
  );
}
