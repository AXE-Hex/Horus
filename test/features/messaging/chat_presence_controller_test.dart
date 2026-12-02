import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_presence_controls.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:horus/features/messaging/data/models/chat_presence.dart';
import 'package:horus/features/messaging/presentation/providers/chat_presence_provider.dart';
import '../feed/support/feed_test_backend.dart';

// Transport fixtures verify controller lifecycle/isolation, not production RLS.
class _PresenceBackend extends FeedTestBackend {
  _PresenceBackend() {
    grantMessaging = true;
  }
  Completer<void>? firstPreferences;
  final heartbeats = <Map<String, dynamic>>[];
  final settings = <String, Map<String, dynamic>>{};
  @override
  Future<http.Response> respond(http.Request request) async {
    final path = request.url.path;
    final actor =
        (request.headers['authorization'] ?? '').contains(secondFeedUser)
        ? secondFeedUser
        : firstFeedUser;
    final own = settings.putIfAbsent(
      actor,
      () => {
        'show_online': true,
        'show_last_seen': false,
        'invisible': false,
        'dnd_enabled': false,
        'dnd_until': null,
        'dnd_start': null,
        'dnd_end': null,
        'dnd_zone': 'UTC',
      },
    );
    Object? result;
    if (path.endsWith('/rpc/chat_presence_preferences')) {
      if (actor == firstFeedUser && firstPreferences != null) {
        await firstPreferences!.future;
      }
      result = own;
    } else if (path.endsWith('/rpc/heartbeat_chat_presence')) {
      heartbeats.add(
        Map<String, dynamic>.from(jsonDecode(request.body) as Map),
      );
      result = null;
    } else if (path.endsWith('/rpc/set_chat_presence_preferences')) {
      final body = jsonDecode(request.body) as Map;
      expect(body['p_expected_actor'], actor);
      for (final key in own.keys.toList()) {
        own[key] = body['p_$key'];
      }
      result = own;
    } else {
      return super.respond(request);
    }
    return http.Response(
      jsonEncode(result),
      200,
      request: request,
      headers: {'content-type': 'application/json'},
    );
  }
}

Future<void> _until(bool Function() predicate) async {
  final end = DateTime.now().add(const Duration(seconds: 5));
  while (!predicate()) {
    if (DateTime.now().isAfter(end)) fail('Presence state did not settle');
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'direct Invisible control persists without changing DND or visibility choices',
    (tester) async {
      final backend = _PresenceBackend();
      backend.settings[firstFeedUser] = {
        'show_online': false,
        'show_last_seen': true,
        'invisible': false,
        'dnd_enabled': true,
        'dnd_until': '2028-01-01T00:00:00Z',
        'dnd_start': '22:00:00',
        'dnd_end': '07:00:00',
        'dnd_zone': 'Africa/Cairo',
      };
      final client = (await tester.runAsync(
        () async => backend.createClient(),
      ))!;
      final container = (await tester.runAsync(
        () => feedTestContainer(client),
      ))!;
      final subscription = container.listen(chatPresenceProvider, (_, _) {});
      try {
        await tester.runAsync(
          () => container.read(chatPresenceProvider.future),
        );
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TranslationProvider(
              child: const MaterialApp(
                home: Scaffold(body: ChatInvisibleToggle()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        for (final enabled in [true, false]) {
          await tester.tap(find.byKey(const ValueKey('chat-invisible-toggle')));
          await tester.runAsync(() async {
            await _until(
              () => backend.settings[firstFeedUser]!['invisible'] == enabled,
            );
          });
          await tester.pumpAndSettle();
          final saved = container.read(chatPresenceProvider).requireValue!;
          expect(saved.invisible, enabled);
          expect(saved.dndEnabled, isTrue);
          expect(saved.showOnline, isFalse);
          expect(saved.showLastSeen, isTrue);
          expect(saved.dndStart, '22:00:00');
          expect(saved.dndEnd, '07:00:00');
          expect(saved.dndZone, 'Africa/Cairo');
          container.invalidate(chatPresenceProvider);
          await tester.runAsync(
            () => container.read(chatPresenceProvider.future),
          );
          await tester.pumpAndSettle();
          expect(
            container.read(chatPresenceProvider).requireValue!.invisible,
            enabled,
          );
        }
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        subscription.close();
        container.dispose();
        await tester.runAsync(client.dispose);
      }
    },
  );

  test(
    'late preference restoration never publishes a previous account heartbeat',
    () async {
      final backend = _PresenceBackend()..firstPreferences = Completer<void>();
      final client = backend.createClient();
      final container = await feedTestContainer(client);
      final subscription = container.listen(chatPresenceProvider, (_, _) {});
      try {
        await Future<void>.delayed(const Duration(milliseconds: 30));
        await recoverFeedUser(client, secondFeedUser);
        await waitForFeedIdentity(container, secondFeedUser);
        await container.read(chatPresenceProvider.future);
        await _until(() => backend.heartbeats.isNotEmpty);
        backend.firstPreferences!.complete();
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(
          backend.heartbeats.every(
            (row) => row['p_expected_actor'] == secondFeedUser,
          ),
          isTrue,
        );
      } finally {
        if (!backend.firstPreferences!.isCompleted) {
          backend.firstPreferences!.complete();
        }
        subscription.close();
        container.dispose();
        await client.dispose();
      }
    },
  );
  test(
    'background transition removes only this device lease and resume reconnects',
    () async {
      final backend = _PresenceBackend();
      final client = backend.createClient();
      final container = await feedTestContainer(client);
      final subscription = container.listen(chatPresenceProvider, (_, _) {});
      try {
        await container.read(chatPresenceProvider.future);
        await _until(() => backend.heartbeats.isNotEmpty);
        final connection = backend.heartbeats.first['p_connection_id'];
        WidgetsBinding.instance.handleAppLifecycleStateChanged(
          AppLifecycleState.paused,
        );
        await _until(
          () => backend.heartbeats.any((row) => row['p_activity'] == 'offline'),
        );
        WidgetsBinding.instance.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await _until(
          () =>
              backend.heartbeats
                  .where((row) => row['p_activity'] == 'online')
                  .length ==
              2,
        );
        expect(
          backend.heartbeats.map((row) => row['p_connection_id']).toSet(),
          {connection},
        );
        expect(
          backend.heartbeats.map((row) => row['p_expected_actor']).toSet(),
          {firstFeedUser},
        );
      } finally {
        subscription.close();
        container.dispose();
        await client.dispose();
        WidgetsBinding.instance.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
      }
    },
  );
  test(
    'invisible and DND persist independently and restore on controller recreation',
    () async {
      final backend = _PresenceBackend();
      final client = backend.createClient();
      var container = await feedTestContainer(client);
      var subscription = container.listen(chatPresenceProvider, (_, _) {});
      const desired = ChatPresencePreferences(
        invisible: true,
        dndEnabled: true,
        dndStart: '22:00:00',
        dndEnd: '07:00:00',
        dndZone: 'Africa/Cairo',
      );
      try {
        await container.read(chatPresenceProvider.future);
        await container.read(chatPresenceProvider.notifier).save(desired);
        expect(container.read(chatPresenceProvider).requireValue, desired);
        subscription.close();
        container.dispose();
        container = await feedTestContainer(client);
        subscription = container.listen(chatPresenceProvider, (_, _) {});
        expect(await container.read(chatPresenceProvider.future), desired);
      } finally {
        subscription.close();
        container.dispose();
        await client.dispose();
      }
    },
  );
}
