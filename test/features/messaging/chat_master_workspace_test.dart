import 'package:flutter/services.dart';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'dart:async';
import 'package:horus/features/messaging/presentation/providers/conversation_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_workspace_flows.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_poll_composer.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_conversation_menu.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_emoji_picker.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import '../feed/support/feed_test_backend.dart';
import 'support/chat_platform_fixture.dart';

void main() {
  setUp(installChatPlatformFixture);
  setUpAll(() async {
    for (final font in [
      ('Inter', 'assets/fonts/Inter-Regular.ttf'),
      ('Cairo', 'assets/fonts/Cairo-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
    }
  });
  Future<void> mount(
    WidgetTester tester,
    Widget page, {
    double width = 390,
    double scale = 1,
    bool rtl = false,
    bool dark = false,
  }) async {
    tester.view.physicalSize = Size(width, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final locale = rtl ? AppLocale.ar : AppLocale.en;
    await tester.runAsync(() => LocaleSettings.setLocale(locale));
    addTearDown(() => LocaleSettings.setLocale(AppLocale.en));
    final backend = FeedTestBackend()..grantMessaging = true;
    final client = (await tester.runAsync(() async => backend.createClient()))!;
    // Stub only the external Realtime signal; Auth and HTTP-backed reads remain real code.
    final container = ProviderContainer(
      overrides: [
        supabaseClientProvider.overrideWithValue(client),
        inboxChangesProvider.overrideWith((ref) => const Stream.empty()),
      ],
    );
    await tester.runAsync(() async {
      await recoverFeedUser(client, firstFeedUser);
      await waitForFeedIdentity(container, firstFeedUser);
    });
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await tester.runAsync(client.dispose);
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TranslationProvider(
          child: MaterialApp(
            locale: locale.flutterLocale,
            supportedLocales: AppLocaleUtils.supportedLocales,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: dark
                ? AppTheme.darkTheme
                : AppTheme.lightThemeFor(locale.flutterLocale),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: RepaintBoundary(
              key: const ValueKey('master-capture'),
              child: Scaffold(body: page),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final (width, scale, rtl, dark) in [
    (320.0, 2.0, true, true),
    (390.0, 1.5, false, false),
    (600.0, 1.0, true, false),
    (768.0, 2.0, false, true),
    (1024.0, 1.5, true, true),
    (1440.0, 1.0, false, false),
  ]) {
    for (final (name, page) in [
      ('calls', const ChatCallsWorkspace()),
      ('communities', const ChatCommunitiesWorkspace()),
      ('poll', const ChatPollComposer()),
    ]) {
      testWidgets('$name fits $width at $scale RTL $rtl dark $dark', (
        tester,
      ) async {
        await mount(
          tester,
          page,
          width: width,
          scale: scale,
          rtl: rtl,
          dark: dark,
        );
        expect(tester.takeException(), isNull);
        final output = Platform.environment['HORUS_CHAT_MASTER_CAPTURE_DIR'];
        if (output != null) {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey('master-capture')),
          );
          await tester.runAsync(() async {
            final image = await boundary.toImage();
            try {
              final bytes = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              final file = File(
                '$output/$name-${width.toInt()}-${rtl ? 'ar' : 'en'}-${dark ? 'dark' : 'light'}-${scale}x.png',
              );
              await file.parent.create(recursive: true);
              await file.writeAsBytes(bytes!.buffer.asUint8List());
            } finally {
              image.dispose();
            }
          });
        }
        if (name == 'calls') {
          await tester.scrollUntilVisible(
            find.text(t.messaging.workspace.no_calls),
            250,
          );
          expect(find.text(t.messaging.workspace.no_calls), findsOneWidget);
        }
        if (name == 'communities') {
          expect(
            find.text(t.messaging.workspace.no_communities),
            findsOneWidget,
          );
        }
        if (name == 'poll') {
          expect(find.text(t.messaging.workspace.preview), findsWidgets);
        }
      });
    }
  }

  testWidgets(
    'poll validates distinct choices and gates publishing and voting without persistence',
    (tester) async {
      await mount(tester, const ChatPollComposer(), width: 600);
      final labels = t.messaging.workspace;
      final publish = find.widgetWithText(FilledButton, labels.publish);
      await tester.ensureVisible(publish);
      await tester.tap(publish);
      await tester.pumpAndSettle();
      expect(find.text(labels.poll_validation), findsOneWidget);
      final fields = find.byType(TextField);
      await tester.ensureVisible(fields.at(0));
      await tester.enterText(fields.at(0), 'Local test question');
      await tester.enterText(fields.at(1), 'First choice');
      await tester.enterText(fields.at(2), 'First choice');
      await tester.ensureVisible(publish);
      await tester.tap(publish);
      await tester.pumpAndSettle();
      expect(find.text(labels.poll_validation), findsOneWidget);
      await tester.ensureVisible(fields.at(2));
      await tester.enterText(fields.at(2), 'Second choice');
      await tester.ensureVisible(publish);
      await tester.tap(publish);
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(AlertDialog, t.shared.coming_soon),
        findsOneWidget,
      );
      await tester.tap(find.text(t.shared.close));
      await tester.pumpAndSettle();
      final option = find.widgetWithText(CheckboxListTile, 'First choice');
      await tester.ensureVisible(option);
      await tester.tap(option);
      await tester.pumpAndSettle();
      final vote = find.widgetWithText(TextButton, labels.vote);
      await tester.ensureVisible(vote);
      await tester.tap(vote);
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(AlertDialog, t.shared.coming_soon),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'community form validates and previews an unpublished local draft',
    (tester) async {
      await mount(
        tester,
        const ChatCollectiveForm(community: true),
        width: 768,
      );
      final labels = t.messaging.workspace;
      final create = find.widgetWithText(FilledButton, labels.new_community);
      await tester.ensureVisible(create);
      await tester.tap(create);
      await tester.pumpAndSettle();
      expect(find.text(labels.name_required), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).first,
        'Local community draft',
      );
      final preview = find.widgetWithText(
        OutlinedButton,
        t.messaging.media.preview,
      );
      await tester.ensureVisible(preview);
      await tester.tap(preview);
      await tester.pumpAndSettle();
      expect(find.byType(ChatCollectivePreview), findsOneWidget);
      expect(find.text(labels.preview), findsWidgets);
      final publish = find.widgetWithText(FilledButton, labels.publish);
      await tester.ensureVisible(publish);
      await tester.tap(publish);
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(AlertDialog, t.shared.coming_soon),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'conversation menu exposes only requested actions and selection callback',
    (tester) async {
      var selected = false;
      final conversation = ConversationRecord(
        id: 'local',
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
        title: 'Local fixture',
        isGroup: false,
        members: const [],
      );
      await mount(
        tester,
        ChatConversationMenu(
          conversation: conversation,
          onSelectMessages: () => selected = true,
        ),
      );
      await tester.tap(find.byTooltip(t.messaging.workspace.conversation_menu));
      await tester.pumpAndSettle();
      for (final title in [
        t.messaging.workspace.select_messages,
        t.messaging.workspace.mute,
        t.messaging.workspace.disappearing,
        t.messaging.workspace.call_link,
        t.messaging.workspace.group_call,
        t.messaging.workspace.report_conversation,
        t.messaging.block,
        t.messaging.workspace.clear_chat,
        t.messaging.workspace.delete_chat,
      ]) {
        expect(find.text(title), findsOneWidget);
      }
      for (final excluded in [
        'Contact info',
        'Add chat to favorites',
        'Add to list',
        'Export chat',
        'Close chat',
        'Chat theme',
      ]) {
        expect(find.text(excluded), findsNothing);
      }
      await tester.tap(find.text(t.messaging.workspace.select_messages));
      await tester.pumpAndSettle();
      expect(selected, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'emoji panel inserts locally and keeps GIFs and stickers honest',
    (tester) async {
      final controller = TextEditingController();
      final focus = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focus.dispose);
      await mount(
        tester,
        Builder(
          builder: (context) => Column(
            children: [
              TextField(controller: controller, focusNode: focus),
              IconButton(
                tooltip: t.messaging.emoji,
                icon: const Icon(Icons.emoji_emotions),
                onPressed: () => insertChatEmoji(context, controller, focus),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.byTooltip(t.messaging.emoji));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.messaging.workspace.gifs));
      await tester.pumpAndSettle();
      expect(find.text(t.shared.coming_soon), findsWidgets);
      await tester.tap(find.text(t.messaging.workspace.stickers));
      await tester.pumpAndSettle();
      expect(find.text(t.shared.coming_soon), findsWidgets);
      await tester.tap(find.widgetWithText(Tab, t.messaging.emoji));
      await tester.pumpAndSettle();
      await tester.tap(find.text('😀'));
      await tester.pumpAndSettle();
      expect(controller.text, '😀');
      expect(find.byType(TabBar), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
