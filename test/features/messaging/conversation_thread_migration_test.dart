import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:horus/features/messaging/presentation/providers/conversation_provider.dart';
import 'package:horus/features/messaging/presentation/screens/conversation_thread_screen.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthClientOptions, SupabaseClient, User;

const _conversationId = '11111111-1111-4111-8111-111111111111';
const _currentUserId = 'current-user';
const _otherUserId = 'other-user';

class _FixtureAuth extends AuthController {
  void changePermissions(Set<String> permissions) {
    state = state.copyWith(permissionCodes: permissions);
  }

  @override
  AuthState build() {
    final user = User(
      id: _currentUserId,
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-01-01T00:00:00Z',
    );
    return AuthState(
      user: user,
      profile: ProfileModel(
        id: user.id,
        email: 'fixture@example.invalid',
        fullName: 'Fixture User',
        roles: const [UserRole.student],
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      ),
      permissionCodes: const {'messaging.access'},
    );
  }
}

class _FixtureConversationRepository extends ConversationRepository {
  _FixtureConversationRepository()
    : super(
        SupabaseClient(
          'http://127.0.0.1',
          'test-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        ),
      );

  // This offline fixture must not open a real SDK channel. Live receipt
  // subscriptions are covered by the HTTP/WebSocket and local Auth contracts.
  @override
  Stream<int> watchReceiptChanges(String conversationId) =>
      const Stream.empty();

  @override
  Future<bool?> isContactBlocked(String peerId) async => null;

  @override
  Future<bool> supportsOutbox() async => false;

  String? submittedContent;
  bool failSend = false;
  List<ConversationRecord> conversations = const [];

  @override
  Future<List<ConversationRecord>> getConversations({
    int limit = 30,
    int offset = 0,
  }) async => conversations;

  @override
  Future<ConversationRecord?> getConversation(String conversationId) async =>
      null;

  @override
  Future<void> markConversationRead(
    String conversationId, {
    required String messageId,
    required DateTime createdAt,
  }) async {}

  @override
  Future<MessageRecord> sendMessage({
    required String conversationId,
    required String content,
  }) async {
    if (failSend) throw StateError('private backend detail');
    submittedContent = content;
    return MessageRecord(
      id: 'sent-message',
      conversationId: conversationId,
      senderId: _currentUserId,
      content: content,
      status: MessageStatus.sent,
      isEdited: false,
      createdAt: DateTime.utc(2026),
    );
  }
}

class _PagedFixtureRepository extends _FixtureConversationRepository {
  Completer<List<MessageRecord>>? pending;

