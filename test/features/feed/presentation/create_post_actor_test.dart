import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/feed/presentation/screens/create_post_screen.dart';
import 'package:horus/features/feed/presentation/screens/feed_screen.dart';
import 'package:horus/features/feed/presentation/providers/feed_provider.dart';
import 'package:horus/features/institutional/institutional.dart';
import 'package:http/http.dart' as http;
import '../support/feed_test_backend.dart';

class _ComposeBackend extends FeedTestBackend {
  final deanRead = Completer<void>();
  bool lookupStarted = false;
  int creates = 0;
  final commentReply = Completer<void>();
  int commentsSent = 0;

  @override
  Future<http.Response> respond(http.Request request) async {
    if (request.url.path.endsWith('/post_comments') &&
        request.method == 'POST') {
      commentsSent++;
      final payload = jsonDecode(request.body) as Map<String, dynamic>;
      await commentReply.future;
      return http.Response(
        jsonEncode({
          'id': 'new-comment',
          ...payload,
          'created_at': '2026-01-01T00:00:00Z',
          'updated_at': '2026-01-01T00:00:00Z',
        }),
        200,
        headers: {'content-type': 'application/json'},
        request: request,
      );
    }
    if (request.url.path.endsWith('/colleges')) {
      if (request.url.queryParameters.containsKey('dean_id')) {
        lookupStarted = true;
        await deanRead.future;
        return http.Response(
          'null',
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      }
      return http.Response(
        '[]',
        200,
        headers: {'content-type': 'application/json'},
        request: request,
      );
    }
    if (request.url.path.endsWith('/posts') && request.method == 'POST') {
      creates++;
      final actor =
          (request.headers['authorization'] ?? '').contains(secondFeedUser)
          ? secondFeedUser
          : firstFeedUser;
      return http.Response(
        jsonEncode(FeedTestBackend.post(actor, 99)),
        200,
        headers: {'content-type': 'application/json'},
        request: request,
      );
    }
    final response = await super.respond(request);
    if (request.url.path.endsWith('/role_permissions')) {
      final rows = jsonDecode(response.body) as List;
      for (final permission in [
        RolePermission.createPost,
        RolePermission.createAnnouncements,
      ]) {
        rows.add({
          'role_id': 'student-role',
          'permissions': {'id': permission.code, 'code': permission.code},
        });
      }
      return http.Response(
        jsonEncode(rows),
        200,
        headers: response.headers,
        request: request,
      );
    }
    return response;
  }
}

void main() {
  setUpAll(() async {
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf')))
        .load();
    await (FontLoader('Cairo')
          ..addFont(rootBundle.load('assets/fonts/Cairo-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Cairo-Bold.ttf')))
        .load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    await (FontLoader('packages/lucide_icons_flutter/Lucide')..addFont(
          rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'),
        ))
        .load();
  });
  testWidgets(
    'manual link and announcement can be selected together',
    (tester) async {
      GoogleFonts.config.allowRuntimeFetching = false;
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final backend = _ComposeBackend();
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
                home: const CreatePostScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(t.feed.officialAnnouncement));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(t.feed.manualLinkHint));
        await tester.pumpAndSettle();
        expect(find.text(t.feed.postingAsAnnouncement), findsOneWidget);
        expect(find.byType(TextField), findsNWidgets(2));
        await tester.enterText(find.byType(TextField).last, 'example.org');
        await tester.pump();
        expect(find.widgetWithText(FilledButton, t.extracted.post), findsOneWidget);
        final button = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, t.extracted.post),
        );
        expect(button.onPressed, isNotNull);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await tester.runAsync(client.dispose);
      }
    },
  );

  testWidgets(
    'account switch during college lookup cannot post the old draft as the new account',
    (tester) async {
      GoogleFonts.config.allowRuntimeFetching = false;
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final backend = _ComposeBackend();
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
            child: ProviderScope(
              overrides: [
                institutionalRepositoryProvider.overrideWithValue(
                  InstitutionalRepository(client),
                ),
              ],
              child: TranslationProvider(
                child: MaterialApp(
                  theme: AppTheme.lightTheme,
                  home: const CreatePostScreen(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        for (final label in [
          t.feed.addImage,
          t.feed.addVideo,
          t.feed.manualLinkHint,
          t.feed.officialAnnouncement,
        ]) {
          expect(find.byTooltip(label), findsOneWidget);
        }
        await tester.enterText(
          find.byType(TextField).first,
          'Draft belonging to the first account',
        );
        await tester.tap(find.widgetWithText(FilterChip, t.feed.asCollege));
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.extracted.post));
        for (var i = 0; i < 50 && !backend.lookupStarted; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 5)),
          );
          await tester.pump();
        }
        expect(backend.lookupStarted, isTrue);
        await tester.runAsync(() async {
          await recoverFeedUser(client, secondFeedUser);
          await waitForFeedIdentity(container, secondFeedUser);
        });
        await tester.pump();
        backend.deanRead.complete();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pumpAndSettle();
        expect(backend.creates, 0);
        expect(
          tester
              .widget<TextField>(find.byType(TextField).first)
              .controller!
              .text,
          isEmpty,
        );
        expect(tester.takeException(), isNull);
      } finally {
        if (!backend.deanRead.isCompleted) backend.deanRead.complete();
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await tester.runAsync(client.dispose);
      }
    },
  );
  testWidgets(
    'switching accounts dismisses a pending comment without invalidating the new feed',
    (tester) async {
      GoogleFonts.config.allowRuntimeFetching = false;
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final backend = _ComposeBackend();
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
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(t.feed.comment).first);
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.feed.comment).first);
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byType(TextField),
          'Comment from the first account',
        );
        await tester.tap(find.byTooltip(t.feed.submitComment));
        await tester.pump();
        for (var i = 0; i < 50 && backend.commentsSent == 0; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 5)),
          );
          await tester.pump();
        }
        expect(backend.commentsSent, 1);
        await tester.runAsync(() async {
          await recoverFeedUser(client, secondFeedUser);
          await waitForFeedIdentity(container, secondFeedUser);
        });
        await tester.pumpAndSettle();
        expect(find.text(t.feed.commentsTitle), findsNothing);
        await tester.runAsync(() => container.read(feedProvider.future));
        final reads = backend.requests
            .where(
              (r) =>
                  r.method == 'GET' &&
                  r.url.path.endsWith('/posts') &&
                  (r.headers['authorization'] ?? '').contains(secondFeedUser),
            )
            .length;
        backend.commentReply.complete();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pumpAndSettle();
        expect(
          backend.requests
              .where(
                (r) =>
                    r.method == 'GET' &&
                    r.url.path.endsWith('/posts') &&
                    (r.headers['authorization'] ?? '').contains(secondFeedUser),
              )
              .length,
          reads,
        );
        expect(container.read(feedProvider).requireValue, hasLength(20));
        expect(
          container
              .read(feedProvider)
              .requireValue
              .every((p) => p.authorId == secondFeedUser),
          isTrue,
        );
        expect(tester.takeException(), isNull);
      } finally {
        if (!backend.commentReply.isCompleted) backend.commentReply.complete();
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await tester.runAsync(client.dispose);
      }
    },
  );

  testWidgets('closing a draft requires confirmation', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    final backend = _ComposeBackend();
    final client = (await tester.runAsync(() async => backend.createClient()))!;
    final container = (await tester.runAsync(() => feedTestContainer(client)))!;
    try {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: ProviderScope(
            overrides: [
              institutionalRepositoryProvider.overrideWithValue(
                InstitutionalRepository(client),
              ),
            ],
            child: TranslationProvider(
              child: MaterialApp(home: const CreatePostScreen()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Draft');
      await tester.tap(find.byTooltip(t.common.close));
      await tester.pumpAndSettle();
      expect(find.text(t.feed.discardPostMessage), findsOneWidget);
      await tester.tap(find.text(t.common.cancel));
      await tester.pumpAndSettle();
      expect(find.text('Draft'), findsOneWidget);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await tester.runAsync(client.dispose);
    }
  });

  for (final width in [320.0, 768.0, 1366.0]) {
    testWidgets('composer actions remain accessible at $width', (tester) async {
      GoogleFonts.config.allowRuntimeFetching = false;
      final locale = width == 320 ? AppLocale.ar : AppLocale.en;
      await tester.runAsync(() => LocaleSettings.setLocale(locale));
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final backend = _ComposeBackend();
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
            child: ProviderScope(
              overrides: [
                institutionalRepositoryProvider.overrideWithValue(
                  InstitutionalRepository(client),
                ),
              ],
              child: TranslationProvider(
                child: MaterialApp(
                  theme: AppTheme.darkThemeFor(locale.flutterLocale),
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(width == 320 ? 2 : 1),
                    ),
                    child: Directionality(
                      textDirection: width == 320
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      child: child!,
                    ),
                  ),
                  home: const RepaintBoundary(
                    key: ValueKey('composer-reference'),
                    child: CreatePostScreen(),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        for (final label in [
          t.feed.addImage,
          t.feed.addVideo,
          t.feed.manualLinkHint,
          t.feed.officialAnnouncement,
        ]) {
          expect(find.byTooltip(label), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
        const output = String.fromEnvironment('HORUS_COMPOSER_VISUAL_OUTPUT');
        if (output.isNotEmpty) {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey('composer-reference')),
          );
          await tester.runAsync(() async {
            final image = await boundary.toImage();
            try {
              final bytes = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              final file = File('$output/composer-${width.toInt()}.png');
              await file.parent.create(recursive: true);
              await file.writeAsBytes(bytes!.buffer.asUint8List());
            } finally {
              image.dispose();
            }
          });
        }
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.runAsync(() async {
          container.dispose();
          await client.dispose();
        });
      }
    });
  }
}
