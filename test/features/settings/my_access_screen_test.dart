import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/core/router/routes/settings_routes.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/settings/presentation/screens/my_access_screen.dart';
import 'package:horus/features/navigation/presentation/screens/domain_landing_screen.dart';
import 'package:horus/features/settings/presentation/screens/settings_screen.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, User, SignOutScope;

import '../feed/support/feed_test_backend.dart';
import '../messaging/support/realtime_test_cleanup.dart';

class _AccessBackend extends FeedTestBackend {
  Completer<void>? holdSecondProfile;
  bool failProfile = false;
  int profileReads = 0;
  bool reviewerApi = false;
  bool platformOwner = false;
  bool platformStepUp = false;
  final createdRoles = <Object?>[];
  bool transferApi = false;
  bool catalogApi = false;
  bool permissionHistoryApi = false;
  static const historyCursor = '00000000-0000-4000-9000-000000000009';
  final permissionHistoryRequests = <Map<String, dynamic>>[];
  bool parentInherited = false;
  static const hierarchyChild = '00000000-0000-4000-8000-000000000000';
  static const hierarchyParent = '00000000-0000-4000-8000-000000000001';
  final hierarchyWrites = <Object?>[];
  final catalogRequests = <Map<String, dynamic>>[];
  bool transferAccepted = false;
  static const transferId = 'dddddddd-dddd-4ddd-8ddd-dddddddddddd';
  final transferRequests = <Object?>[];
  final transferAccepts = <Object?>[];
  bool failWithdrawalOnce = false;
  bool requestWithdrawn = false;
  final withdrawalPayloads = <Map<String, dynamic>>[];
  Completer<void>? holdSecondHistory;

  http.Response _json(http.Request request, Object data, {int status = 200}) =>
      http.Response(
        jsonEncode(data),
        status,
        request: request,
        headers: {'content-type': 'application/json'},
      );

