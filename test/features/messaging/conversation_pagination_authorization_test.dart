import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/messaging/presentation/screens/conversation_list_screen.dart';
import 'package:http/http.dart' as http;
import 'support/realtime_test_cleanup.dart';

import '../feed/support/feed_test_backend.dart';

// Keep production identity hydration, providers and repository. Only HTTP is
// synthetic; a held response represents a page issued before scope/refresh.
class _PaginationBackend extends FeedTestBackend {
  _PaginationBackend() {
    grantMessaging = true;
  }
  bool narrowed = false;
  Completer<void>? pageStarted;
  final offsets = <int>[];

  @override
  Future<http.Response> respond(http.Request request) async {
    if (request.url.path.endsWith('/role_permissions')) {
      final response = await super.respond(request);
      final permissions = jsonDecode(response.body) as List<dynamic>;
      permissions.add({
        'role_id': 'student-role',
        'permissions': {'id': 'forums', 'code': 'forums.access'},
      });
      return http.Response(
        jsonEncode(permissions),
        200,
        headers: response.headers,
        request: request,
      );
    }
    if (!request.url.path.endsWith('/conversations')) {
      return super.respond(request);
    }
    final offset = int.parse(request.url.queryParameters['offset'] ?? '0');
    offsets.add(offset);
    final scope = narrowed ? 'Scoped' : 'Original';
    final gate = pageGate;
    if (offset > 0 && gate != null) {
      final started = pageStarted;
      if (started != null && !started.isCompleted) started.complete();
      await gate.future;
    }
    return http.Response(
      jsonEncode([
        for (var i = offset; i < offset + 30; i++)
          {
            'id': '$scope-thread-$i',
            'title': '$scope $i',
            'is_group': true,
            'created_at': '2026-01-01T00:00:00Z',
            'updated_at': '2026-01-03T00:00:00Z',
            'conversation_members': [
              {
                'conversation_id': '$scope-thread-$i',
                'user_id': firstFeedUser,
                'joined_at': '2026-01-01T00:00:00Z',
                'last_read_at': '2026-01-02T00:00:00Z',
                'is_admin': false,
                'is_muted': false,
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

Future<void> _loadPage(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text(t.messaging.load_more),
    500,
    scrollable: find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.tap(find.text(t.messaging.load_more));
}

Future<void> _sameUserAuthorizationRefresh(
  WidgetTester tester,
  ProviderContainer container,
  _PaginationBackend backend,
) async {
  final previous = container.read(authControllerProvider);
  backend.grantRead = false;
  WidgetsBinding.instance.handleAppLifecycleStateChanged(
    AppLifecycleState.inactive,
  );
  WidgetsBinding.instance.handleAppLifecycleStateChanged(
    AppLifecycleState.resumed,
  );
  await tester.runAsync(() => waitForFeedIdentity(container, firstFeedUser));
  final current = container.read(authControllerProvider);
  expect(identical(current, previous), isFalse);
  expect(current.user?.id, previous.user?.id);
  expect(current.hasPermission(RolePermission.accessForums), isTrue);
  expect(current.hasPermission(RolePermission.viewProfile), isFalse);
  await tester.pump();
  await tester.runAsync(
    () async => Future<void>.delayed(const Duration(milliseconds: 20)),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final scenario in [
    'cached page',
    'pending authorization',
    'pending refresh',
  ]) {
    testWidgets('inbox discards $scenario after scope or refresh replacement', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final backend = _PaginationBackend();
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
                theme: AppTheme.lightThemeFor(const Locale('en')),
                home: const ConversationListScreen(),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.runAsync(
          () async => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pumpAndSettle();
        if (scenario != 'cached page') {
          backend.pageGate = Completer<void>();
          backend.pageStarted = Completer<void>();
        }
        await _loadPage(tester);
        if (scenario == 'cached page') {
          await tester.runAsync(
            () async => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pumpAndSettle();
          await tester.enterText(find.byType(TextField), 'Original 30');
          await tester.pumpAndSettle();
          expect(find.widgetWithText(ListTile, 'Original 30'), findsOneWidget);
        } else {
          await tester.runAsync(
            () =>
                backend.pageStarted!.future.timeout(const Duration(seconds: 3)),
          );
        }
        backend.narrowed = true;
        if (scenario == 'pending refresh') {
          await tester.tap(find.byTooltip(t.messaging.refresh));
          await tester.pump();
          await tester.runAsync(
            () async => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pumpAndSettle();
        } else {
          await _sameUserAuthorizationRefresh(tester, container, backend);
        }
        if (backend.pageGate case final gate?) {
          backend.pageGate = null;
          await tester.runAsync(() async {
            gate.complete();
            await Future<void>.delayed(const Duration(milliseconds: 20));
          });
          await tester.pumpAndSettle();
        }
        // Filtering makes any reintroduced supplemental record observable,
        // independent of the list's prior scroll offset or lazy rendering.
        await tester.enterText(find.byType(TextField), 'Original 30');
        await tester.pumpAndSettle();
        expect(find.widgetWithText(ListTile, 'Original 30'), findsNothing);
        expect(find.text(t.messaging.load_more), findsOneWidget);
        await _loadPage(tester);
        await tester.runAsync(
          () async => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'Scoped 30');
        await tester.pumpAndSettle();
        expect(find.widgetWithText(ListTile, 'Scoped 30'), findsOneWidget);
        expect(backend.offsets.where((offset) => offset > 0), [30, 30]);
        expect(tester.takeException(), isNull);
      } finally {
        final gate = backend.pageGate;
        if (gate != null && !gate.isCompleted) gate.complete();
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
