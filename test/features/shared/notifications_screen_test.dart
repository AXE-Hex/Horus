import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/shared/presentation/providers/notification_provider.dart';
import 'package:horus/features/shared/data/repositories/shared_repository.dart';
import 'package:horus/features/shared/presentation/screens/notifications_screen.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, AuthClientOptions, User;

const _actorId = '11111111-1111-1111-1111-111111111111';

class _NotificationIdentity extends AuthController {
  @override
  AuthState build() => _identity();

  void replace(AuthState identity) => state = identity;
}

AuthState _identity({String userId = _actorId, bool permitted = true}) =>
    AuthState(
      user: User(
        id: userId,
        appMetadata: const {},
        userMetadata: const {},
        aud: 'authenticated',
        createdAt: '2026-10-26T00:00:00Z',
      ),
      profile: ProfileModel(
        id: userId,
        email: 'student@example.invalid',
        fullName: 'Test Student',
        roles: const [UserRole.student],
        isActive: true,
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      ),
      permissionCodes: permitted
          ? {
              RolePermission.viewNotifications.code,
              RolePermission.viewProfile.code,
              RolePermission.editOwnProfile.code,
            }
          : {},
    );

Map<String, Object?> _notice(String id, {String action = '/profile'}) => {
  'id': id,
  'user_id': _actorId,
  'title': 'Notice $id',
  'message': 'Notification body',
  'type': 'info',
  'is_read': false,
  'created_at': '2026-10-26T10:00:00Z',
  'action_url': action,
};

class _NotificationBackend {
  Future<List<Map<String, Object?>>> Function(int offset) read = (_) async => [
    _notice('first'),
  ];
  Future<Set<String>> Function() acknowledge = () async => {'first'};

  Future<http.Response> respond(http.Request request) async {
    final rows = request.method == 'PATCH'
        ? (await acknowledge()).map((id) => {'id': id}).toList()
        : await read(int.parse(request.url.queryParameters['offset'] ?? '0'));
    return http.Response(
      jsonEncode(rows),
      200,
      request: request,
      headers: {'content-type': 'application/json'},
    );
  }
}

Future<GoRouter> _pumpNotifications(
  WidgetTester tester,
  _NotificationBackend backend, {
  _NotificationIdentity? identity,
  bool dark = false,
}) async {
  LocaleSettings.setLocale(AppLocale.en);
  final client = (await tester.runAsync(
    () async => SupabaseClient(
      'http://localhost:54321',
      'test-public-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient(backend.respond),
    ),
  ))!;
  final router = GoRouter(
    initialLocation: '/notifications',
    routes: [
      GoRoute(
        path: '/notifications',
        builder: (_, _) => const RepaintBoundary(
          key: ValueKey('notification-reference'),
          child: NotificationsScreen(),
        ),
      ),
      GoRoute(
        path: '/profile',
        builder: (_, _) => const Scaffold(body: Text('Profile destination')),
      ),
    ],
  );
  addTearDown(router.dispose);
  addTearDown(() => tester.runAsync(client.dispose));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(
          () => identity ?? _NotificationIdentity(),
        ),
        sharedRepositoryProvider.overrideWithValue(SharedRepository(client)),
      ],
      child: TranslationProvider(
        child: MaterialApp.router(
          routerConfig: router,
          theme: dark ? AppTheme.darkThemeFor(const Locale('en')) : null,
        ),
      ),
    ),
  );
  return router;
}

IconButton _bulkAction(WidgetTester tester) => tester.widget<IconButton>(
  find.byWidgetPredicate(
    (widget) =>
        widget is IconButton && widget.tooltip == t.extracted.mark_all_as_read,
  ),
);

