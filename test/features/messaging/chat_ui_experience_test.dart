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
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/navigation/horus_router_shell.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/messaging/presentation/providers/conversation_provider.dart';
import 'package:horus/features/messaging/presentation/screens/conversation_list_screen.dart';
import 'package:horus/features/messaging/presentation/screens/conversation_thread_screen.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_presentation.dart';
import 'package:horus/shared/layout/horus_app_shell.dart';
import 'package:http/http.dart' as http;
import 'support/realtime_test_cleanup.dart';

import '../feed/support/feed_test_backend.dart';

const _id = 'b8300000-0000-4000-8000-000000000007';

class _ChatBackend extends FeedTestBackend {
  _ChatBackend() {
    grantMessaging = true;
  }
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
    } else if (request.url.path.endsWith('/conversations')) {
      body = [
        {
          'id': _id,
          'is_group': false,
          'created_at': '2026-01-01T00:00:00Z',
          'updated_at': '2026-10-29T12:00:00Z',
          'last_message': 'Study notes · ملاحظات',
          'last_message_at': '2026-10-29T12:00:00Z',
          'conversation_members': [
            for (final id in [firstFeedUser, secondFeedUser])
              {
                'conversation_id': _id,
                'user_id': id,
                'joined_at': '2026-01-01T00:00:00Z',
                'last_read_at': '2026-01-01T00:00:00Z',
                'is_admin': false,
                'is_muted': false,
                'profiles': {
                  'id': id,
                  'full_name': id == firstFeedUser ? 'Me' : 'Alex · أحمد',
                },
              },
          ],
        },
      ];
    } else if (request.url.path.endsWith('/messages')) {
      body = [
        for (final (index, status) in [
          'sent',
          'delivered',
          'read',
          'deleted',
        ].indexed)
          {
            'id': 'message-$index',
            'conversation_id': _id,
            'sender_id': firstFeedUser,
            'content': status == 'deleted'
                ? 'PRIVATE REMOVED CONTENT'
                : 'Message $index · رسالة $index',
            'status': status,
            'is_edited': index == 0,
            'created_at': '2026-10-${29 - index}T12:00:00Z',
          },
        {
          'id': 'peer-message',
          'conversation_id': _id,
          'sender_id': secondFeedUser,
          'content': 'أهلاً، هل نراجع المحاضرة؟',
          'status': 'sent',
          'is_edited': false,
          'created_at': '2026-10-25T12:00:00Z',
          'reply': {
            'id': 'reply',
            'content': 'Previous question',
            'created_at': '2026-10-24T12:00:00Z',
          },
          'media_url': 'https://example.invalid/lecture-notes-محاضرة.pdf',
          'sender': {'id': secondFeedUser, 'full_name': 'Alex · أحمد'},
        },
      ];
    } else if (request.url.path.endsWith('/mark_conversation_read')) {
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

ConversationRecord _record() => ConversationRecord(
  id: _id,
  isGroup: false,
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
  lastMessage: 'أهلاً، هل نراجع المحاضرة؟',
  lastMessageAt: DateTime.utc(2026, 10, 29),
  members: [
    for (final id in [firstFeedUser, secondFeedUser])
      ConversationMemberRecord(
        conversationId: _id,
        userId: id,
        joinedAt: DateTime.utc(2026),
        lastReadAt: DateTime.utc(2026),
        isAdmin: false,
        isMuted: false,
        profile: ConversationProfile(
          id: id,
          fullName: id == firstFeedUser ? 'Me' : 'Alex · أحمد',
        ),
      ),
  ],
);

Future<void> _flush(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 30)),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    for (final font in [
      ('Inter', 'assets/fonts/Inter-Regular.ttf'),
      ('Cairo', 'assets/fonts/Cairo-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
    }
  });

  for (final width in [320.0, 390.0, 768.0, 1440.0]) {
    for (final rtl in [false, true]) {
      for (final dark in [false, true]) {
        testWidgets(
          'chat responsive, receipts and composer $width RTL $rtl dark $dark',
          (tester) async {
            tester.view.physicalSize = Size(width, 1100);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);
            final locale = rtl ? AppLocale.ar : AppLocale.en;
            await tester.runAsync(() => LocaleSettings.setLocale(locale));
            final client = (await tester.runAsync(
              () async => _ChatBackend().createClient(),
            ))!;
            final container = (await tester.runAsync(
              () => feedTestContainer(client),
            ))!;
            final subscription = container.listen(
              messagesProvider(_id),
              (_, _) {},
            );
            try {
              await tester.runAsync(
                () => container.read(messagesProvider(_id).future),
              );
              await tester.pumpWidget(
                TranslationProvider(
                  child: UncontrolledProviderScope(
                    container: container,
                    child: MaterialApp(
                      locale: Locale(rtl ? 'ar' : 'en'),
                      localizationsDelegates:
                          GlobalMaterialLocalizations.delegates,
                      supportedLocales: AppLocaleUtils.supportedLocales,
                      theme: dark
                          ? AppTheme.darkThemeFor(Locale(rtl ? 'ar' : 'en'))
                          : AppTheme.lightThemeFor(Locale(rtl ? 'ar' : 'en')),
                      builder: (context, child) => MediaQuery(
                        data: MediaQuery.of(context).copyWith(
                          textScaler: TextScaler.linear(width == 320 ? 2 : 1),
                        ),
                        child: child!,
                      ),
                      home: RepaintBoundary(
                        key: const ValueKey('chat-capture'),
                        child: ConversationThreadScreen(
                          conversationId: _id,
                          initialConversation: _record(),
                        ),
                      ),
                    ),
                  ),
                ),
              );
              await _flush(tester);
              expect(find.byType(BackButton), findsOneWidget);
              expect(find.text('Message 0 · رسالة 0'), findsOneWidget);
              expect(find.byTooltip(t.messaging.sent), findsOneWidget);
              expect(find.byTooltip(t.messaging.delivered), findsOneWidget);
              expect(find.byTooltip(t.extracted.read), findsOneWidget);
              if (width == 1440 && !rtl && dark) {
                await tester.tap(
                  find.byKey(const ValueKey('chat-video-call-coming-soon')),
                );
                await tester.pumpAndSettle();
                expect(find.text(t.messaging.people_search), findsOneWidget);
                await tester.pageBack();
                await tester.pumpAndSettle();
              }
              await tester.scrollUntilVisible(
                find.text(t.messaging.deleted_message),
                160,
                scrollable: find.descendant(
                  of: find.byType(ListView).last,
                  matching: find.byType(Scrollable),
                ),
              );
              expect(find.text('PRIVATE REMOVED CONTENT'), findsNothing);
              expect(find.text(t.messaging.deleted_message), findsOneWidget);
              final field = find.byWidgetPredicate(
                (w) =>
                    w is TextField &&
                    w.decoration?.hintText == t.messaging.message_hint,
              );
              final send = find.byWidgetPredicate(
                (w) => w is IconButton && w.tooltip == t.academic.send_message,
              );
              expect(send, findsNothing);
              expect(
                find.byKey(const ValueKey('chat-composer-microphone')),
                findsOneWidget,
              );
              await tester.enterText(field, 'Draft · مسودة');
              await tester.pumpAndSettle();
              expect(tester.widget<IconButton>(send).onPressed, isNotNull);
              expect(
                find.byKey(const ValueKey('chat-composer-microphone')),
                findsNothing,
              );
              await tester.enterText(field, '');
              await tester.pumpAndSettle();
              expect(send, findsNothing);
              expect(
                find.byKey(const ValueKey('chat-composer-microphone')),
                findsOneWidget,
              );
              expect(tester.takeException(), isNull);
              // Inspect older reply/attachment content without opening an external application.
              await tester.drag(
                find.byType(ListView).last,
                const Offset(0, 650),
              );
              await tester.pumpAndSettle();
              expect(find.text('lecture-notes-محاضرة.pdf'), findsOneWidget);
              expect(find.text('Previous question'), findsOneWidget);
              const output = String.fromEnvironment('HORUS_CHAT_UI_OUTPUT');
              if (output.isNotEmpty) {
                final boundary = tester.renderObject<RenderRepaintBoundary>(
                  find.byKey(const ValueKey('chat-capture')),
                );
                await tester.runAsync(() async {
                  final image = await boundary.toImage();
                  try {
                    final bytes = await image.toByteData(
                      format: ui.ImageByteFormat.png,
                    );
                    final file = File(
                      '$output/thread-${width.toInt()}-${rtl ? 'ar' : 'en'}-${dark ? 'dark' : 'light'}.png',
                    );
                    await file.parent.create(recursive: true);
                    await file.writeAsBytes(bytes!.buffer.asUint8List());
                  } finally {
                    image.dispose();
                  }
                });
              }
              // Assess the resting conversation, rather than a date half clipped
              // by the viewport during scrolling (the pixel sampler includes the composer).
              await tester.drag(
                find.byType(ListView).last,
                const Offset(0, -2000),
              );
              await tester.pumpAndSettle();
              final semantics = tester.ensureSemantics();
              try {
                await expectLater(
                  tester,
                  meetsGuideline(androidTapTargetGuideline),
                );
                await expectLater(
                  tester,
                  meetsGuideline(textContrastGuideline),
                );
              } finally {
                semantics.dispose();
              }
              expect(tester.takeException(), isNull);
            } finally {
              await tester.pumpWidget(const SizedBox());
              subscription.close();
              container.dispose();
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
  }

  testWidgets('broken chat avatar retains the participant initial', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: ChatAvatar(
            name: 'Alex',
            url: 'https://example.invalid/avatar.png',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('A'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final rtl in [false, true]) {
    testWidgets('inbox search fits 320px enlarged text RTL $rtl', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(
        () => LocaleSettings.setLocale(rtl ? AppLocale.ar : AppLocale.en),
      );
      final client = (await tester.runAsync(
        () async => _ChatBackend().createClient(),
      ))!;
      final container = (await tester.runAsync(
        () => feedTestContainer(client),
      ))!;
      final subscription = container.listen(conversationsProvider, (_, _) {});
      try {
        await tester.runAsync(
          () => container.read(conversationsProvider.future),
        );
        await tester.pumpWidget(
          TranslationProvider(
            child: UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                locale: Locale(rtl ? 'ar' : 'en'),
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                supportedLocales: AppLocaleUtils.supportedLocales,
                theme: AppTheme.lightThemeFor(Locale(rtl ? 'ar' : 'en')),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: const TextScaler.linear(2)),
                  child: child!,
                ),
                home: const ConversationListScreen(),
              ),
            ),
          ),
        );
        await _flush(tester);
        expect(find.byType(BackButton), findsOneWidget);
        expect(find.text('Alex · أحمد'), findsOneWidget);
        await tester.enterText(find.byType(TextField), 'ملاحظات');
        await tester.pumpAndSettle();
        expect(find.text('Alex · أحمد'), findsOneWidget);
        await tester.enterText(
          find.byType(TextField),
          'no matching participant',
        );
        await tester.pumpAndSettle();
        expect(find.text(t.extracted.no_results), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        subscription.close();
        container.dispose();
        await tester.runAsync(() async {
          await client.removeAllChannels();
          await client.dispose();
        });
        await finishRealtimeTestCleanup(tester, client);
      }
    });
  }

  for (final phase in ['loaded', 'loading', 'error', 'missing']) {
    testWidgets('deep-link Back works for thread and list in $phase state', (
      tester,
    ) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final client = (await tester.runAsync(
        () async => _ChatBackend().createClient(),
      ))!;
      final gate = Completer<ConversationRecord?>();
      final container = ProviderContainer(
        overrides: [
          supabaseClientProvider.overrideWithValue(client),
          conversationProvider.overrideWith(
            (ref, id) => switch (phase) {
              'loading' => gate.future,
              'error' => Future<ConversationRecord?>.error(
                StateError('private backend detail'),
              ),
              'missing' => Future<ConversationRecord?>.value(null),
              _ => Future.value(_record()),
            },
          ),
        ],
      );
      await tester.runAsync(() async {
        await recoverFeedUser(client, firstFeedUser);
        await waitForFeedIdentity(container, firstFeedUser);
      });
      final router = GoRouter(
        initialLocation: '/conversations/$_id',
        routes: [
          GoRoute(
            path: '/feed',
            builder: (_, _) => const Scaffold(body: Text('Feed destination')),
          ),
          GoRoute(
            path: '/conversations',
            builder: (_, _) => const ConversationListScreen(),
          ),
          GoRoute(
            path: '/conversations/:id',
            builder: (_, _) => ConversationThreadScreen(conversationId: _id),
          ),
        ],
      );
      try {
        await tester.pumpWidget(
          TranslationProvider(
            child: UncontrolledProviderScope(
              container: container,
              child: MaterialApp.router(
                routerConfig: router,
                theme: AppTheme.lightTheme,
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.byType(BackButton), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await _flush(tester);
        expect(
          router.routeInformationProvider.value.uri.path,
          '/conversations',
        );
        expect(find.byType(BackButton), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await _flush(tester);
        expect(find.text('Feed destination'), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        if (!gate.isCompleted) gate.complete(null);
        await tester.pumpWidget(const SizedBox());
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

  testWidgets(
    'compact thread occupies full screen without hiding inbox navigation',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final client = (await tester.runAsync(
        () async => _ChatBackend().createClient(),
      ))!;
      final container = (await tester.runAsync(
        () => feedTestContainer(client),
      ))!;
      try {
        Widget app(String path) => TranslationProvider(
          child: UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: HorusRouterShell(
                location: path,
                child: const Scaffold(body: Text('Thread surface')),
              ),
            ),
          ),
        );
        await tester.pumpWidget(app('/conversations/$_id'));
        await _flush(tester);
        expect(find.byType(HorusAppShell), findsNothing);
        expect(tester.getSize(find.byType(Scaffold)), const Size(390, 844));
        await tester.pumpWidget(app('/conversations'));
        await _flush(tester);
        expect(find.byType(HorusAppShell), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        container.dispose();
        await tester.runAsync(() async {
          await client.removeAllChannels();
          await client.dispose();
        });
        await finishRealtimeTestCleanup(tester, client);
      }
    },
  );
}