  @override
  Future<http.Response> respond(http.Request request) async {
    final second =
        request.headers['authorization']?.contains(secondFeedUser) ?? false;
    if (request.url.path.endsWith('/get_my_platform_transfer_workspace')) {
      if (!transferApi) {
        return _json(request, {
          'code': 'PGRST202',
          'message': 'Missing function',
        }, status: 404);
      }
      final isOwner = second == transferAccepted;
      final expiry = DateTime.now()
          .toUtc()
          .add(const Duration(hours: 12))
          .toIso8601String();
      return _json(request, {
        'request_allowed': isOwner && platformStepUp,
        'request_step_up_required': isOwner && !platformStepUp,
        'request_access_until': isOwner && platformStepUp ? expiry : null,
        'transfers': [
          if (transferRequests.isNotEmpty && (!transferAccepted || isOwner))
            {
              'id': transferId,
              'direction': second ? 'incoming' : 'outgoing',
              'state': transferAccepted ? 'accepted' : 'requested',
              'expires_at': expiry,
              'allowed': !transferAccepted && platformStepUp,
              'step_up_required': !transferAccepted && !platformStepUp,
              'access_until': !transferAccepted && platformStepUp
                  ? expiry
                  : null,
            },
        ],
      });
    }
    if (request.url.path.endsWith('/request_platform_ownership_transfer')) {
      expect(second, isFalse);
      transferRequests.add(jsonDecode(request.body));
      return _json(request, transferId);
    }
    if (request.url.path.endsWith('/accept_platform_ownership_transfer')) {
      expect(second, isTrue);
      transferAccepts.add(jsonDecode(request.body));
      transferAccepted = true;
      return _json(request, 2);
    }
    if (request.url.path.endsWith('/list_authorization_role_catalog')) {
      expect(catalogApi && platformStepUp && !second, isTrue);
      final payload = jsonDecode(request.body) as Map<String, dynamic>;
      catalogRequests.add(payload);
      return _json(request, [
        for (var index = 0; index <= 20; index++)
          if (payload['p_domain'] == 'academic' &&
              (payload['p_after_code'] == null || index == 20))
            {
              'role_id':
                  '00000000-0000-4000-8000-${index.toString().padLeft(12, '0')}',
              'role_code': 'fixture_${index.toString().padLeft(2, '0')}',
              'is_active': false,
            },
      ]);
    }
    if (request.url.path.endsWith('/list_authorization_role_parent_options')) {
      expect(catalogApi && platformStepUp && !second, isTrue);
      expect(jsonDecode(request.body), {
        'p_child_role_id': hierarchyChild,
        'p_after_code': null,
        'p_limit': 21,
      });
      return _json(request, [
        {
          'role_id': hierarchyParent,
          'role_code': 'fixture_01',
          'is_active': false,
          'is_inherited': parentInherited,
          'change_allowed': true,
        },
        {
          'role_id': '00000000-0000-4000-8000-000000000002',
          'role_code': 'fixture_02',
          'is_active': false,
          'is_inherited': false,
          'change_allowed': false,
        },
      ]);
    }
    if (request.url.path.endsWith('/set_authorization_role_parent')) {
      expect(catalogApi && platformStepUp && !second, isTrue);
      final payload = jsonDecode(request.body) as Map<String, dynamic>;
      hierarchyWrites.add(payload);
      parentInherited = payload['p_inherited'] as bool;
      return _json(request, true);
    }
    if (request.url.path.endsWith('/check_my_authorization')) {
      if (!platformOwner) {
        return http.Response(
          '{"code":"PGRST202","message":"Missing function"}',
          404,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }
      expect(jsonDecode(request.body), {
        'p_operations': [
          'platform.ownership.read_self',
          'platform.roles.create',
          'platform.roles.read_catalog',
        ],
      });
      final allowed = second == transferAccepted;
      return http.Response(
        jsonEncode([
          {
            'decision_id': 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
            'operation_code': 'platform.ownership.read_self',
            'allowed': allowed,
            'reason_code': allowed ? 'allowed' : 'access_unavailable',
            'scope_type': allowed ? 'platform' : null,
            'policy_version': allowed ? 1 : null,
            'expires_at': null,
          },
          {
            'decision_id': 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
            'operation_code': 'platform.roles.create',
            'allowed': allowed && platformStepUp,
            'reason_code': !allowed
                ? 'access_unavailable'
                : platformStepUp
                ? 'allowed'
                : 'step_up_required',
            'scope_type': allowed && platformStepUp ? 'platform' : null,
            'policy_version': allowed && platformStepUp ? 1 : null,
            'expires_at': allowed && platformStepUp
                ? DateTime.now()
                      .toUtc()
                      .add(const Duration(minutes: 5))
                      .toIso8601String()
                : null,
          },
          {
            'decision_id': 'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee',
            'operation_code': 'platform.roles.read_catalog',
            'allowed': catalogApi && allowed && platformStepUp,
            'reason_code': catalogApi && allowed
                ? platformStepUp
                      ? 'allowed'
                      : 'step_up_required'
                : 'access_unavailable',
            'scope_type': catalogApi && allowed && platformStepUp
                ? 'platform'
                : null,
            'policy_version': catalogApi && allowed && platformStepUp
                ? 1
                : null,
            'expires_at': catalogApi && allowed && platformStepUp
                ? DateTime.now()
                      .toUtc()
                      .add(const Duration(minutes: 5))
                      .toIso8601String()
                : null,
          },
        ]),
        200,
        request: request,
        headers: {'content-type': 'application/json'},
      );
    }
    if (request.url.path.endsWith('/create_authorization_role')) {
      createdRoles.add(jsonDecode(request.body));
      return http.Response(
        '"cccccccc-cccc-4ccc-8ccc-cccccccccccc"',
        200,
        request: request,
        headers: {'content-type': 'application/json'},
      );
    }
    if (request.url.path.endsWith('/h13_list_my_permission_requests')) {
      if (!permissionHistoryApi) {
        return _json(request, {
          'code': 'PGRST202',
          'message': 'Missing function',
        }, status: 404);
      }
      final payload = jsonDecode(request.body) as Map<String, dynamic>;
      permissionHistoryRequests.add(payload);
      final hasCursor = payload['p_after_request_id'] == historyCursor;
      return _json(request, [
        if (!second)
          for (var i = hasCursor ? 10 : 0; i <= 10; i++)
            {
              'request_id':
                  '00000000-0000-4000-9000-${i.toString().padLeft(12, '0')}',
              'permission_key': 'fixture.permission.$i',
              'state': i == 10 ? 'withdrawn' : 'submitted',
              'created_at': '2026-11-01T00:00:00Z',
            },
      ]);
    }
    if (request.url.path.endsWith('/h13_list_my_reviewer_requests')) {
      if (!reviewerApi) {
        return http.Response(
          '{"code":"PGRST202","message":"Missing function"}',
          404,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }
      final second = request.headers['authorization']!.contains(secondFeedUser);
      if (second) await holdSecondHistory?.future;
      return http.Response(
        jsonEncode([
          {
            'id': second ? secondFeedUser : firstFeedUser,
            'decision_code': second ? 'DEC-002' : 'DEC-001',
            'revision': requestWithdrawn ? 2 : 1,
            'state': requestWithdrawn ? 'withdrawn' : 'submitted',
            'created_at': '2026-11-01T00:00:00Z',
          },
        ]),
        200,
        request: request,
        headers: {'content-type': 'application/json'},
      );
    }
    if (request.url.path.endsWith('/h13_withdraw_my_reviewer_request')) {
      final payload = jsonDecode(request.body) as Map<String, dynamic>;
      withdrawalPayloads.add(payload);
      if (failWithdrawalOnce) {
        failWithdrawalOnce = false;
        return http.Response(
          '{"code":"40001","message":"Synthetic failure"}',
          409,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }
      requestWithdrawn = true;
      return http.Response(
        jsonEncode(payload['p_request_id']),
        200,
        request: request,
        headers: {'content-type': 'application/json'},
      );
    }
    if (request.url.path.endsWith('/logout')) {
      return http.Response('', 204, request: request);
    }
    if (request.url.path.endsWith('/profiles')) {
      profileReads++;
      if (request.url.queryParameters['id'] == 'eq.$secondFeedUser') {
        await holdSecondProfile?.future;
      }
      if (failProfile) {
        return http.Response(
          '{"code":"42501","message":"Synthetic denied profile"}',
          403,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }
    }
    return super.respond(request);
  }
}

Future<void> _drain(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 30)),
  );
  await tester.pump();
}

class _AccessHarness {
  _AccessHarness(this.client, this.container, this.router);
  final SupabaseClient client;
  final ProviderContainer container;
  final GoRouter router;