void main() {
  setUpAll(() async {
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf')))
        .load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  testWidgets(
    'fetch failure stays distinct from empty and explicit retry recovers',
    (tester) async {
      final firstRead = Completer<List<Map<String, Object?>>>();
      final backend = _NotificationBackend()..read = (_) => firstRead.future;
      await _pumpNotifications(tester, backend);
      expect(find.byType(HorusLoadingState), findsOneWidget);
      firstRead.completeError(StateError('private backend detail'));
      await tester.pumpAndSettle();
      expect(find.byType(HorusErrorState), findsOneWidget);
      expect(find.byType(HorusEmptyState), findsNothing);
      expect(find.textContaining('private backend detail'), findsNothing);
      backend.read = (_) async => [_notice('recovered')];
      await tester.tap(find.text(t.shared.retry));
      await tester.pumpAndSettle();
      expect(find.text('Notice recovered'), findsOneWidget);
      expect(find.byType(HorusErrorState), findsNothing);
    },
  );

  testWidgets('successful empty page disables mark all read', (tester) async {
    final backend = _NotificationBackend()..read = (_) async => [];
    await _pumpNotifications(tester, backend);
    await tester.pumpAndSettle();
    expect(find.text(t.shared.no_notifications_yet), findsOneWidget);
    expect(find.byType(HorusErrorState), findsNothing);
    expect(_bulkAction(tester).onPressed, isNull);
  });

  testWidgets('unconfirmed read blocks navigation and announces failure', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      final pending = Completer<Set<String>>();
      final backend = _NotificationBackend()
        ..acknowledge = () => pending.future;
      final router = await _pumpNotifications(tester, backend);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Notice first'));
      await tester.pump();
      expect(router.routeInformationProvider.value.uri.path, '/notifications');
      expect(_bulkAction(tester).onPressed, isNull);
      expect(find.text(t.extracted.unread), findsOneWidget);
      pending.complete({});
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/notifications');
      expect(find.text(t.extracted.unread), findsOneWidget);
      final failure = find.text(t.shared.notifications_update_failed);
      expect(failure, findsOneWidget);
      expect(tester.getSemantics(failure).flagsCollection.isLiveRegion, isTrue);
      expect(_bulkAction(tester).onPressed, isNotNull);
      backend.acknowledge = () async => {'first'};
      await tester.tap(find.text('Notice first'));
      await tester.pumpAndSettle();
      expect(find.text('Profile destination'), findsOneWidget);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('confirmed read cannot navigate to an unauthorized destination', (
    tester,
  ) async {
    final backend = _NotificationBackend()
      ..read = (_) async => [_notice('first', action: '/registration')];
    final router = await _pumpNotifications(tester, backend);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notice first'));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/notifications');
    expect(find.text(t.extracted.unread), findsNothing);
    expect(find.text(t.shared.notifications_update_failed), findsNothing);
    expect(_bulkAction(tester).onPressed, isNull);
  });

  testWidgets('page failure keeps existing notices and retry loads next page', (
    tester,
  ) async {
    var failNextPage = true;
    final backend = _NotificationBackend()
      ..read = (offset) async {
        if (offset == 0) {
          return List.generate(notificationPageSize, (i) => _notice('$i'));
        }
        if (failNextPage) throw StateError('page unavailable');
        return [_notice('next')];
      };
    await _pumpNotifications(tester, backend);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(t.shared.notifications_load_more),
      600,
    );
    await tester.tap(find.text(t.shared.notifications_load_more));
    await tester.pumpAndSettle();
    expect(find.text(t.shared.notifications_retry), findsOneWidget);
    expect(find.byType(HorusErrorState), findsNothing);
    failNextPage = false;
    await tester.tap(find.text(t.shared.notifications_retry));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Notice next'), 300);
    expect(find.text('Notice next'), findsOneWidget);
    expect(find.text(t.shared.notifications_retry), findsNothing);
  });
  for (final transition in ['account switch', 'permission revocation']) {
    testWidgets(
      '$transition during read cannot expose or open stale notification',
      (tester) async {
        final pending = Completer<Set<String>>();
        final backend = _NotificationBackend()
          ..acknowledge = () => pending.future;
        final identity = _NotificationIdentity();
        final router = await _pumpNotifications(
          tester,
          backend,
          identity: identity,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Notice first'));
        await tester.pump();
        expect(_bulkAction(tester).onPressed, isNull);
        backend.read = (_) async => [];
        identity.replace(
          transition == 'account switch'
              ? _identity(userId: '22222222-2222-2222-2222-222222222222')
              : _identity(permitted: false),
        );
        await tester.pumpAndSettle();
        expect(find.text('Notice first'), findsNothing);
        pending.complete({'first'});
        await tester.pumpAndSettle();
        expect(
          router.routeInformationProvider.value.uri.path,
          '/notifications',
        );
        expect(find.text('Profile destination'), findsNothing);
        expect(find.text('Notice first'), findsNothing);
        expect(find.text(t.shared.no_notifications_yet), findsOneWidget);
        expect(find.text(t.shared.notifications_update_failed), findsNothing);
        expect(_bulkAction(tester).onPressed, isNull);
      },
    );
  }

  for (final width in [390.0, 768.0, 1366.0]) {
    testWidgets('reference notifications render at $width', (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await _pumpNotifications(tester, _NotificationBackend(), dark: true);
      await tester.pumpAndSettle();
      expect(find.text('Notice first'), findsOneWidget);
      expect(tester.takeException(), isNull);
      const output = String.fromEnvironment(
        'HORUS_NOTIFICATIONS_VISUAL_OUTPUT',
      );
      if (output.isNotEmpty) {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('notification-reference')),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage();
          try {
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final file = File('$output/notifications-${width.toInt()}.png');
            await file.parent.create(recursive: true);
            await file.writeAsBytes(bytes!.buffer.asUint8List());
          } finally {
            image.dispose();
          }
        });
      }
    });
  }
}