  @override
  Future<List<MessageRecord>> getMessages(
    String conversationId, {
    int limit = 50,
    DateTime? before,
    String? beforeId,
  }) async =>
      pending?.future ??
      [_message(senderId: _otherUserId, content: 'Old private message')];
}

ConversationRecord _conversation({bool isGroup = false}) {
  final joinedAt = DateTime.utc(2026, 1, 1);
  return ConversationRecord(
    id: _conversationId,
    title: isGroup ? 'Teaching team' : null,
    isGroup: isGroup,
    createdAt: joinedAt,
    updatedAt: joinedAt,
    members: [
      ConversationMemberRecord(
        conversationId: _conversationId,
        userId: _currentUserId,
        joinedAt: joinedAt,
        lastReadAt: joinedAt,
        isAdmin: false,
        isMuted: false,
        profile: const ConversationProfile(
          id: _currentUserId,
          fullName: 'Fixture User',
        ),
      ),
      ConversationMemberRecord(
        conversationId: _conversationId,
        userId: _otherUserId,
        joinedAt: joinedAt,
        lastReadAt: joinedAt,
        isAdmin: false,
        isMuted: false,
        profile: const ConversationProfile(
          id: _otherUserId,
          fullName: 'Other Member',
        ),
      ),
    ],
  );
}

MessageRecord _message({required String senderId, required String content}) =>
    MessageRecord(
      id: 'message-$senderId',
      conversationId: _conversationId,
      senderId: senderId,
      content: content,
      status: MessageStatus.sent,
      isEdited: false,
      createdAt: DateTime.utc(2026, 1, 1, 12),
    );

void main() {
  for (final scenario in ['cached', 'pending', 'refresh']) {
    testWidgets(
      'thread discards $scenario older messages across scope changes',
      (tester) async {
        await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repository = _PagedFixtureRepository();
        if (scenario != 'cached') {
          repository.pending = Completer<List<MessageRecord>>();
        }
        final container = ProviderContainer(
          overrides: [
            authControllerProvider.overrideWith(_FixtureAuth.new),
            conversationRepositoryProvider.overrideWithValue(repository),
            messagesProvider.overrideWith(
              (ref, id) async => [
                for (var i = 0; i < 50; i++)
                  MessageRecord(
                    id: 'latest-$i',
                    conversationId: _conversationId,
                    senderId: _otherUserId,
                    content: 'Recent $i',
                    status: MessageStatus.sent,
                    isEdited: false,
                    createdAt: DateTime.utc(
                      2026,
                      1,
                      2,
                    ).subtract(Duration(minutes: i)),
                  ),
              ],
            ),
          ],
        );
        addTearDown(container.dispose);
        await tester.pumpWidget(
          TranslationProvider(
            child: UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                home: ConversationThreadScreen(
                  conversationId: _conversationId,
                  initialConversation: _conversation(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text(t.messaging.load_older),
          500,
          scrollable: find
              .descendant(
                of: find.byType(ListView),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.tap(find.text(t.messaging.load_older));
        await tester.pump();
        if (scenario == 'cached') {
          await tester.pumpAndSettle();
          expect(find.text('Old private message'), findsOneWidget);
        }
        await tester.enterText(find.byType(TextField), 'private draft');
        if (scenario == 'refresh') {
          await tester.tap(find.byTooltip(t.messaging.refresh));
        } else {
          (container.read(authControllerProvider.notifier) as _FixtureAuth)
              .changePermissions({'messaging.access', 'profile.read'});
        }
        if (scenario == 'refresh') {
          await tester.pump();
        } else {
          await tester.pumpAndSettle();
        }
        final gate = repository.pending;
        if (gate != null) {
          gate.complete([
            _message(senderId: _otherUserId, content: 'Old private message'),
          ]);
          await tester.pumpAndSettle();
        }
        expect(find.text('Old private message'), findsNothing);
        if (scenario != 'refresh') {
          expect(
            tester.widget<TextField>(find.byType(TextField)).controller!.text,
            isEmpty,
          );
        }
        (container.read(authControllerProvider.notifier) as _FixtureAuth)
            .changePermissions({});
        await tester.pumpAndSettle();
        expect(find.text(t.messaging.unavailable), findsOneWidget);
        expect(find.byType(TextField), findsNothing);
        expect(find.text('Other Member'), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
  test(
    'legacy Professor Chat resolves the matching shared group record',
    () async {
      final joinedAt = DateTime.utc(2026, 1, 1);
      final group = ConversationRecord(
        id: _conversationId,
        title: 'Teaching team',
        isGroup: true,
        createdAt: joinedAt,
        updatedAt: joinedAt,
        members: [
          ConversationMemberRecord(
            conversationId: _conversationId,
            userId: 'professor-profile',
            joinedAt: joinedAt,
            lastReadAt: joinedAt,
            isAdmin: true,
            isMuted: false,
            profile: const ConversationProfile(
              id: 'professor-profile',
              fullName: 'Professor Fixture',
            ),
          ),
        ],
      );
      final repository = _FixtureConversationRepository()
        ..conversations = [group];
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(_FixtureAuth.new),
          conversationRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      final resolved = await container.read(
        professorTeamConversationProvider('professor-profile').future,
      );

      expect(resolved?.id, _conversationId);
      expect(resolved?.title, 'Teaching team');
      (container.read(authControllerProvider.notifier) as _FixtureAuth)
          .changePermissions({});
      expect(
        await container.read(
          professorTeamConversationProvider('professor-profile').future,
        ),
        isNull,
      );
    },
  );

  testWidgets('thread distinguishes senders and prevents empty send', (
    tester,
  ) async {
    LocaleSettings.setLocale(AppLocale.en);
    final repository = _FixtureConversationRepository();
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_FixtureAuth.new),
            conversationRepositoryProvider.overrideWithValue(repository),
            messagesProvider.overrideWith(
              (ref, id) async => [
                _message(senderId: _otherUserId, content: 'Incoming message'),
                _message(senderId: _currentUserId, content: 'My message'),
              ],
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: ConversationThreadScreen(
              conversationId: _conversationId,
              initialConversation: _conversation(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Incoming message'), findsOneWidget);
    expect(find.text('Other Member'), findsOneWidget);
    expect(find.text('My message'), findsOneWidget);
    expect(find.text('You'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(TextField))),
      TextDirection.ltr,
    );

    final sendButton = find.ancestor(
      of: find.byIcon(Icons.send_rounded),
      matching: find.byType(IconButton),
    );
    expect(sendButton, findsNothing);
    final microphone = find.byKey(const ValueKey('chat-composer-microphone'));
    expect(microphone, findsOneWidget);
    expect(tester.getSize(microphone).width, greaterThanOrEqualTo(44));
    expect(tester.getSize(microphone).height, greaterThanOrEqualTo(44));
    expect(repository.submittedContent, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('thread preserves RTL with dark theme and larger text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    LocaleSettings.setLocale(AppLocale.ar);

    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_FixtureAuth.new),
            messagesProvider.overrideWith(
              (ref, id) async => [
                _message(senderId: _otherUserId, content: 'رسالة بالعربية'),
                _message(senderId: _currentUserId, content: 'English message'),
              ],
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.dark,
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: ConversationThreadScreen(
                conversationId: _conversationId,
                initialConversation: _conversation(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      Directionality.of(tester.element(find.byType(TextField))),
      TextDirection.rtl,
    );
    expect(find.text('رسالة بالعربية'), findsOneWidget);
    expect(find.text('English message'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('legacy Professor Chat header preserves the real member count', (
    tester,
  ) async {
    LocaleSettings.setLocale(AppLocale.en);
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_FixtureAuth.new),
            messagesProvider.overrideWith((ref, id) async => const []),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: ConversationThreadScreen(
              conversationId: _conversationId,
              initialConversation: _conversation(isGroup: true),
              legacyProfessorContext: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('TA Team Chat'), findsOneWidget);
    expect(find.text('Members: 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('missing or unauthorized conversation fails closed', (
    tester,
  ) async {
    LocaleSettings.setLocale(AppLocale.en);
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_FixtureAuth.new),
            conversationRepositoryProvider.overrideWithValue(
              _FixtureConversationRepository(),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ConversationThreadScreen(
              conversationId: _conversationId,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'This conversation is unavailable or you are no longer a member.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('StateError'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('failed send keeps draft and hides backend exception', (
    tester,
  ) async {
    LocaleSettings.setLocale(AppLocale.en);
    final repository = _FixtureConversationRepository()..failSend = true;
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_FixtureAuth.new),
            conversationRepositoryProvider.overrideWithValue(repository),
            messagesProvider.overrideWith((ref, id) async => const []),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: ConversationThreadScreen(
              conversationId: _conversationId,
              initialConversation: _conversation(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final composer = find.byType(TextField);
    await tester.enterText(composer, 'Keep this draft');
    await tester.pump();
    expect(
      tester.widget<TextField>(composer).controller!.text,
      'Keep this draft',
    );
    final sendButton = find.ancestor(
      of: find.byIcon(Icons.send_rounded),
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(sendButton).onPressed, isNotNull);
    await tester.tap(sendButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Keep this draft'), findsOneWidget);
    expect(find.textContaining('private backend detail'), findsNothing);
    expect(find.byType(SnackBar), findsAtLeastNWidgets(1));
    expect(find.textContaining('could not be sent'), findsAtLeastNWidgets(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('successful send trims input and clears the composer', (
    tester,
  ) async {
    LocaleSettings.setLocale(AppLocale.en);
    final repository = _FixtureConversationRepository();
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_FixtureAuth.new),
            conversationRepositoryProvider.overrideWithValue(repository),
            messagesProvider.overrideWith((ref, id) async => const []),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: ConversationThreadScreen(
              conversationId: _conversationId,
              initialConversation: _conversation(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final composer = find.byType(TextField);
    await tester.enterText(composer, '  Hello Horus  ');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    expect(repository.submittedContent, 'Hello Horus');
    expect(tester.widget<TextField>(composer).controller!.text, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