  static Future<_AccessHarness> open(
    WidgetTester tester,
    _AccessBackend backend, {
    AppLocale locale = AppLocale.en,
    bool dark = false,
    String location = '/my-access',
    double scale = 1,
  }) async {
    await tester.runAsync(() => LocaleSettings.setLocale(locale));
    SharedPreferences.setMockInitialValues({});
    final client = (await tester.runAsync(() async => backend.createClient()))!;
    final container = (await tester.runAsync(() => feedTestContainer(client)))!;
    final router = GoRouter(
      initialLocation: location,
      routes: [
        ...settingsRoutes,
        GoRoute(
          path: '/more',
          builder: (_, _) => const ProfileMoreLandingScreen(),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TranslationProvider(
          child: MaterialApp.router(
            routerConfig: router,
            locale: locale.flutterLocale,
            supportedLocales: AppLocaleUtils.supportedLocales,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: dark
                ? AppTheme.darkThemeFor(locale.flutterLocale)
                : AppTheme.lightThemeFor(locale.flutterLocale),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: RepaintBoundary(
                key: const ValueKey('my-access-frame'),
                child: child!,
              ),
            ),
          ),
        ),
      ),
    );
    await _drain(tester);
    await tester.pumpAndSettle();
    return _AccessHarness(client, container, router);
  }

  Future<void> close(WidgetTester tester, _AccessBackend backend) async {
    if (backend.holdSecondProfile case final gate? when !gate.isCompleted) {
      gate.complete();
    }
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
}

Future<void> _captureFrame(
  WidgetTester tester,
  String? directory,
  String name,
) async {
  if (directory == null) return;
  await tester.pumpAndSettle();
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('my-access-frame')),
  );
  await tester.runAsync(() async {
    await Directory(directory).create(recursive: true);
    final picture = await boundary.toImage(pixelRatio: 1);
    try {
      final bytes = await picture.toByteData(format: ui.ImageByteFormat.png);
      await File(
        '$directory/$name.png',
      ).writeAsBytes(bytes!.buffer.asUint8List());
    } finally {
      picture.dispose();
    }
  });
}

