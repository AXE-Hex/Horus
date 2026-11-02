import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/feed/domain/models/post_model.dart';
import 'package:horus/features/feed/presentation/providers/feed_provider.dart';
import 'package:http/http.dart' as http;

import '../support/feed_test_backend.dart';

class _AnnouncementsBackend extends FeedTestBackend {
  Completer<void>? announcementGate;

  @override
  Future<http.Response> respond(http.Request request) async {
    if (request.url.path.endsWith('/posts') && request.method == 'GET') {
      requests.add(request);
      final announcement =
          request.url.queryParameters['type'] == 'eq.announcement';
      if (announcement && announcementGate != null) {
        await announcementGate!.future;
      }
      final offset = int.parse(request.url.queryParameters['offset'] ?? '0');
      final count = offset == 0 ? 20 : 1;
      final rows = List.generate(count, (i) {
        final row = FeedTestBackend.post(firstFeedUser, offset + i);
        row['id'] = '${announcement ? 'announcement' : 'all'}-${offset + i}';
        row['type'] = announcement ? 'announcement' : 'text';
        return row;
      });
      return http.Response(
        jsonEncode(rows),
        200,
        headers: {'content-type': 'application/json'},
        request: request,
      );
    }
    return super.respond(request);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'announcements filter is applied before pagination and survives refresh',
    () async {
      final backend = _AnnouncementsBackend();
      final client = backend.createClient();
      final container = await feedTestContainer(client);
      addTearDown(() async {
        container.dispose();
        await client.dispose();
      });
      await container.read(feedProvider.future);
      final notifier = container.read(feedProvider.notifier);
      await notifier.selectFilter(FeedFilter.announcements);
      await notifier.loadMore();
      expect(container.read(feedProvider).requireValue, hasLength(21));
      expect(
        container
            .read(feedProvider)
            .requireValue
            .every((p) => p.type == PostType.announcement),
        isTrue,
      );
      await notifier.refresh();
      final requests = backend.requests
          .where((r) => r.url.path.endsWith('/posts'))
          .toList();
      expect(requests.map((r) => r.url.queryParameters['type']), [
        null,
        'eq.announcement',
        'eq.announcement',
        'eq.announcement',
      ]);
      expect(requests.map((r) => r.url.queryParameters['offset']), [
        '0',
        '0',
        '20',
        '0',
      ]);
    },
  );

  test('changing filters discards an older in-flight response', () async {
    final backend = _AnnouncementsBackend()
      ..announcementGate = Completer<void>();
    final client = backend.createClient();
    final container = await feedTestContainer(client);
    addTearDown(() async {
      container.dispose();
      await client.dispose();
    });
    await container.read(feedProvider.future);
    final notifier = container.read(feedProvider.notifier);
    final previous = notifier.selectFilter(FeedFilter.announcements);
    await notifier.selectFilter(FeedFilter.all);
    backend.announcementGate!.complete();
    await previous;
    expect(notifier.filter, FeedFilter.all);
    expect(container.read(feedProvider).requireValue.first.id, 'all-0');
  });
}
