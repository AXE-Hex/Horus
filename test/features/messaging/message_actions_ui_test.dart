import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/messaging/presentation/screens/conversation_thread_screen.dart';
import 'package:horus/features/messaging/presentation/providers/conversation_provider.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:http/http.dart' as http;
import 'support/realtime_test_cleanup.dart';

import '../feed/support/feed_test_backend.dart';

const _conversation = 'a3100000-0000-4000-8000-000000000001';
const _messageId = 'a3200000-0000-4000-8000-000000000001';

/// HTTP is the boundary here; authorization is separately tested against Postgres.
class _ActionsBackend extends FeedTestBackend {
  _ActionsBackend() {
    grantMessaging = true;
  }
  String content = 'Original question';
  bool edited = false;
  bool starred = false;
  String? reaction;
  bool denyEdits = false;
  bool olderSchema = false;
  String? replyTo;
  bool receiptTracking = false;
  bool receivedMessages = false;
  bool denyReceipts = false;
  int messageCount = 1;
  final deliveredIds = <String>{};
  final readIds = <String>{};

  String messageId(int index) => index == 0
      ? _messageId
      : 'a3200000-0000-4000-8000-${(index + 1).toString().padLeft(12, '0')}';

  Map<String, Object?> details(String id) => {
    'starred': starred,
    'can_delete_everyone': !receivedMessages,
    'receipts_tracked': receiptTracking,
    'can_acknowledge': receiptTracking && receivedMessages,
    'my_delivery_acknowledged': deliveredIds.contains(id),
    'my_read_acknowledged': readIds.contains(id),
    if (receiptTracking && !receivedMessages)
      'delivery_status': readIds.contains(id)
          ? 'read'
          : deliveredIds.contains(id)
          ? 'delivered'
          : 'sent',
    'reactions': [
      if (reaction != null) {'emoji': reaction, 'mine': true},
    ],
  };

  Map<String, Object?> message({String? body}) => {
    'id': _messageId,
    'conversation_id': _conversation,
    'sender_id': receivedMessages ? secondFeedUser : firstFeedUser,
    'content': body ?? content,
    'is_edited': edited,
    'status': 'sent',
    'created_at': '2026-10-30T08:00:00Z',
  };

  @override
  Future<http.Response> respond(http.Request request) async {
    final path = request.url.path;
    if (olderSchema && path.contains('/rpc/chat_message_details')) {
      return http.Response(
        jsonEncode({'code': 'PGRST202', 'message': 'Metadata absent'}),
        404,
        request: request,
        headers: {'content-type': 'application/json'},
      );
    }
    Object? response;
    var status = 200;
    if (path.endsWith('/messages')) {
      if (request.method == 'POST') {
        final body = jsonDecode(request.body) as Map;
        replyTo = body['reply_to_id'] as String?;
        response = message(body: body['content'] as String);
      } else {
        response = [
          for (var index = 0; index < messageCount; index++)
            {
              ...message(),
              'id': messageId(index),
              if (messageCount > 1)
                'content':
                    'Message $index ${List.filled(22, "Academic discussion").join(" ")}',
            },
        ];
      }
    } else if (path.endsWith('/rpc/mark_conversation_read')) {
      response = null;
    } else if (path.endsWith('/rpc/chat_message_details_batch')) {
      final ids = (jsonDecode(request.body) as Map)['p_ids'] as List;
      response = [
        for (final id in ids) {'id': id, 'details': details(id as String)},
      ];
    } else if (path.endsWith('/rpc/chat_message_details')) {
      response = details((jsonDecode(request.body) as Map)['p_id'] as String);
    } else if (path.endsWith('/rpc/acknowledge_chat_messages')) {
      if (denyReceipts) {
        status = 403;
        response = {'code': '42501', 'message': 'Denied'};
      } else {
        final body = jsonDecode(request.body) as Map;
        for (final row in body['p_messages'] as List) {
          deliveredIds.add(row['id'] as String);
          if (body['p_read'] == true) readIds.add(row['id'] as String);
        }
      }
    } else if (path.endsWith('/rpc/chat_message_receipt_info')) {
      response = {
        'tracked': receiptTracking,
        'sent_at': '2026-11-01T01:00:00Z',
        'recipients': [
          {
            'user_id': secondFeedUser,
            'name': 'Authorized recipient',
            'delivered_at': deliveredIds.contains(_messageId)
                ? '2026-11-01T01:01:00Z'
                : null,
            'read_at': readIds.contains(_messageId)
                ? '2026-11-01T01:02:00Z'
                : null,
          },
        ],
      };
    } else if (path.endsWith('/rpc/edit_chat_message')) {
      if (denyEdits) {
        status = 403;
        response = {'code': '42501', 'message': 'Denied'};
      } else {
        final body = jsonDecode(request.body) as Map;
        content = body['p_content'] as String;
        edited = true;
      }
    } else if (path.endsWith('/rpc/star_chat_message')) {
      starred = (jsonDecode(request.body) as Map)['p_starred'] as bool;
    } else if (path.endsWith('/rpc/react_to_chat_message')) {
      reaction = (jsonDecode(request.body) as Map)['p_emoji'] as String?;
    } else if (path.endsWith('/rpc/search_chat_messages')) {
      final query = (jsonDecode(request.body) as Map)['p_query'] as String;
      response = content.contains(query) ? [message()] : [];
    } else if (path.endsWith('/conversations')) {
      response = <Object>[];
    } else {
      return super.respond(request);
    }
    return http.Response(
      jsonEncode(response),
      status,
      request: request,
      headers: {'content-type': 'application/json'},
    );
  }
}

