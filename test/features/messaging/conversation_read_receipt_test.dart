import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/messaging/presentation/screens/conversation_thread_screen.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:http/http.dart' as http;
import 'support/realtime_test_cleanup.dart';

import '../feed/support/feed_test_backend.dart';

const _thread = 'b8300000-0000-4000-8000-000000000007';
const _message = 'b8400000-0000-4000-8000-000000000007';

class _ReceiptBackend extends FeedTestBackend {
  _ReceiptBackend() {
    grantMessaging = true;
  }
  final pendingHistory = Completer<void>();
  final receipts = <Map<String, dynamic>>[];

  @override
  Future<http.Response> respond(http.Request request) async {
    Object body;
    if (request.url.path.endsWith('/role_permissions')) {
      final original = await super.respond(request);
      body = [
        ...jsonDecode(original.body) as List,
        {
          'role_id': 'student-role',
          'permissions': {'id': 'forums', 'code': 'forums.access'},
        },
      ];
    } else if (request.url.path.endsWith('/messages')) {
      final originalAccount = !request.headers['authorization']!.contains(
        secondFeedUser,
      );
      if (originalAccount) await pendingHistory.future;
      body = originalAccount
          ? [
              {
                'id': _message,
                'conversation_id': _thread,
                'sender_id': secondFeedUser,
                'content': 'Persisted unread message',
                'status': 'sent',
                'created_at': '2026-10-29T12:00:00.000Z',
                'is_edited': false,
              },
            ]
          : [];
    } else if (request.url.path.endsWith('/mark_conversation_read')) {
      receipts.add(jsonDecode(request.body) as Map<String, dynamic>);
      return http.Response('', 204, request: request);
    } else {
      return super.respond(request);
    }
    return http.Response(
      jsonEncode(body),
      200,
      request: request,
      headers: {'content-type': 'application/json'},
    );
  }
}

ConversationRecord _conversation() => ConversationRecord(
  id: _thread,
  isGroup: false,
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
  members: [
    for (final id in [firstFeedUser, secondFeedUser])
      ConversationMemberRecord(
        conversationId: _thread,
        userId: id,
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
    () => Future<void>.delayed(const Duration(milliseconds: 20)),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final switchAccount in [false, true]) {
    testWidgets(
      'read receipt waits for rendered history; account switch $switchAccount',
      (tester) async {
        await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
        final backend = _ReceiptBackend();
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
                  theme: AppTheme.lightTheme,
                  localizationsDelegates: GlobalMaterialLocalizations.delegates,
                  supportedLocales: AppLocaleUtils.supportedLocales,
                  home: Scaffold(
                    body: ConversationThreadView(conversation: _conversation()),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 30)),
          );
          expect(
            backend.receipts,
            isEmpty,
            reason: 'A loading frame cannot acknowledge unseen messages.',
          );
          if (switchAccount) {
            await tester.runAsync(() async {
              await recoverFeedUser(client, secondFeedUser);
              await waitForFeedIdentity(container, secondFeedUser);
            });
            await tester.pump();
          }
          backend.pendingHistory.complete();
          await _flush(tester);
          if (switchAccount) {
            expect(
              backend.receipts,
              isEmpty,
              reason:
                  'Old-account history must not mark the new account as read.',
            );
            expect(find.text('Persisted unread message'), findsNothing);
          } else {
            expect(find.text('Persisted unread message'), findsOneWidget);
            expect(backend.receipts.single, {
              'p_conversation_id': _thread,
              'p_message_id': _message,
              'p_message_created_at': '2026-10-29T12:00:00.000Z',
            });
          }
          expect(tester.takeException(), isNull);
        } finally {
          if (!backend.pendingHistory.isCompleted) {
            backend.pendingHistory.complete();
          }
          await tester.pumpWidget(const SizedBox());
          container.dispose();
          // Drain provider stream cancellation before shutting down its SDK.
          await tester.pump();
          await tester.runAsync(() async {
            await client.removeAllChannels();
            await client.dispose();
          });
          await finishRealtimeTestCleanup(tester, client);
        }
      },
    );
  }
}
