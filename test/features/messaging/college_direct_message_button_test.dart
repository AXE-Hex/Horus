import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/messaging/presentation/widgets/college_direct_message_button.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, AuthClientOptions;

import '../../core/router/support/deep_link_fixture.dart'
    show FixtureAuth, fixtureAuth, targetId;

class _Backend {
  bool allowed = true;
  bool denyOpen = false;
  int opens = 0;
  Completer<void>? pendingOpen;

  Future<http.Response> respond(http.Request request) async {
    Object body;
    var status = 200;
    if (request.url.path.endsWith('/can_message_college_member')) {
      body = allowed;
    } else if (request.url.path.endsWith('/open_college_direct_conversation')) {
      opens++;
      await pendingOpen?.future;
      status = denyOpen ? 403 : 200;
      body = denyOpen ? {'code': '42501', 'message': 'Denied'} : 'thread-id';
    } else {
      throw StateError('Unexpected HTTP request ${request.url.path}');
    }
    return http.Response(
      jsonEncode(body),
      status,
      request: request,
      headers: {'content-type': 'application/json'},
    );
  }
}

Future<FixtureAuth> _pump(WidgetTester tester, _Backend backend) async {
  await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
  final identity = FixtureAuth(fixtureAuth());
  final client = (await tester.runAsync(
    () async => SupabaseClient(
      'http://127.0.0.1:1',
      'fixture-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient(backend.respond),
    ),
  ))!;
  final container = ProviderContainer(
    overrides: [
      authControllerProvider.overrideWith(() => identity),
      supabaseClientProvider.overrideWithValue(client),
    ],
  );
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) =>
            const Scaffold(body: CollegeDirectMessageButton(peerId: targetId)),
      ),
      GoRoute(
        path: '/conversations/:id',
        builder: (_, state) =>
            Scaffold(body: Text('Opened ${state.pathParameters['id']}')),
      ),
    ],
  );
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    router.dispose();
    container.dispose();
    await tester.runAsync(() => client.dispose());
  });
  await tester.pumpWidget(
    TranslationProvider(
      child: UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    ),
  );
  await _flush(tester);
  return identity;
}

Future<void> _flush(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 20)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('same-frame repeated open creates one request and route', (
    tester,
  ) async {
    final backend = _Backend()..pendingOpen = Completer<void>();
    await _pump(tester, backend);
    try {
      final action = find.text(t.messaging.new_message);
      await tester.tap(action);
      await tester.tap(action);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      expect(backend.opens, 1);
      backend.pendingOpen!.complete();
      await _flush(tester);
      expect(find.text('Opened thread-id'), findsOneWidget);
      GoRouter.of(tester.element(find.text('Opened thread-id'))).pop();
      await _flush(tester);
      expect(find.text(t.messaging.new_message), findsOneWidget);
      expect(find.text('Opened thread-id'), findsNothing);
      expect(tester.takeException(), isNull);
    } finally {
      if (!backend.pendingOpen!.isCompleted) backend.pendingOpen!.complete();
    }
  });
  testWidgets(
    'directory profile denied by backend has no direct message action',
    (tester) async {
      final backend = _Backend()..allowed = false;
      await _pump(tester, backend);
      expect(find.text(t.messaging.new_message), findsNothing);
      expect(backend.opens, 0);
    },
  );

  testWidgets(
    'authorized direct action opens the persisted conversation route',
    (tester) async {
      final backend = _Backend();
      await _pump(tester, backend);
      await tester.tap(find.text(t.messaging.new_message));
      await _flush(tester);
      expect(find.text('Opened thread-id'), findsOneWidget);
      expect(backend.opens, 1);
    },
  );

  testWidgets(
    'revoked permission is visible and retry opens after authorization recovers',
    (tester) async {
      final backend = _Backend()..denyOpen = true;
      await _pump(tester, backend);
      await tester.tap(find.text(t.messaging.new_message));
      await _flush(tester);
      expect(find.text(t.messaging.start_failed), findsOneWidget);
      expect(find.text('Opened thread-id'), findsNothing);
      backend.denyOpen = false;
      await tester.tap(find.text(t.messaging.new_message));
      await _flush(tester);
      expect(find.text('Opened thread-id'), findsOneWidget);
    },
  );

  testWidgets('pending open cannot navigate after an account switch', (
    tester,
  ) async {
    final backend = _Backend()..pendingOpen = Completer<void>();
    final identity = await _pump(tester, backend);
    try {
      await tester.tap(find.text(t.messaging.new_message));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      expect(backend.opens, 1);
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(
        button.onPressed,
        isNull,
        reason: 'Pending open must disable duplicate taps.',
      );
      identity.changeIdentity(fixtureAuth(id: targetId));
      await tester.pump();
      backend.pendingOpen!.complete();
      await _flush(tester);
      expect(find.text('Opened thread-id'), findsNothing);
      expect(
        find.text(t.messaging.new_message),
        findsNothing,
        reason: 'Self messaging is unavailable.',
      );
      expect(tester.takeException(), isNull);
    } finally {
      if (!backend.pendingOpen!.isCompleted) backend.pendingOpen!.complete();
    }
  });
}