ConversationRecord _record() => ConversationRecord(
  id: _conversation,
  isGroup: true,
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
  members: [
    ConversationMemberRecord(
      conversationId: _conversation,
      userId: firstFeedUser,
      joinedAt: DateTime.utc(2026),
      lastReadAt: DateTime.utc(2026),
      isAdmin: false,
      isMuted: false,
    ),
  ],
);

Future<void> _flush(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 30)),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final rtl in [false, true]) {
    testWidgets('message edit, retry, reply, reactions and search RTL $rtl', (
      tester,
    ) async {
      final locale = rtl ? AppLocale.ar : AppLocale.en;
      await tester.runAsync(() => LocaleSettings.setLocale(locale));
      tester.view.physicalSize = const Size(390, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final backend = _ActionsBackend();
      final client = (await tester.runAsync(
        () async => backend.createClient(),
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
                locale: Locale(rtl ? 'ar' : 'en'),
                supportedLocales: AppLocaleUtils.supportedLocales,
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                theme: AppTheme.darkThemeFor(Locale(rtl ? 'ar' : 'en')),
                home: Scaffold(
                  body: ConversationThreadView(conversation: _record()),
                ),
              ),
            ),
          ),
        );
        await _flush(tester);
        expect(find.text('Original question'), findsOneWidget);
        await tester.tap(
          find.byTooltip(t.messaging.workspace.conversation_menu),
        );
        await _flush(tester);
        await tester.tap(find.text(t.messaging.workspace.select_messages));
        await _flush(tester);
        await tester.tap(find.byType(Checkbox).first);
        await _flush(tester);
        expect(
          find.text('${t.messaging.workspace.selected}: 1'),
          findsOneWidget,
        );
        expect(
          find.text('Original question'),
          findsOneWidget,
          reason: 'Selection must not duplicate message text',
        );
        await tester.tap(find.byTooltip(t.shared.close));
        await _flush(tester);
        expect(find.byType(Checkbox), findsNothing);
        Future<void> menu(String action) async {
          await tester.tap(find.byTooltip(t.messaging.actions).first);
          await _flush(tester);
          await tester.tap(find.text(action).last);
          await _flush(tester);
        }

        await menu(t.messaging.editing);
        await tester.enterText(find.byType(TextField), 'Updated question');
        backend.denyEdits = true;
        await tester.tap(find.byTooltip(t.academic.send_message));
        await _flush(tester);
        expect(backend.content, 'Original question');
        expect(
          find.widgetWithText(TextField, 'Updated question'),
          findsOneWidget,
          reason: 'A rejected edit must preserve the draft for retry.',
        );
        backend.denyEdits = false;
        await tester.tap(find.text(t.shared.retry));
        await _flush(tester);
        expect(find.text('Updated question'), findsOneWidget);
        expect(find.text(t.messaging.edited), findsOneWidget);
        await menu(t.messaging.star);
        expect(backend.starred, isTrue);
        expect(find.byIcon(Icons.star), findsOneWidget);
        await tester.tap(find.byTooltip(t.messaging.actions).first);
        await _flush(tester);
        await tester.tap(find.byTooltip('👍'));
        await _flush(tester);
        expect(backend.reaction, '👍');
        expect(find.text('👍 1'), findsOneWidget);
        await menu(t.messaging.react);
        await tester.tap(find.text(t.messaging.emoji));
        await _flush(tester);
        await tester.tap(find.text('❤️'));
        await _flush(tester);
        expect(backend.reaction, '❤️');
        expect(find.text('❤️ 1'), findsOneWidget);
        await menu(t.messaging.reply);
        await tester.enterText(find.byType(TextField), 'A follow-up');
        await tester.pump();
        await tester.tap(find.byTooltip(t.academic.send_message));
        await _flush(tester);
        expect(backend.replyTo, _messageId);
        await tester.tap(find.byTooltip(t.messaging.search_messages));
        await _flush(tester);
        final search = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        );
        await tester.enterText(search, 'Updated');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump(const Duration(milliseconds: 350));
        await _flush(tester);
        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Updated question'),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        container.dispose();
        await tester.runAsync(() async {
          await client.removeAllChannels();
          await client.dispose();
        });
        await finishRealtimeTestCleanup(tester, client);
      }
    });
  }
  for (final background in [false, true]) {
    testWidgets(
      'receipt reads require viewport visibility; background $background',
      (tester) async {
        await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
        tester.view.physicalSize = const Size(390, 650);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final backend = _ActionsBackend()
          ..receiptTracking = true
          ..receivedMessages = true
          ..messageCount = 12;
        final client = (await tester.runAsync(
          () async => backend.createClient(),
        ))!;
        final container = (await tester.runAsync(
          () => feedTestContainer(client),
        ))!;
        try {
          if (background) {
            tester.binding.handleAppLifecycleStateChanged(
              AppLifecycleState.inactive,
            );
          }
          await tester.pumpWidget(
            TranslationProvider(
              child: UncontrolledProviderScope(
                container: container,
                child: MaterialApp(
                  home: Scaffold(
                    body: ConversationThreadView(conversation: _record()),
                  ),
                ),
              ),
            ),
          );
          await _flush(tester);
          await _flush(tester);
          expect(
            backend.deliveredIds.length,
            12,
            reason:
                'Protected data reached the app, including unrendered rows.',
          );
          if (background) {
            expect(
              backend.readIds,
              isEmpty,
              reason: 'Background data refresh must never mean read.',
            );
            tester.binding.handleAppLifecycleStateChanged(
              AppLifecycleState.resumed,
            );
            await _flush(tester);
            await _flush(tester);
          }
          expect(backend.readIds, isNotEmpty);
          expect(
            backend.readIds.contains(backend.messageId(11)),
            isFalse,
            reason: 'Lazy-list caching must not mark offscreen history read.',
          );
          final initiallyRead = backend.readIds.length;
          await tester.drag(find.byType(ListView).first, const Offset(0, 1400));
          await _flush(tester);
          await _flush(tester);
          expect(backend.readIds.length, greaterThan(initiallyRead));
          expect(tester.takeException(), isNull);
        } finally {
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          );
          await tester.pumpWidget(const SizedBox());
          container.dispose();
          await tester.runAsync(() async {
            await client.removeAllChannels();
            await client.dispose();
          });
          await finishRealtimeTestCleanup(tester, client);
        }
      },
    );
  }

  testWidgets(
    'sender badges and message information use server acknowledgements',
    (tester) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final backend = _ActionsBackend()..receiptTracking = true;
      final client = (await tester.runAsync(
        () async => backend.createClient(),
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
                home: Scaffold(
                  body: ConversationThreadView(conversation: _record()),
                ),
              ),
            ),
          ),
        );
        await _flush(tester);
        expect(find.byTooltip(t.messaging.sent), findsOneWidget);
        expect(find.byTooltip(t.messaging.delivered), findsNothing);
        backend.deliveredIds.add(_messageId);
        container.invalidate(messageDetailsProvider(_conversation));
        await _flush(tester);
        expect(find.byTooltip(t.messaging.delivered), findsOneWidget);
        await tester.tap(find.byTooltip(t.messaging.actions).first);
        await _flush(tester);
        await tester.tap(find.text(t.messaging.message_info));
        await _flush(tester);
        expect(find.text('Authorized recipient'), findsOneWidget);
        expect(
          find.textContaining(t.messaging.not_acknowledged),
          findsOneWidget,
        );
        await tester.tap(find.text(t.shared.close));
        await _flush(tester);
        backend.readIds.add(_messageId);
        container.invalidate(messageDetailsProvider(_conversation));
        await _flush(tester);
        expect(find.byTooltip(t.extracted.read), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        container.dispose();
        await tester.runAsync(() async {
          await client.removeAllChannels();
          await client.dispose();
        });
        await finishRealtimeTestCleanup(tester, client);
      }
    },
  );
  testWidgets(
    'failed receipt acknowledgement stays unconfirmed and supports explicit retry',
    (tester) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final backend = _ActionsBackend()
        ..receiptTracking = true
        ..receivedMessages = true
        ..denyReceipts = true;
      final client = (await tester.runAsync(
        () async => backend.createClient(),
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
                home: Scaffold(
                  body: ConversationThreadView(conversation: _record()),
                ),
              ),
            ),
          ),
        );
        await _flush(tester);
        await _flush(tester);
        expect(backend.deliveredIds, isEmpty);
        expect(backend.readIds, isEmpty);
        expect(find.text(t.messaging.receipt_failed), findsOneWidget);
        backend.denyReceipts = false;
        await tester.tap(find.text(t.shared.retry));
        await _flush(tester);
        await _flush(tester);
        expect(backend.deliveredIds, contains(_messageId));
        expect(backend.readIds, contains(_messageId));
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        container.dispose();
        await tester.runAsync(() async {
          await client.removeAllChannels();
          await client.dispose();
        });
        await finishRealtimeTestCleanup(tester, client);
      }
    },
  );
  for (final device in [
    (320.0, true, 2.0),
    (768.0, false, 1.3),
    (1440.0, true, 1.0),
  ]) {
    testWidgets(
      'message information fits ${device.$1}px RTL ${device.$2} scale ${device.$3}',
      (tester) async {
        final locale = device.$2 ? AppLocale.ar : AppLocale.en;
        await tester.runAsync(() => LocaleSettings.setLocale(locale));
        tester.view.physicalSize = Size(device.$1, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final backend = _ActionsBackend()..receiptTracking = true;
        final client = (await tester.runAsync(
          () async => backend.createClient(),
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
                  locale: Locale(device.$2 ? 'ar' : 'en'),
                  supportedLocales: AppLocaleUtils.supportedLocales,
                  localizationsDelegates: GlobalMaterialLocalizations.delegates,
                  theme: device.$2
                      ? AppTheme.darkThemeFor(const Locale('ar'))
                      : AppTheme.lightThemeFor(const Locale('en')),
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: TextScaler.linear(device.$3)),
                    child: child!,
                  ),
                  home: Scaffold(
                    body: ConversationThreadView(conversation: _record()),
                  ),
                ),
              ),
            ),
          );
          await _flush(tester);
          await tester.tap(find.byTooltip(t.messaging.actions).first);
          await _flush(tester);
          await tester.tap(find.text(t.messaging.message_info));
          await _flush(tester);
          expect(find.text('Authorized recipient'), findsOneWidget);
          expect(find.text(t.messaging.message_info), findsOneWidget);
          expect(tester.takeException(), isNull);
        } finally {
          await tester.pumpWidget(const SizedBox());
          container.dispose();
          await tester.runAsync(() async {
            await client.removeAllChannels();
            await client.dispose();
          });
          await finishRealtimeTestCleanup(tester, client);
        }
      },
    );
  }
  testWidgets(
    'older server offers verified basic reply/copy without unsupported actions',
    (tester) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final backend = _ActionsBackend()..olderSchema = true;
      final client = (await tester.runAsync(
        () async => backend.createClient(),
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
                home: Scaffold(
                  body: ConversationThreadView(conversation: _record()),
                ),
              ),
            ),
          ),
        );
        await _flush(tester);
        await tester.tap(find.byTooltip(t.messaging.actions).first);
        await _flush(tester);
        expect(find.text(t.messaging.copy), findsOneWidget);
        expect(find.text(t.messaging.editing), findsNothing);
        expect(find.text(t.messaging.message_info), findsNothing);
        expect(find.text(t.messaging.report), findsNothing);
        await tester.tap(find.text(t.messaging.reply));
        await _flush(tester);
        expect(find.text('Original question'), findsNWidgets(2));
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await tester.runAsync(() async {
          await client.removeAllChannels();
          await client.dispose();
        });
        await finishRealtimeTestCleanup(tester, client);
      }
    },
  );
}
