import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_group_details.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:http/http.dart' as http;
import '../feed/support/feed_test_backend.dart';

// HTTP alone is simulated. Production Auth, repository, provider and membership
// presentation checks run together; this is not a claim of database/RLS coverage.
class _GroupBackend extends FeedTestBackend {
  _GroupBackend({required this.member, required this.admin}) {
    grantMessaging = true;
  }
  final bool member, admin;
  int mutations = 0;
  @override
  Future<http.Response> respond(http.Request request) async {
    if (request.url.path.endsWith('/conversations')) {
      if (request.method != 'GET') mutations++;
      return http.Response(
        jsonEncode([
          {
            'id': 'group-fixture',
            'title': 'Local study group',
            'is_group': true,
            'created_at': '2026-01-01T00:00:00Z',
            'updated_at': '2026-01-01T00:00:00Z',
            'conversation_members': [
              if (member)
                {
                  'conversation_id': 'group-fixture',
                  'user_id': firstFeedUser,
                  'joined_at': '2026-01-01T00:00:00Z',
                  'last_read_at': '2026-01-01T00:00:00Z',
                  'is_admin': admin,
                  'profiles': {
                    'id': firstFeedUser,
                    'full_name': 'Local member',
                  },
                },
              {
                'conversation_id': 'group-fixture',
                'user_id': secondFeedUser,
                'joined_at': '2026-01-01T00:00:00Z',
                'last_read_at': '2026-01-01T00:00:00Z',
                'is_admin': false,
                'profiles': {'id': secondFeedUser, 'full_name': 'Local peer'},
              },
            ],
          },
        ]),
        200,
        request: request,
        headers: {'content-type': 'application/json'},
      );
    }
    return super.respond(request);
  }
}

void main() {
  for (final (member, admin) in [(true, false), (true, true), (false, false)]) {
    testWidgets(
      'group details require current membership $member and management capability $admin',
      (tester) async {
        final backend = _GroupBackend(member: member, admin: admin);
        final client = (await tester.runAsync(
          () async => backend.createClient(),
        ))!;
        final container = (await tester.runAsync(
          () => feedTestContainer(client),
        ))!;
        final initial = ConversationRecord(
          id: 'group-fixture',
          isGroup: true,
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        );
        try {
          await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: TranslationProvider(
                child: MaterialApp(
                  theme: AppTheme.darkTheme,
                  home: ChatGroupDetails(conversation: initial),
                ),
              ),
            ),
          );
          for (var i = 0; i < 20; i++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 10)),
            );
            await tester.pump();
          }
          if (!member) {
            expect(find.text(t.messaging.unavailable), findsOneWidget);
            expect(find.text('Local peer'), findsNothing);
            expect(
              find.text(t.messaging.workspace.manage_members),
              findsNothing,
            );
          } else {
            expect(find.text('Local peer'), findsOneWidget);
            expect(find.text('Local member'), findsOneWidget);
            expect(
              find.text(t.messaging.workspace.manage_members),
              admin ? findsOneWidget : findsNothing,
            );
            await tester.enterText(find.byType(TextField), 'peer');
            await tester.pump();
            expect(find.text('Local peer'), findsOneWidget);
            expect(find.text('Local member'), findsNothing);
          }
          expect(backend.mutations, 0);
          expect(tester.takeException(), isNull);
        } finally {
          await tester.pumpWidget(const SizedBox.shrink());
          container.dispose();
          await tester.runAsync(client.dispose);
        }
      },
    );
  }
}
