import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/messaging/presentation/screens/conversation_list_screen.dart';
import 'package:horus/features/messaging/presentation/providers/conversation_provider.dart';
import 'package:http/http.dart' as http;
import 'support/realtime_test_cleanup.dart';

import '../feed/support/feed_test_backend.dart';
import 'package:horus/features/messaging/data/services/chat_device_lock.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_lock_gate.dart';
import 'support/chat_platform_fixture.dart';

// Exercise production AuthController/provider/repository; only HTTP is faked.
class _InboxBackend extends FeedTestBackend {
  _InboxBackend() {
    grantMessaging = true;
  }
  final paths = <String>[];
  final secondInboxRelease = Completer<void>();
  @override
  Future<http.Response> respond(http.Request request) async {
    paths.add(request.url.path);
    if (request.url.path.endsWith('/role_permissions')) {
      final original = await super.respond(request);
      final permissions = jsonDecode(original.body) as List<dynamic>;
      permissions.add({
        'role_id': 'student-role',
        'permissions': {'id': 'forums', 'code': 'forums.access'},
      });
      return http.Response(
        jsonEncode(permissions),
        200,
        headers: {'content-type': 'application/json'},
        request: request,
      );
    }
    if (request.url.path.endsWith('/messages') && request.method == 'GET') {
      final conversationId =
          (request.url.queryParameters['conversation_id'] ?? '').replaceFirst(
            'eq.',
            '',
          );
      return http.Response(
        jsonEncode([
          {
            'id': 'fixture-message',
            'conversation_id': conversationId,
            'sender_id': 'peer-0',
            'content': 'Visual fixture: upcoming workshop',
            'status': 'sent',
            'is_edited': false,
            'created_at': '2026-01-03T00:00:00Z',
            'sender': {'id': 'peer-0', 'full_name': 'Alice'},
          },
        ]),
        200,
        headers: {'content-type': 'application/json'},
        request: request,
      );
    }
    if (request.url.path.endsWith('/conversation_members') &&
        request.method == 'PATCH') {
      return http.Response('', 204, request: request);
    }
    if (!request.url.path.endsWith('/conversations')) {
      return super.respond(request);
    }
    final actor =
        (request.headers['authorization'] ?? '').contains(secondFeedUser)
        ? secondFeedUser
        : firstFeedUser;
    // Account-switch reads must also work when HTTP completes asynchronously.
    if (actor == secondFeedUser) {
      await secondInboxRelease.future;
    }
    return http.Response(
      jsonEncode([
        for (var i = 0; i < 3; i++)
          {
            'id': 'thread-$actor-$i',
            'title': i == 1 ? 'Study group' : null,
            'is_group': i == 1,
            'created_at': '2026-01-01T00:00:00Z',
            'updated_at': '2026-01-03T00:00:00Z',
            'last_message': i == 0 ? 'Upcoming workshop' : 'Course discussion',
            'last_message_at': '2026-01-03T00:00:00Z',
            'conversation_members': [
              {
                'conversation_id': 'thread-$actor-$i',
                'user_id': actor,
                'joined_at': '2026-01-01T00:00:00Z',
                'last_read_at': i == 0
                    ? '2026-01-02T00:00:00Z'
                    : '2026-01-04T00:00:00Z',
                'is_admin': false,
                'is_muted': false,
              },
              {
                'conversation_id': 'thread-$actor-$i',
                'user_id': 'peer-$i',
                'joined_at': '2026-01-01T00:00:00Z',
                'last_read_at': '2026-01-04T00:00:00Z',
                'is_admin': false,
                'is_muted': false,
                'profiles': {
                  'id': 'peer-$i',
                  'full_name': actor == secondFeedUser
                      ? 'New account peer $i'
                      : ['Alice', 'Study peer', 'Bob'][i],
                },
              },
            ],
          },
      ]),
      200,
      headers: {'content-type': 'application/json'},
      request: request,
    );
  }
}