void main() {
  setUpAll(() async {
    for (final family in ['Inter', 'Cairo', 'NotoSansSC']) {
      await (FontLoader(
        family,
      )..addFont(rootBundle.load('assets/fonts/$family-Regular.ttf'))).load();
    }
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    await (FontLoader('packages/lucide_icons_flutter/Lucide')..addFont(
          rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'),
        ))
        .load();
  });

  testWidgets('platform ownership follows the server decision and account', (
    tester,
  ) async {
    final backend = _AccessBackend()..platformOwner = true;
    final h = await _AccessHarness.open(tester, backend);
    try {
      for (
        var i = 0;
        i < 10 && find.text(t.access.system_owner).evaluate().isEmpty;
        i++
      ) {
        await _drain(tester);
      }
      expect(find.text(t.access.system_owner), findsOneWidget);

      backend.holdSecondProfile = Completer<void>();
      await tester.runAsync(() => recoverFeedUser(h.client, secondFeedUser));
      await _drain(tester);
      expect(find.text(t.access.system_owner), findsNothing);
      backend.holdSecondProfile!.complete();
      await tester.runAsync(
        () => waitForFeedIdentity(h.container, secondFeedUser),
      );
      await _drain(tester);
      await tester.pumpAndSettle();
      expect(find.text('Fixture $secondFeedUser'), findsOneWidget);
      expect(find.text(t.access.system_owner), findsNothing);
    } finally {
      await h.close(tester, backend);
    }
  });

  testWidgets('an elevated owner can save an inactive role from My Access', (
    tester,
  ) async {
    final backend = _AccessBackend()
      ..platformOwner = true
      ..platformStepUp = true;
    final h = await _AccessHarness.open(tester, backend);
    try {
      final open = find.widgetWithText(OutlinedButton, t.access.create_role);
      for (var i = 0; i < 10 && open.evaluate().isEmpty; i++) {
        await _drain(tester);
      }
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      final field = find.byType(TextFormField);
      final save = find.widgetWithText(FilledButton, t.access.create_role);
      await tester.enterText(field, 'system_owner');
      await tester.tap(save);
      await tester.pump();
      expect(find.text(t.access.role_code_invalid), findsOneWidget);
      expect(backend.createdRoles, isEmpty);
      await tester.enterText(field, 'fixture_role');
      await tester.tap(save);
      await _drain(tester);
      await tester.pumpAndSettle();
      expect(backend.createdRoles, [
        {'p_domain': 'academic', 'p_code': 'fixture_role'},
      ]);
      expect(find.text(t.access.role_created), findsOneWidget);
    } finally {
      await h.close(tester, backend);
    }
  });

  testWidgets(
    'ownership transfer requires confirmation and follows the active account',
    (tester) async {
      final backend = _AccessBackend()
        ..platformOwner = true
        ..platformStepUp = true
        ..transferApi = true;
      final h = await _AccessHarness.open(tester, backend);

      Future<void> tapVisible(Finder target) async {
        for (var i = 0; i < 10 && target.evaluate().isEmpty; i++) {
          await _drain(tester);
        }
        expect(target, findsOneWidget);
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await _drain(tester);
        await tester.pumpAndSettle();
      }

      Future<void> switchAccount(String account) async {
        await tester.runAsync(() => recoverFeedUser(h.client, account));
        await tester.runAsync(() => waitForFeedIdentity(h.container, account));
        await _drain(tester);
        await tester.pumpAndSettle();
      }

      try {
        final request = find.widgetWithText(
          OutlinedButton,
          t.access.transfer_request,
        );
        await tapVisible(request);
        final field = find.byType(TextFormField);
        final submit = find.widgetWithText(
          FilledButton,
          t.access.transfer_request,
        );
        await tester.enterText(field, firstFeedUser);
        await tapVisible(submit);
        expect(find.text(t.access.transfer_account_invalid), findsOneWidget);
        expect(backend.transferRequests, isEmpty);
        await tester.enterText(field, secondFeedUser);
        await tapVisible(submit);
        expect(backend.transferRequests, [
          {'p_target_user_id': secondFeedUser},
        ]);
        expect(find.text(t.access.transfer_outgoing), findsOneWidget);
        expect(request, findsNothing);
        expect(find.text(t.access.transfer_accept), findsNothing);

        await switchAccount(secondFeedUser);
        expect(find.text(t.access.transfer_outgoing), findsNothing);
        expect(find.text(t.access.system_owner), findsNothing);
        expect(find.text(t.access.transfer_incoming), findsOneWidget);
        final accept = find.widgetWithText(
          TextButton,
          t.access.transfer_accept,
        );
        await tapVisible(accept);
        await tapVisible(find.widgetWithText(TextButton, t.shared.close));
        expect(backend.transferAccepts, isEmpty);
        await tapVisible(accept);
        await tapVisible(
          find.widgetWithText(FilledButton, t.access.transfer_accept),
        );
        expect(backend.transferAccepts, [
          {'p_transfer_id': _AccessBackend.transferId},
        ]);
        expect(find.text(t.access.system_owner), findsOneWidget);
        expect(find.text(t.access.transfer_accepted), findsOneWidget);
        expect(accept, findsNothing);

        await switchAccount(firstFeedUser);
        expect(find.text(t.access.system_owner), findsNothing);
        expect(find.text(t.access.transfer_incoming), findsNothing);
        expect(request, findsNothing);
        expect(tester.takeException(), isNull);
      } finally {
        await h.close(tester, backend);
      }
    },
  );

  testWidgets(
    'role catalog pages by the last code and clears on account switch',
    (tester) async {
      final backend = _AccessBackend()
        ..platformOwner = true
        ..platformStepUp = true
        ..catalogApi = true;
      final h = await _AccessHarness.open(tester, backend);
      try {
        final open = find.widgetWithText(OutlinedButton, t.access.role_catalog);
        for (var i = 0; i < 10 && open.evaluate().isEmpty; i++) {
          await _drain(tester);
        }
        await tester.ensureVisible(open);
        await tester.tap(open);
        await _drain(tester);
        await tester.pumpAndSettle();
        expect(backend.catalogRequests.single, {
          'p_domain': 'academic',
          'p_after_code': null,
          'p_limit': 21,
        });
        expect(find.text('fixture_00'), findsOneWidget);
        expect(find.text('fixture_20'), findsNothing);
        final next = find.widgetWithText(
          TextButton,
          t.access.role_catalog_next,
        );
        await tester.ensureVisible(next);
        await tester.pumpAndSettle();
        await tester.tap(next);
        await _drain(tester);
        await tester.pumpAndSettle();
        expect(backend.catalogRequests.last['p_after_code'], 'fixture_19');
        expect(find.text('fixture_20'), findsOneWidget);
        expect(next, findsNothing);

        await tester.runAsync(() => recoverFeedUser(h.client, secondFeedUser));
        await tester.runAsync(
          () => waitForFeedIdentity(h.container, secondFeedUser),
        );
        await _drain(tester);
        await tester.pumpAndSettle();
        expect(find.text('fixture_20'), findsNothing);
        expect(backend.catalogRequests, hasLength(2));
        expect(tester.takeException(), isNull);
      } finally {
        await h.close(tester, backend);
      }
    },
  );

  testWidgets(
    'hierarchy controls follow the server and confirm the exact role pair',
    (tester) async {
      final backend = _AccessBackend()
        ..platformOwner = true
        ..platformStepUp = true
        ..catalogApi = true;
      tester.view.physicalSize = const Size(390, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final h = await _AccessHarness.open(tester, backend, scale: 2);

      Future<void> tapVisible(Finder target) async {
        for (var i = 0; i < 10 && target.evaluate().isEmpty; i++) {
          await _drain(tester);
        }
        expect(target, findsOneWidget);
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await _drain(tester);
        await tester.pumpAndSettle();
      }

      try {
        await tapVisible(
          find.widgetWithText(OutlinedButton, t.access.role_catalog),
        );
        await tapVisible(find.widgetWithText(ListTile, 'fixture_00'));
        final add = find.widgetWithText(TextButton, t.access.role_parent_add);
        final remove = find.widgetWithText(
          TextButton,
          t.access.role_parent_remove,
        );
        expect(find.text('fixture_02'), findsOneWidget);
        expect(add, findsOneWidget);
        await tapVisible(add);
        await tapVisible(find.widgetWithText(TextButton, t.shared.cancel));
        expect(backend.hierarchyWrites, isEmpty);
        await tapVisible(add);
        await tapVisible(
          find.widgetWithText(FilledButton, t.access.role_parent_add),
        );
        expect(find.text(t.access.role_parent_inherited), findsOneWidget);
        await tapVisible(remove);
        await tapVisible(
          find.widgetWithText(FilledButton, t.access.role_parent_remove),
        );
        expect(find.text(t.access.role_parent_inherited), findsNothing);
        expect(backend.hierarchyWrites, [
          for (final inherited in [true, false])
            {
              'p_child_role_id': _AccessBackend.hierarchyChild,
              'p_parent_role_id': _AccessBackend.hierarchyParent,
              'p_inherited': inherited,
            },
        ]);
        expect(tester.takeException(), isNull);
      } finally {
        await h.close(tester, backend);
      }
    },
  );

  testWidgets('permission requests are bounded and stay with the applicant', (
    tester,
  ) async {
    final backend = _AccessBackend()..permissionHistoryApi = true;
    final h = await _AccessHarness.open(tester, backend, scale: 2);
    try {
      final first = find.text('fixture.permission.0');
      final second = find.text('fixture.permission.10');
      final next = find.widgetWithText(OutlinedButton, t.access.next_requests);
      await tester.scrollUntilVisible(
        find.text(t.access.permission_requests),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await _drain(tester);
      await tester.pumpAndSettle();
      expect(first, findsOneWidget);
      expect(second, findsNothing);
      final screenshotDirectory =
          Platform.environment['HORUS_MY_ACCESS_SCREENSHOTS'];
      await tester.ensureVisible(first);
      await _captureFrame(
        tester,
        screenshotDirectory,
        'permission-history-widget-200-percent',
      );
      expect(backend.permissionHistoryRequests.first, {
        'p_after_request_id': null,
        'p_limit': 11,
      });
      await tester.ensureVisible(next);
      await tester.pumpAndSettle();
      await tester.tap(next);
      await _drain(tester);
      await tester.pumpAndSettle();
      expect(
        backend.permissionHistoryRequests.last['p_after_request_id'],
        _AccessBackend.historyCursor,
      );
      expect(second, findsOneWidget);
      expect(find.text(t.access.permission_request_withdrawn), findsOneWidget);
      await tester.runAsync(() => recoverFeedUser(h.client, secondFeedUser));
      await tester.runAsync(
        () => waitForFeedIdentity(h.container, secondFeedUser),
      );
      await _drain(tester);
      await tester.pumpAndSettle();
      expect(first, findsNothing);
      expect(second, findsNothing);
      await tester.scrollUntilVisible(
        find.text(t.access.permission_requests_empty),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(t.access.permission_requests_empty), findsOneWidget);
      expect(
        backend.permissionHistoryRequests.last['p_after_request_id'],
        isNull,
      );
      expect(tester.takeException(), isNull);
    } finally {
      await h.close(tester, backend);
    }
  });

  testWidgets(
    'reviewer application withdrawal retries with the same operation key',
    (tester) async {
      final backend = _AccessBackend()
        ..reviewerApi = true
        ..failWithdrawalOnce = true;
      final h = await _AccessHarness.open(tester, backend);
      try {
        final withdraw = find.text(t.access.withdraw_title);
        await tester.ensureVisible(withdraw);
        expect(find.text('DEC-001'), findsOneWidget);
        Future<void> confirmWithdrawal() async {
          await tester.ensureVisible(withdraw);
          await tester.pumpAndSettle();
          await tester.tap(withdraw);
          await tester.pumpAndSettle();
          await tester.tap(
            find.widgetWithText(FilledButton, t.access.withdraw_title),
          );
          await _drain(tester);
          await tester.pumpAndSettle();
        }

        await confirmWithdrawal();
        expect(find.text(t.access.withdraw_failed), findsOneWidget);
        await confirmWithdrawal();
        expect(find.text(t.access.reviewer_request_withdrawn), findsOneWidget);
        expect(backend.withdrawalPayloads, hasLength(2));
        expect(backend.withdrawalPayloads[1], backend.withdrawalPayloads[0]);
        expect(backend.withdrawalPayloads[0]['p_expected_revision'], 1);
        expect(backend.withdrawalPayloads[0]['p_request_id'], firstFeedUser);
      } finally {
        await h.close(tester, backend);
      }
    },
  );

  testWidgets(
    'switching accounts clears reviewer history before the next result',
    (tester) async {
      final backend = _AccessBackend()..reviewerApi = true;
      final h = await _AccessHarness.open(tester, backend);
      try {
        expect(find.text('DEC-001'), findsOneWidget);
        backend.holdSecondHistory = Completer<void>();
        await tester.runAsync(() => recoverFeedUser(h.client, secondFeedUser));
        await tester.runAsync(
          () => waitForFeedIdentity(h.container, secondFeedUser),
        );
        await _drain(tester);
        expect(find.text('DEC-001'), findsNothing);
        backend.holdSecondHistory!.complete();
        await _drain(tester);
        await tester.pumpAndSettle();
        expect(find.text('DEC-002'), findsOneWidget);
        expect(find.text('DEC-001'), findsNothing);
      } finally {
        if (backend.holdSecondHistory case final pending?
            when !pending.isCompleted) {
          pending.complete();
        }
        await h.close(tester, backend);
      }
    },
  );

  testWidgets(
    'a database without the reviewer RPC retains the My Access projection',
    (tester) async {
      final backend = _AccessBackend();
      final h = await _AccessHarness.open(tester, backend);
      try {
        expect(find.text('Fixture $firstFeedUser'), findsOneWidget);
        expect(find.text(t.access.reviewer_requests), findsNothing);
        expect(find.text(t.shared.error), findsNothing);
      } finally {
        await h.close(tester, backend);
      }
    },
  );

  test(
    'own projection requires an eligible role and grants no other access',
    () {
      final user = User(
        id: firstFeedUser,
        appMetadata: const {},
        userMetadata: const {},
        aud: 'authenticated',
        createdAt: '2026-01-01T00:00:00Z',
      );
      for (final role in UserRole.values) {
        final profile = ProfileModel(
          id: user.id,
          email: 'fixture@example.invalid',
          fullName: 'Synthetic',
          roles: [role],
          isActive: true,
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        );
        final auth = AuthState(user: user, profile: profile);
        expect(
          canAccessRouteForState('/my-access', auth),
          role != UserRole.guest,
          reason: role.name,
        );
        expect(
          canAccessRouteForState('/schedule-builder', auth),
          isFalse,
          reason: role.name,
        );
        expect(
          canAccessRouteForState('/my-access', auth.copyWith(isLoading: true)),
          isFalse,
        );
        expect(
          canAccessRouteForState(
            '/my-access',
            auth.copyWith(
              profile: ProfileModel(
                id: user.id,
                email: profile.email,
                fullName: profile.fullName,
                roles: [role],
                isActive: false,
                createdAt: profile.createdAt,
                updatedAt: profile.updatedAt,
              ),
            ),
          ),
          isFalse,
        );
      }
      expect(canAccessRoute('/my-access', {'profiles.read'}), isFalse);
      expect(canAccessRouteForState('/my-access', AuthState()), isFalse);
    },
  );

  testWidgets(
    'direct link ignores another user parameter and Back keeps its owning domain',
    (tester) async {
      final backend = _AccessBackend();
      final h = await _AccessHarness.open(
        tester,
        backend,
        location: '/my-access?userId=$secondFeedUser',
      );
      try {
        expect(find.text('Fixture $firstFeedUser'), findsOneWidget);
        expect(find.text('Fixture $secondFeedUser'), findsNothing);
        await tester.tap(find.byTooltip(t.common.back));
        await tester.pumpAndSettle();
        expect(find.byType(ProfileMoreLandingScreen), findsOneWidget);
      } finally {
        await h.close(tester, backend);
      }
    },
  );

  testWidgets(
    'Settings opens the real My Access route and Back restores Settings',
    (tester) async {
      final backend = _AccessBackend();
      final h = await _AccessHarness.open(
        tester,
        backend,
        location: '/settings',
      );
      try {
        await tester.tap(find.text(t.extracted.account));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(t.access.title));
        await tester.tap(find.text(t.access.title));
        await tester.pumpAndSettle();
        expect(find.byType(MyAccessScreen), findsOneWidget);
        await tester.tap(find.byTooltip(t.common.back));
        await tester.pumpAndSettle();
        expect(find.byType(SettingsScreen), findsOneWidget);
        expect(find.byType(MyAccessScreen), findsNothing);
      } finally {
        await h.close(tester, backend);
      }
    },
  );

  testWidgets('More exposes own access even without a Settings permission', (
    tester,
  ) async {
    final backend = _AccessBackend()..grantRead = false;
    final h = await _AccessHarness.open(tester, backend, location: '/more');
    try {
      expect(find.text(t.settings.title), findsNothing);
      await tester.ensureVisible(find.text(t.access.title));
      await tester.tap(find.text(t.access.title));
      await tester.pumpAndSettle();
      expect(find.byType(MyAccessScreen), findsOneWidget);
      expect(h.container.read(authControllerProvider).permissionCodes, isEmpty);
    } finally {
      await h.close(tester, backend);
    }
  });

  testWidgets(
    'slow account switch removes the previous account before the next profile arrives',
    (tester) async {
      final backend = _AccessBackend();
      final h = await _AccessHarness.open(tester, backend);
      try {
        backend.holdSecondProfile = Completer<void>();
        await tester.runAsync(() => recoverFeedUser(h.client, secondFeedUser));
        await _drain(tester);
        expect(find.text('Fixture $firstFeedUser'), findsNothing);
        expect(find.byType(HorusLoadingState), findsOneWidget);
        backend.holdSecondProfile!.complete();
        await tester.runAsync(
          () => waitForFeedIdentity(h.container, secondFeedUser),
        );
        await _drain(tester);
        expect(find.text('Fixture $secondFeedUser'), findsOneWidget);
        expect(find.text('Fixture $firstFeedUser'), findsNothing);
        await tester.runAsync(
          () => h.client.auth.signOut(scope: SignOutScope.local),
        );
        await _drain(tester);
        expect(find.text('Fixture $secondFeedUser'), findsNothing);
        expect(find.text(t.access.unavailable_title), findsOneWidget);
      } finally {
        await h.close(tester, backend);
      }
    },
  );

  testWidgets(
    'profile denial hides old access and Retry reloads the real Auth projection',
    (tester) async {
      final backend = _AccessBackend();
      final h = await _AccessHarness.open(tester, backend);
      try {
        backend.failProfile = true;
        await tester.runAsync(() => recoverFeedUser(h.client, secondFeedUser));
        await _drain(tester);
        expect(find.byType(HorusErrorState), findsOneWidget);
        expect(find.text('Fixture $firstFeedUser'), findsNothing);
        final before = backend.profileReads;
        backend.failProfile = false;
        await tester.tap(find.text(t.shared.retry));
        await _drain(tester);
        await tester.runAsync(
          () => waitForFeedIdentity(h.container, secondFeedUser),
        );
        await _drain(tester);
        expect(find.text('Fixture $secondFeedUser'), findsOneWidget);
        expect(backend.profileReads, greaterThan(before));
      } finally {
        await h.close(tester, backend);
      }
    },
  );

  testWidgets(
    'empty permission projection never infers keys from the account title',
    (tester) async {
      final backend = _AccessBackend()..grantRead = false;
      final h = await _AccessHarness.open(tester, backend);
      try {
        await tester.scrollUntilVisible(
          find.text(t.access.no_permissions),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text(t.access.no_permissions), findsOneWidget);
        expect(find.byType(SelectableText), findsNothing);
      } finally {
        await h.close(tester, backend);
      }
    },
  );

  for (final variant in [
    (AppLocale.ar, 320.0, true),
    (AppLocale.en, 768.0, false),
    (AppLocale.de, 320.0, false),
    (AppLocale.zh, 1366.0, true),
  ]) {
    testWidgets(
      'access projection wraps at 200 percent ${variant.$1.name} ${variant.$2}',
      (tester) async {
        tester.view.physicalSize = Size(variant.$2, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final backend = _AccessBackend()..reviewerApi = true;
        final h = await _AccessHarness.open(
          tester,
          backend,
          locale: variant.$1,
          dark: variant.$3,
          scale: 2,
        );
        try {
          expect(find.text(t.access.title), findsOneWidget);
          final directory = Platform.environment['HORUS_MY_ACCESS_SCREENSHOTS'];
          await _captureFrame(
            tester,
            directory,
            '${variant.$1.name}-${variant.$2.toInt()}-summary',
          );
          await tester.scrollUntilVisible(
            find.byType(SelectableText),
            300,
            scrollable: find.byType(Scrollable).first,
          );
          expect(
            tester
                .widget<SelectableText>(find.byType(SelectableText).first)
                .data,
            'profiles.read',
          );
          expect(
            Directionality.of(tester.element(find.byType(MyAccessScreen))),
            variant.$1 == AppLocale.ar ? TextDirection.rtl : TextDirection.ltr,
          );
          await tester.scrollUntilVisible(
            find.text(t.access.reviewer_request_pending),
            250,
            scrollable: find.byType(Scrollable).first,
          );
          expect(find.text(t.access.reviewer_request_pending), findsOneWidget);
          expect(tester.takeException(), isNull);
          await _captureFrame(
            tester,
            directory,
            '${variant.$1.name}-${variant.$2.toInt()}-permissions',
          );
        } finally {
          await h.close(tester, backend);
        }
      },
    );
  }
}
