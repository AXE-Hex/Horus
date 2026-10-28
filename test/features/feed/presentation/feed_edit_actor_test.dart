import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/feed/presentation/providers/feed_provider.dart';
import 'package:horus/features/feed/presentation/screens/feed_screen.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;
import '../support/feed_test_backend.dart';

class _EditBackend extends FeedTestBackend {
  Completer<void>? editGate;
  int edits = 0;
  Map<String, dynamic>? editedPayload;
  @override
  Future<http.Response> respond(http.Request request) async {
    if (request.method != 'PATCH') {
      final response = await super.respond(request);
      if (request.method == 'GET' &&
          request.url.path.endsWith('/posts') &&
          editedPayload != null) {
        final rows = jsonDecode(response.body) as List;
        return http.Response(
          jsonEncode([
            for (final row in rows)
              if ((row as Map)['id'] == 'post-$firstFeedUser-0')
                {...row, ...editedPayload!}
              else
                row,
          ]),
          response.statusCode,
          headers: response.headers,
          request: request,
        );
      }
      return response;
    }
    requests.add(request);
    edits++;
    editedPayload = jsonDecode(request.body) as Map<String, dynamic>;
    if (editGate case final gate?) await gate.future;
    return http.Response(
      jsonEncode({
        ...FeedTestBackend.post(firstFeedUser, 0),
        ...editedPayload!,
      }),
      200,
      headers: {'content-type': 'application/json'},
      request: request,
    );
  }
}

Future<void> _openAction(WidgetTester tester, String label) async {
  final menu = find.byType(PopupMenuButton<String>).first;
  await tester.ensureVisible(menu);
  await tester.pumpAndSettle();
  await tester.tap(menu);
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

Future<void> _switchAccount(
  WidgetTester tester,
  ProviderContainer container,
  SupabaseClient client,
) async {
  await tester.runAsync(() async {
    await recoverFeedUser(client, secondFeedUser);
    await waitForFeedIdentity(container, secondFeedUser);
  });
  await tester.runAsync(() => container.read(feedProvider.future));
  await tester.pumpAndSettle();
}

void main() {
  for (final scenario in [
    'draft',
    'pending edit',
    'delete confirmation',
    'owner actions',
  ]) {
    testWidgets('post ownership boundary: $scenario', (tester) async {
      GoogleFonts.config.allowRuntimeFetching = false;
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final backend = _EditBackend();
      final client = (await tester.runAsync(
        () async => backend.createClient(),
      ))!;
      final container = (await tester.runAsync(
        () => feedTestContainer(client),
      ))!;
      try {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TranslationProvider(
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                home: const FeedScreen(),
              ),
            ),
          ),
        );
        await tester.runAsync(() => container.read(feedProvider.future));
        await tester.pumpAndSettle();
        if (scenario == 'delete confirmation') {
          await _openAction(tester, t.extracted.delete);
          expect(find.text(t.feed.deletePostTitle), findsOneWidget);
          await _switchAccount(tester, container, client);
          expect(find.text(t.feed.deletePostTitle), findsNothing);
          expect(backend.requests.where((r) => r.method == 'DELETE'), isEmpty);
        } else {
          await _openAction(tester, t.extracted.edit_post);
          await tester.enterText(
            find.byType(TextField),
            'Private draft from account A',
          );
          if (scenario != 'draft') {
            if (scenario == 'pending edit') {
              backend.editGate = Completer<void>();
            }
            await tester.tap(find.text(t.extracted.save_changes));
            for (var i = 0; i < 50 && backend.edits == 0; i++) {
              await tester.runAsync(
                () => Future<void>.delayed(const Duration(milliseconds: 5)),
              );
              await tester.pump();
            }
            expect(backend.edits, 1);
          }
          if (scenario == 'owner actions') {
            for (
              var i = 0;
              i < 50 && find.byType(TextField).evaluate().isNotEmpty;
              i++
            ) {
              await tester.runAsync(
                () => Future<void>.delayed(const Duration(milliseconds: 5)),
              );
              await tester.pump();
            }
            await tester.pumpAndSettle();
            expect(
              backend.editedPayload!['content'],
              'Private draft from account A',
            );
            expect(find.byType(TextField), findsNothing);
            expect(find.text('Private draft from account A'), findsOneWidget);
            await _openAction(tester, t.extracted.delete);
            await tester.tap(
              find.widgetWithText(TextButton, t.extracted.delete),
            );
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 20)),
            );
            await tester.pumpAndSettle();
            expect(
              backend.requests.where((r) => r.method == 'DELETE'),
              hasLength(1),
            );
            expect(container.read(feedProvider).requireValue, hasLength(19));
          } else {
            await _switchAccount(tester, container, client);
            expect(find.byType(TextField), findsNothing);
            expect(find.text('Private draft from account A'), findsNothing);
            final current = container.read(feedProvider).requireValue;
            expect(current, hasLength(20));
            expect(
              current.every((post) => post.authorId == secondFeedUser),
              isTrue,
            );
            final reads = backend.requests
                .where(
                  (r) => r.method == 'GET' && r.url.path.endsWith('/posts'),
                )
                .length;
            backend.editGate?.complete();
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 20)),
            );
            await tester.pumpAndSettle();
            expect(
              backend.requests
                  .where(
                    (r) => r.method == 'GET' && r.url.path.endsWith('/posts'),
                  )
                  .length,
              reads,
            );
            expect(backend.edits, scenario == 'pending edit' ? 1 : 0);
          }
        }
        expect(tester.takeException(), isNull);
      } finally {
        if (backend.editGate case final gate? when !gate.isCompleted) {
          gate.complete();
        }
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await tester.runAsync(client.dispose);
      }
    });
  }
}
