import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/shared/presentation/providers/notification_provider.dart';
import 'package:horus/features/shared/presentation/screens/notifications_screen.dart';
import 'package:http/http.dart' as http;

import '../feed/support/feed_test_backend.dart';
import '../messaging/support/realtime_test_cleanup.dart';

class _NotificationBackend extends FeedTestBackend {
  final release = Completer<void>();
  final received = Completer<void>();
  bool acknowledge = true;
  String action = '/profile';

  @override
  Future<http.Response> respond(http.Request request) async {
    final path = request.url.path;
    if (path.endsWith('/role_permissions')) {
      return _response(request, [
        for (final code in [
          'profiles.read',
          'profiles.self_edit',
          'notifications.read',
        ])
          {
            'role_id': 'student-role',
            'permissions': {'id': code, 'code': code},
          },
      ]);
    }
    if (!path.endsWith('/notifications')) return super.respond(request);
    if (request.method == 'PATCH') {
      if (!received.isCompleted) received.complete();
      await release.future;
      return _response(request, [
        if (acknowledge) {'id': 'notice'},
      ]);
    }
    return _response(request, [
      {
        'id': 'notice',
        'user_id': firstFeedUser,
        'title': 'Review your profile',
        'message': 'Profile update available',
        'type': 'info',
        'is_read': false,
        'created_at': '2026-11-10T10:00:00Z',
        'action_url': action,
      },
    ]);
  }

  http.Response _response(http.Request request, Object body) => http.Response(
    jsonEncode(body),
    200,
    request: request,
    headers: {'content-type': 'application/json'},
  );
}

Future<void> _drain(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 30)),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final scenario in ['current', 'covered', 'unacknowledged', 'unsafe']) {
    testWidgets('notification $scenario acknowledgment owns only its route', (
      tester,
    ) async {
      LocaleSettings.setLocale(AppLocale.en);
      final backend = _NotificationBackend()
        ..acknowledge = scenario != 'unacknowledged'
        ..action = scenario == 'unsafe'
            ? 'https://example.invalid'
            : '/profile';
      final client = (await tester.runAsync(
        () async => backend.createClient(),
      ))!;
      final container = (await tester.runAsync(
        () => feedTestContainer(client),
      ))!;
      final router = GoRouter(
        initialLocation: '/notifications',
        routes: [
          GoRoute(
            path: '/notifications',
            builder: (_, _) => const NotificationsScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (_, _) =>
                const Scaffold(body: Text('Profile destination')),
          ),
          GoRoute(
            path: '/other',
            builder: (_, _) => const Scaffold(body: Text('Newer destination')),
          ),
        ],
      );
      try {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TranslationProvider(
              child: MaterialApp.router(
                routerConfig: router,
                theme: AppTheme.darkThemeFor(const Locale('en')),
              ),
            ),
          ),
        );
        await _drain(tester);
        expect(find.text('Review your profile'), findsOneWidget);
        await tester.tap(find.text('Review your profile'));
        await _drain(tester);
        expect(backend.received.isCompleted, isTrue);
        if (scenario == 'covered') {
          unawaited(router.push('/other'));
          await tester.pumpAndSettle();
          expect(find.text('Newer destination'), findsOneWidget);
        }
        backend.release.complete();
        await _drain(tester);
        expect(
          find.text('Profile destination'),
          scenario == 'current' ? findsOneWidget : findsNothing,
        );
        if (scenario == 'covered') {
          expect(find.text('Newer destination'), findsOneWidget);
        } else if (scenario != 'current') {
          expect(find.byType(NotificationsScreen), findsOneWidget);
        }
        final page = container
            .read(notificationControllerProvider)
            .requireValue;
        expect(page.items.single.isRead, backend.acknowledge);
        expect(page.updateFailed, !backend.acknowledge);
        expect(tester.takeException(), isNull);
      } finally {
        if (!backend.release.isCompleted) backend.release.complete();
        await _drain(tester);
        await tester.pumpWidget(const SizedBox.shrink());
        router.dispose();
        container.dispose();
        await tester.runAsync(() async {
          await client.removeAllChannels();
          await client.dispose();
        });
        await finishRealtimeTestCleanup(tester, client);
      }
    });
  }
}