void main() {
  setUpAll(() async {
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf')))
        .load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  testWidgets(
    'inbox search and unread/group filters use real records and reset across accounts',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final backend = _InboxBackend();
      final client = (await tester.runAsync(
        () async => backend.createClient(),
      ))!;
      final container = (await tester.runAsync(
        () => feedTestContainer(client),
      ))!;
      final subscription = (await tester.runAsync(() async {
        final subscription = container.listen(conversationsProvider, (_, _) {});
        await container
            .read(conversationsProvider.future)
            .timeout(
              const Duration(seconds: 3),
              onTimeout: () {
                final auth = container.read(authControllerProvider);
                throw StateError(
                  'Inbox fixture timeout: ${auth.phase}; ${backend.paths}',
                );
              },
            );
        return subscription;
      }))!;
      try {
        await tester.pumpWidget(
          TranslationProvider(
            child: UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                theme: AppTheme.lightThemeFor(const Locale('en')),
                home: const ConversationListScreen(),
              ),
            ),
          ),
        );
        await tester.runAsync(
          () async => container
              .read(conversationsProvider.future)
              .timeout(const Duration(seconds: 10)),
        );
        await tester.pumpAndSettle();
        expect(find.text('Alice'), findsOneWidget);
        expect(find.text('Bob'), findsOneWidget);
        expect(find.text('Study group'), findsOneWidget);
        await tester.enterText(find.byType(TextField), 'workshop');
        await tester.pumpAndSettle();
        expect(find.text('Alice'), findsOneWidget);
        expect(find.text('Bob'), findsNothing);
        await tester.enterText(find.byType(TextField), '');
        await tester.tap(find.widgetWithText(ChoiceChip, t.messaging.unread));
        await tester.pumpAndSettle();
        expect(find.text('Alice'), findsOneWidget);
        expect(find.text('Study group'), findsNothing);
        await tester.tap(find.widgetWithText(ChoiceChip, t.academic.groups));
        await tester.pumpAndSettle();
        expect(find.text('Study group'), findsOneWidget);
        expect(find.text('Alice'), findsNothing);
        final favorites = find.widgetWithText(
          ChoiceChip,
          t.messaging.workspace.favorites,
        );
        await tester.ensureVisible(favorites);
        await tester.tap(favorites);
        await tester.pumpAndSettle();
        expect(find.text(t.messaging.workspace.no_favorites), findsOneWidget);
        expect(find.text('Study group'), findsNothing);
        await tester.tap(find.widgetWithText(ChoiceChip, t.academic.groups));
        await tester.pumpAndSettle();
        expect(find.text('Study group'), findsOneWidget);
        expect(find.text('Alice'), findsNothing);
        await tester.enterText(
          find.byType(TextField),
          'no matching conversation',
        );
        await tester.pumpAndSettle();
        expect(find.text(t.messaging.no_conversations), findsOneWidget);
        await tester.runAsync(() async {
          await recoverFeedUser(client, secondFeedUser);
          await waitForFeedIdentity(container, secondFeedUser);
        });
        await tester.pump();
        expect(container.read(conversationsProvider).isLoading, isTrue);
        await tester.runAsync(() async {
          backend.secondInboxRelease.complete();
          await container
              .read(conversationsProvider.future)
              .timeout(const Duration(seconds: 10));
        });
        // The resolved inbox is the wait condition. Settling every animation
        // can time out while other shell indicators continue scheduling frames.
        final newPeer = find.text('New account peer 2');
        for (var frame = 0; frame < 20 && newPeer.evaluate().isEmpty; frame++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller!.text,
          isEmpty,
        );
        expect(find.text('New account peer 0'), findsOneWidget);
        expect(find.text('New account peer 2'), findsOneWidget);
        expect(find.text('Alice'), findsNothing);
        expect(find.text('Bob'), findsNothing);
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.runAsync(() async {
          subscription.close();
          container.dispose();
          await client.removeAllChannels();
          await client.dispose();
        });
        await finishRealtimeTestCleanup(tester, client);
      }
    },
  );

  testWidgets(
    'desktop embedded thread honors the real device lock before fetching messages',
    (tester) async {
      tester.view.physicalSize = const Size(1366, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final backend = _InboxBackend();
      final client = (await tester.runAsync(
        () async => backend.createClient(),
      ))!;
      final container = (await tester.runAsync(
        () => feedTestContainer(client),
      ))!;
      final id = 'thread-$firstFeedUser-0';
      final locks = container.read(chatDeviceLockProvider);
      await locks.setEnabled(
        firstFeedUser,
        id,
        enabled: true,
        reason: 'Verify local test',
      );
      expect(await locks.isEnabled(firstFeedUser, id), isTrue);
      chatAuthenticationRequests = 0;
      try {
        await tester.pumpWidget(
          TranslationProvider(
            child: UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                theme: AppTheme.darkThemeFor(const Locale('en')),
                home: const ConversationListScreen(),
              ),
            ),
          ),
        );
        await tester.runAsync(
          () async => container.read(conversationsProvider.future),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ChatLockGate), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(ChatLockGate),
            matching: find.text(t.messaging.locked_chat),
          ),
          findsOneWidget,
        );
        expect(find.text('Visual fixture: upcoming workshop'), findsNothing);
        expect(
          backend.paths.where((path) => path.endsWith('/messages')),
          isEmpty,
        );
        chatAuthenticationAllowed = false;
        await tester.tap(find.text(t.messaging.unlock));
        await tester.pumpAndSettle();
        expect(find.text('Visual fixture: upcoming workshop'), findsNothing);
        expect(
          backend.paths.where((path) => path.endsWith('/messages')),
          isEmpty,
        );
        chatAuthenticationAllowed = true;
        await tester.tap(find.text(t.messaging.unlock));
        await tester.pump();
        await tester.runAsync(
          () async => container.read(messagesProvider(id).future),
        );
        await tester.pumpAndSettle();
        expect(find.text('Visual fixture: upcoming workshop'), findsOneWidget);
        expect(chatAuthenticationRequests, 2);
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.runAsync(() async {
          container.dispose();
          await client.removeAllChannels();
          await client.dispose();
        });
        await finishRealtimeTestCleanup(tester, client);
      }
    },
  );

  for (final width in [390.0, 768.0, 1366.0]) {
    testWidgets('reference inbox renders loaded conversations at $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final client = (await tester.runAsync(
        () async => _InboxBackend().createClient(),
      ))!;
      final container = (await tester.runAsync(
        () => feedTestContainer(client),
      ))!;
      try {
        await tester.pumpWidget(
          TranslationProvider(
            child: UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                theme: AppTheme.darkThemeFor(const Locale('en')),
                home: const RepaintBoundary(
                  key: ValueKey('reference-inbox'),
                  child: ConversationListScreen(),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        for (var i = 0; i < 50 && find.text('Alice').evaluate().isEmpty; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pumpAndSettle();
        }
        expect(find.text('Alice'), findsAtLeastNWidgets(1));
        expect(find.text('Study group'), findsOneWidget);
        for (
          var i = 0;
          i < 50 &&
              find.byType(CircularProgressIndicator).evaluate().isNotEmpty;
          i++
        ) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump();
        }
        if (width >= 960) {
          expect(
            find.text('Visual fixture: upcoming workshop'),
            findsOneWidget,
          );
        }
        expect(tester.takeException(), isNull);
        const output = String.fromEnvironment('HORUS_MESSAGES_VISUAL_OUTPUT');
        if (output.isNotEmpty) {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey('reference-inbox')),
          );
          await tester.runAsync(() async {
            final image = await boundary.toImage();
            try {
              final bytes = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              final file = File('$output/messages-${width.toInt()}.png');
              await file.parent.create(recursive: true);
              await file.writeAsBytes(bytes!.buffer.asUint8List());
            } finally {
              image.dispose();
            }
          });
        }
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.runAsync(() async {
          container.dispose();
          await client.removeAllChannels();
          await client.dispose();
        });
        await finishRealtimeTestCleanup(tester, client);
      }
    });
  }
}
