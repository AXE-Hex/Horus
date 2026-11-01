import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/messaging/data/services/chat_device_lock.dart';
import 'package:horus/features/messaging/data/services/chat_local_draft.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_lock_gate.dart';

import '../feed/support/feed_test_backend.dart';
import 'support/chat_platform_fixture.dart';

const _id = 'a3100000-0000-4000-8000-000000000001';

void main() {
  test(
    'cancelled device authentication never enables a lock; lock state is account scoped',
    () async {
      final service = ChatDeviceLock();
      chatAuthenticationAllowed = false;
      expect(
        await service.setEnabled(
          firstFeedUser,
          _id,
          enabled: true,
          reason: 'Verify local test',
        ),
        isFalse,
      );
      expect(await service.isEnabled(firstFeedUser, _id), isFalse);
      chatAuthenticationAllowed = true;
      expect(
        await service.setEnabled(
          firstFeedUser,
          _id,
          enabled: true,
          reason: 'Verify local test',
        ),
        isTrue,
      );
      expect(await ChatDeviceLock().isEnabled(firstFeedUser, _id), isTrue);
      expect(await service.isEnabled(secondFeedUser, _id), isFalse);
      expect(
        await service.isEnabled(firstFeedUser, 'another-conversation'),
        isFalse,
      );
      expect(chatAuthenticationRequests, 2);
    },
  );

  test(
    'encrypted draft recovery survives service recreation, isolates scope and clears explicitly',
    () async {
      final store = ChatLocalDraft();
      await Future.wait([
        store.save('actor-a:scope-1', _id, 'Earlier text'),
        store.save('actor-a:scope-1', _id, 'Latest text'),
      ]);
      expect(
        await ChatLocalDraft().read('actor-a:scope-1', _id),
        'Latest text',
      );
      expect(await store.read('actor-b:scope-1', _id), isNull);
      expect(await store.read('actor-a:scope-2', _id), isNull);
      await store.save('actor-a:scope-1', _id, '');
      expect(await store.read('actor-a:scope-1', _id), isNull);
    },
  );

  testWidgets(
    'locked chat rejects cancellation and relocks after background and account switch',
    (tester) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final backend = FeedTestBackend()..grantMessaging = true;
      final client = (await tester.runAsync(
        () async => backend.createClient(),
      ))!;
      final container = (await tester.runAsync(
        () => feedTestContainer(client),
      ))!;
      final service = ChatDeviceLock();
      await service.setEnabled(
        firstFeedUser,
        _id,
        enabled: true,
        reason: 'Verify local test',
      );
      await service.setEnabled(
        secondFeedUser,
        _id,
        enabled: true,
        reason: 'Verify local test',
      );
      try {
        await tester.pumpWidget(
          TranslationProvider(
            child: UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                home: ChatLockGate(
                  conversationId: _id,
                  builder: (_) =>
                      const Scaffold(body: Text('PRIVATE TEST CONTENT')),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('PRIVATE TEST CONTENT'), findsNothing);
        chatAuthenticationAllowed = false;
        await tester.tap(find.text(t.messaging.unlock));
        await tester.pumpAndSettle();
        expect(find.text('PRIVATE TEST CONTENT'), findsNothing);
        expect(find.text(t.messaging.unlock_failed), findsOneWidget);
        chatAuthenticationAllowed = true;
        await tester.tap(find.text(t.messaging.unlock));
        await tester.pumpAndSettle();
        expect(find.text('PRIVATE TEST CONTENT'), findsOneWidget);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        await tester.pumpAndSettle();
        expect(find.text('PRIVATE TEST CONTENT'), findsNothing);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.messaging.unlock));
        await tester.pumpAndSettle();
        expect(find.text('PRIVATE TEST CONTENT'), findsOneWidget);
        await tester.runAsync(() async {
          await recoverFeedUser(client, secondFeedUser);
          await waitForFeedIdentity(container, secondFeedUser);
        });
        await tester.pumpAndSettle();
        expect(find.text('PRIVATE TEST CONTENT'), findsNothing);
        expect(find.text(t.messaging.locked_chat), findsOneWidget);
      } finally {
        await tester.pumpWidget(const SizedBox());
        container.dispose();
        await tester.runAsync(client.dispose);
      }
    },
  );

  testWidgets(
    'unavailable secure storage fails closed instead of rendering protected content',
    (tester) async {
      final backend = FeedTestBackend()..grantMessaging = true;
      final client = (await tester.runAsync(
        () async => backend.createClient(),
      ))!;
      final container = (await tester.runAsync(
        () => feedTestContainer(client),
      ))!;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
            (_) async => throw PlatformException(code: 'unavailable'),
          );
      try {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: ChatLockGate(
                conversationId: _id,
                builder: (_) => const Text('PRIVATE TEST CONTENT'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('PRIVATE TEST CONTENT'), findsNothing);
        expect(find.text(t.shared.retry), findsOneWidget);
      } finally {
        await tester.pumpWidget(const SizedBox());
        container.dispose();
        await tester.runAsync(client.dispose);
      }
    },
  );
}
