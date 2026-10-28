import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/feed/presentation/providers/feed_provider.dart';
import 'package:horus/features/feed/presentation/screens/feed_screen.dart';
import 'package:http/http.dart' as http;

import '../support/feed_test_backend.dart';

class _FilterBackend extends FeedTestBackend {
  @override
  Future<http.Response> respond(http.Request request) async {
    final response = await super.respond(request);
    if (!request.url.path.endsWith('/posts') || request.method != 'GET') {
      return response;
    }
    final offset = int.parse(request.url.queryParameters['offset'] ?? '0');
    final rows = jsonDecode(response.body) as List<dynamic>;
    for (final row in rows.cast<Map<String, dynamic>>()) {
      final announcement =
          request.url.queryParameters['type'] == 'eq.announcement';
      row['type'] = announcement ? 'announcement' : 'text';
      row['content'] = announcement && offset > 0
          ? 'Later announcement result'
          : 'Earlier post ${row['id']}';
    }
    return http.Response(
      jsonEncode(rows),
      200,
      headers: response.headers,
      request: request,
    );
  }
}

void main() {
  testWidgets('announcements load a later server-filtered page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    final backend = _FilterBackend();
    final client = (await tester.runAsync(() async => backend.createClient()))!;
    final container = (await tester.runAsync(() => feedTestContainer(client)))!;
    try {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TranslationProvider(
            child: MaterialApp(
              theme: AppTheme.lightThemeFor(const Locale('en')),
              home: const FeedScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(ChoiceChip, t.extracted.announcements),
      );
      await tester.pumpAndSettle();
      expect(find.text(t.feed.emptyTitle), findsNothing);
      await tester.runAsync(
        () => container.read(feedProvider.notifier).loadMore(),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Later announcement result'),
        500,
        scrollable: find
            .descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      for (
        var i = 0;
        i < 50 && find.text('Later announcement result').evaluate().isEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump();
      }
      expect(find.text('Later announcement result'), findsOneWidget);
      expect(container.read(feedProvider).requireValue, hasLength(21));
      expect(
        backend.requests.where(
          (request) =>
              request.url.path.endsWith('/posts') &&
              request.url.queryParameters['offset'] == '20' &&
              request.url.queryParameters['type'] == 'eq.announcement',
        ),
        hasLength(1),
      );
      expect(tester.takeException(), isNull);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(() async {
        container.dispose();
        await client.dispose();
      });
    }
  });
}
