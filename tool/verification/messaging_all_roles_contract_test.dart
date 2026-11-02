import 'package:file_selector/file_selector.dart';
import 'package:horus/features/messaging/data/repositories/chat_media_repository.dart';
import 'package:horus/features/messaging/data/models/chat_pending_message.dart';
import 'package:horus/features/messaging/data/repositories/chat_presence_repository.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:horus/features/profiles/data/repositories/profile_directory_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'package:uuid/uuid.dart';

const _external = {'guest', 'parent', 'recruiter'};
const _uuid = Uuid();

class _Actor {
  _Actor(this.id, this.client);
  final String id;
  final SupabaseClient client;
  ConversationRepository get messages => ConversationRepository(client);
}

class _Changes {
  _Changes(Stream<int> stream) {
    subscription = stream.listen(
      (_) {
        count++;
        if (!ready.isCompleted) ready.complete();
      },
      onError: (Object error, StackTrace stack) {
        if (!ready.isCompleted) ready.completeError(error, stack);
        failure = error;
      },
    );
  }
  final ready = Completer<void>();
  late final StreamSubscription<int> subscription;
  int count = 0;
  Object? failure;
  Future<void> joined() => ready.future.timeout(const Duration(seconds: 15));
}

Future<void> _until(bool Function() condition) async {
  final deadline = DateTime.now().add(const Duration(seconds: 15));
  while (!condition() && DateTime.now().isBefore(deadline)) {
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
  expect(condition(), isTrue, reason: 'Real local Realtime event deadline');
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  late SupabaseClient admin;
  late Map<String, dynamic> settings;
  final actors = <String, _Actor>{};
  final roleIds = <String, String>{};
  final clients = <SupabaseClient>[];
  final createdUsers = <String>[];
  final createdConversations = <String>{};
  final mediaPaths = <String>[];
  final collegeIds = [_uuid.v4(), _uuid.v4()];
  final departmentIds = [_uuid.v4(), _uuid.v4(), _uuid.v4()];
  final run = _uuid.v4();
  final results = <String, String>{};
  late _Actor peer;
  late _Actor outsider;
  late String privateConversation;

  Future<_Actor> create(
    String role,
    String college,
    String department,
    String tag,
  ) async {
    final email = 'messaging-$run-$tag@horus.local';
    final password = '${_uuid.v4()}Aa9!';
    final created = await admin.auth.admin.createUser(
      AdminUserAttributes(
        email: email,
        password: password,
        emailConfirm: true,
        userMetadata: {
          'full_name': 'Synthetic $tag',
          'roles': ['rector'],
        },
      ),
    );
    final id = created.user!.id;
    createdUsers.add(id);
    await admin
        .from('profiles')
        .update({
          'full_name': 'Synthetic $tag',
          'full_name_ar': 'عضو اختباري $tag',
          'college_id': college,
          'department_id': department,
          'is_active': true,
          'is_banned': false,
        })
        .eq('id', id);
    await admin.from('user_roles').delete().eq('user_id', id);
    await admin.from('user_roles').insert({
      'user_id': id,
      'role_id': roleIds[role],
    });
    final client = SupabaseClient(
      settings['API_URL'] as String,
      settings['ANON_KEY'] as String,
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    clients.add(client);
    await client.auth.signInWithPassword(email: email, password: password);
    return _Actor(id, client);
  }

  Future<String> seededConversation(List<_Actor> members) async {
    final row = await admin
        .from('conversations')
        .insert({'created_by': members.first.id, 'is_group': false})
        .select('id')
        .single();
    final id = row['id'] as String;
    createdConversations.add(id);
    await admin.from('conversation_members').insert([
      for (final member in members)
        {'conversation_id': id, 'user_id': member.id},
    ]);
    return id;
  }

  setUpAll(() async {
    const path = String.fromEnvironment('HORUS_LOCAL_STATUS_FILE');
    settings =
        jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
    expect(
      settings['API_URL'],
      'http://127.0.0.1:57321',
      reason:
          'This account-creation harness must never target hosted Supabase.',
    );
    admin = SupabaseClient(
      settings['API_URL'] as String,
      settings['SERVICE_ROLE_KEY'] as String,
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    final definitions = await admin
        .from('role_definitions')
        .select('id,code')
        .eq('is_active', true);
    for (final row in definitions) {
      roleIds[row['code'] as String] = row['id'] as String;
    }
    expect(
      roleIds.keys.toSet(),
      UserRole.values.map((role) => role.toDbString()).toSet(),
    );
    for (var i = 0; i < collegeIds.length; i++) {
      await admin.from('colleges').insert({
        'id': collegeIds[i],
        'code': 'MSG-$run-$i',
        'name_en': 'Synthetic messaging college $i',
        'name_ar': 'كلية اختبار $i',
      });
    }
    for (var i = 0; i < departmentIds.length; i++) {
      await admin.from('departments').insert({
        'id': departmentIds[i],
        'college_id': collegeIds[i == 2 ? 1 : 0],
        'code': 'MSG-$run-$i',
        'name_en': 'Synthetic messaging department $i',
        'name_ar': 'قسم اختبار $i',
      });
    }
    var index = 0;
    for (final role in UserRole.values) {
      final code = role.toDbString();
      results[code] = 'not executed';
      actors[code] = await create(
        code,
        collegeIds[0],
        departmentIds[index++ % 2],
        code,
      );
    }
    peer = await create(
      'regular_student',
      collegeIds[0],
      departmentIds[0],
      'reference',
    );
    outsider = await create(
      'regular_student',
      collegeIds[1],
      departmentIds[2],
      'outsider',
    );
    privateConversation = await seededConversation([peer, outsider]);
  });

  tearDownAll(() async {
    try {
      if (mediaPaths.isNotEmpty) {
        await admin.storage.from('chat_uploads').remove(mediaPaths);
        await admin.storage.from('chat_attachments').remove(mediaPaths);
      }
      if (createdConversations.isNotEmpty) {
        await admin
            .from('conversations')
            .delete()
            .inFilter('id', createdConversations.toList());
      }
      for (final id in createdUsers.reversed) {
        await admin.auth.admin.deleteUser(id);
      }
      await admin.from('departments').delete().inFilter('id', departmentIds);
      await admin.from('colleges').delete().inFilter('id', collegeIds);
      const output = String.fromEnvironment('HORUS_MESSAGING_ROLE_RESULTS');
      if (output.isNotEmpty) {
        final resultFile = File(output);
        resultFile.parent.createSync(recursive: true);
        resultFile.writeAsStringSync(
          '${const JsonEncoder.withIndent('  ').convert(results)}\n',
        );
      }
    } finally {
      for (final client in clients) {
        await client.dispose();
      }
      await admin.dispose();
    }
  });

  for (final role in UserRole.values) {
    final code = role.toDbString();
    test(
      '$code actual Auth, discovery, creation, history, Realtime and isolation',
      () async {
        final actor = actors[code]!;
        final eligible = !_external.contains(code);
        expect(await actor.client.rpc<bool>('can_access_messaging'), eligible);
        final identity = ProviderContainer(
          overrides: [supabaseClientProvider.overrideWithValue(actor.client)],
        );
        try {
          await _until(() => identity.read(authControllerProvider).isReady);
          final auth = identity.read(authControllerProvider);
          expect(auth.profile!.roles, [
            role,
          ], reason: 'Only canonical assignments count, never user metadata.');
          expect(auth.hasPermission(RolePermission.accessMessaging), eligible);
          expect(canAccessRouteForState('/conversations', auth), eligible);
          expect(
            canAccessRouteForState('/conversations/$privateConversation', auth),
            eligible,
          );
        } finally {
          identity.dispose();
        }
        final presence = ChatPresenceRepository(actor.client);
        if (eligible) {
          expect(await presence.preferences(), isNotNull);
          await presence.heartbeat(actor.id, _uuid.v4(), 'online');
          expect(
            (await presence.peers([actor.id]))[actor.id]?.availability.name,
            'online',
          );
          expect(await presence.peers([outsider.id]), isEmpty);
        } else {
          await expectLater(
            presence.preferences(),
            throwsA(
              isA<PostgrestException>().having(
                (e) => e.code,
                'presence eligibility',
                '42501',
              ),
            ),
          );
        }
        // Every role, even leadership, is denied another conversation and private profile columns.
        expect(
          await actor.messages.getConversation(privateConversation),
          isNull,
        );
        expect(await actor.messages.getMessages(privateConversation), isEmpty);
        await expectLater(
          actor.client.from('profiles').select('email').eq('id', peer.id),
          throwsA(
            isA<PostgrestException>().having(
              (error) => error.code,
              'authorization denial',
              '42501',
            ),
          ),
        );
        await expectLater(
          actor.messages.sendMessage(
            conversationId: privateConversation,
            content: 'Unauthorized',
          ),
          throwsA(
            isA<PostgrestException>().having((e) => e.code, 'RLS', '42501'),
          ),
        );
        // Observe database payloads directly: refreshSession may legitimately
        // rejoin a channel and emit another subscription-ready refresh signal.
        final forbiddenPayloads = <PostgresChangePayload>[];
        final forbiddenReady = Completer<void>();
        final forbiddenChannel = actor.client
            .channel('role-denial:${_uuid.v4()}')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'conversations',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'id',
                value: privateConversation,
              ),
              callback: forbiddenPayloads.add,
            )
            .onSystemEvents((payload) {
              if (payload is Map &&
                  payload['extension'] == 'postgres_changes' &&
                  payload['status'] == 'ok' &&
                  !forbiddenReady.isCompleted) {
                forbiddenReady.complete();
              }
            })
            .subscribe();
        addTearDown(() => actor.client.removeChannel(forbiddenChannel));
        await forbiddenReady.future.timeout(const Duration(seconds: 15));
        final blockedEvents = _Changes(
          actor.messages.watchMessageChanges(privateConversation),
        );
        addTearDown(blockedEvents.subscription.cancel);
        await blockedEvents.joined();
        await peer.messages.sendMessage(
          conversationId: privateConversation,
          content: 'Private synthetic marker $code',
        );

        if (!eligible) {
          await expectLater(
            ProfileDirectoryRepository(actor.client).searchMessagePeople(),
            throwsA(
              isA<PostgrestException>().having(
                (e) => e.code,
                'RPC denied',
                '42501',
              ),
            ),
          );
          await expectLater(
            actor.messages.openCollegeConversation(peer.id),
            throwsA(
              isA<PostgrestException>().having(
                (e) => e.code,
                'RPC denied',
                '42501',
              ),
            ),
          );
          final injected = await seededConversation([peer, actor]);
          await expectLater(
            actor.client.rpc(
              'begin_chat_attachment',
              params: {
                'p_id': _uuid.v4(),
                'p_conversation_id': injected,
                'p_filename': 'denied.txt',
                'p_mime_type': 'text/plain',
                'p_byte_count': 10,
                'p_expected_actor': actor.id,
              },
            ),
            throwsA(
              isA<PostgrestException>().having(
                (e) => e.code,
                'external media denial',
                '42501',
              ),
            ),
          );
          expect(await actor.messages.getConversation(injected), isNull);
          await expectLater(
            actor.messages.sendMessage(
              conversationId: injected,
              content: 'Misassigned membership',
            ),
            throwsA(
              isA<PostgrestException>().having(
                (e) => e.code,
                'boundary',
                '42501',
              ),
            ),
          );
        } else {
          final directory = ProfileDirectoryRepository(actor.client);
          final people = await directory.searchMessagePeople(limit: 100);
          final expected =
              actors.entries
                  .where(
                    (entry) =>
                        !_external.contains(entry.key) && entry.key != code,
                  )
                  .map((entry) => entry.value.id)
                  .toSet()
                ..add(peer.id);
          expect(people.map((person) => person.id).toSet(), expected);
          final arabic = await directory.searchMessagePeople(
            query: 'عضو اختباري reference',
          );
          expect(arabic.map((person) => person.id), [peer.id]);
          final leadership = await directory.searchMessagePeople(
            role: UserRole.dean,
          );
          expect(
            leadership.map((person) => person.id),
            code == 'dean' ? isEmpty : [actors['dean']!.id],
          );
          final filtered = await directory.searchMessagePeople(
            departmentId: departmentIds[1],
            limit: 100,
          );
          expect(
            filtered.every((person) => person.departmentId == departmentIds[1]),
            isTrue,
          );
          expect(
            (await directory.searchMessagePeople(offset: 100, limit: 10)),
            isEmpty,
          );
          expect(
            await actor.messages.canMessageCollegeMember(outsider.id),
            isFalse,
          );
          await expectLater(
            actor.messages.openCollegeConversation(outsider.id),
            throwsA(
              isA<PostgrestException>().having(
                (e) => e.code,
                'college boundary',
                '42501',
              ),
            ),
          );
          final id = await actor.messages.openCollegeConversation(peer.id);
          createdConversations.add(id);
          expect(await peer.messages.openCollegeConversation(actor.id), id);
          final changes = _Changes(actor.messages.watchMessageChanges(id));
          final recipient = _Changes(peer.messages.watchMessageChanges(id));
          addTearDown(changes.subscription.cancel);
          addTearDown(recipient.subscription.cancel);
          await Future.wait([changes.joined(), recipient.joined()]);
          final incomingBaseline = changes.count;
          final incoming = await peer.messages.sendMessage(
            conversationId: id,
            content: 'Hello $code 🎓',
          );
          await _until(() => changes.count > incomingBaseline);
          expect((await actor.messages.getMessages(id)).single.id, incoming.id);
          final recipientBaseline = recipient.count;
          final outgoing = await actor.messages.sendMessage(
            conversationId: id,
            content: 'Reply $code',
          );
          await _until(() => recipient.count > recipientBaseline);
          expect(
            (await peer.messages.getMessages(id)).map((message) => message.id),
            contains(outgoing.id),
          );
          await actor.messages.markConversationRead(
            id,
            messageId: incoming.id,
            createdAt: incoming.createdAt,
          );
          expect(
            (await actor.messages.getConversations()).map((item) => item.id),
            contains(id),
          );
          await actor.client.auth.refreshSession();
          expect(
            (await actor.messages.getMessages(id)).map((item) => item.id),
            contains(outgoing.id),
          );
          await expectLater(
            actor.client.from('conversation_members').insert({
              'conversation_id': id,
              'user_id': outsider.id,
            }),
            throwsA(
              isA<PostgrestException>().having(
                (e) => e.code,
                'membership injection',
                '42501',
              ),
            ),
          );
          final media = ChatMediaRepository(
            actor.client,
            baseUrl: settings['API_URL'] as String,
            publicKey: settings['ANON_KEY'] as String,
          );
          final recipientMedia = ChatMediaRepository(
            peer.client,
            baseUrl: settings['API_URL'] as String,
            publicKey: settings['ANON_KEY'] as String,
          );
          final forbiddenMedia = ChatMediaRepository(
            outsider.client,
            baseUrl: settings['API_URL'] as String,
            publicKey: settings['ANON_KEY'] as String,
          );
          try {
            final bytes = utf8.encode('Synthetic authorized media for $code');
            var asset = await media.prepare(
              actor.id,
              XFile.fromData(
                bytes,
                path: 'role-notes.txt',
                mimeType: 'text/plain',
              ),
            );
            mediaPaths.add('$id/${actor.id}/${asset.id}');
            asset = await media.upload(
              owner: actor.id,
              conversationId: id,
              attachment: asset,
              abort: Completer<void>().future,
              onCheckpoint: (_) async {},
              onProgress: (_) {},
            );
            final intent = ChatPendingMessage(
              operationId: _uuid.v4(),
              senderId: actor.id,
              conversationId: id,
              content: 'Role media contract',
              queuedAt: DateTime.now().toUtc(),
              attachments: [asset],
            );
            final acknowledgements = await Future.wait([
              actor.messages.sendQueuedMessage(intent),
              actor.messages.sendQueuedMessage(intent),
            ]);
            final sent = acknowledgements.first;
            final retried = acknowledgements.last;
            expect(
              retried.id,
              sent.id,
              reason: 'Every authorized role retains idempotent media send',
            );
            expect(await recipientMedia.download(peer.id, asset.id), bytes);
            await expectLater(
              forbiddenMedia.download(outsider.id, asset.id),
              throwsA(isA<FunctionException>()),
            );
          } finally {
            media.dispose();
            recipientMedia.dispose();
            forbiddenMedia.dispose();
          }

          expect(changes.failure, isNull);
          expect(recipient.failure, isNull);
        }
        await Future<void>.delayed(const Duration(seconds: 1));
        expect(
          forbiddenPayloads,
          isEmpty,
          reason:
              'No database payload may reach a nonmember, including after token refresh.',
        );
        expect(blockedEvents.failure, isNull);
        results[code] = eligible
            ? 'PASS: scoped UI/Auth/API/presence/media/idempotency/send/receive/history/Realtime; cross-scope denied'
            : 'PASS: Auth valid; internal messaging/discovery/history/send/Realtime denied; policy relationship missing';
      },
      timeout: const Timeout(Duration(minutes: 2)),
    );
  }

  test(
    'anonymous API and private capability endpoints remain closed',
    () async {
      final anonymous = SupabaseClient(
        settings['API_URL'] as String,
        settings['ANON_KEY'] as String,
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      try {
        await expectLater(
          anonymous.rpc<bool>('can_access_messaging'),
          throwsA(
            isA<PostgrestException>().having(
              (e) => e.code,
              'anonymous execute denied',
              '42501',
            ),
          ),
        );
        await expectLater(
          actors['professor']!.client
              .schema('private')
              .from('messaging_role_access')
              .select(),
          throwsA(
            isA<PostgrestException>().having(
              (e) => e.code,
              'private API schema excluded',
              'PGRST106',
            ),
          ),
        );
      } finally {
        await anonymous.dispose();
      }
    },
  );

  test(
    'revocation, expiry, inconsistent affiliation and multi-role boundaries',
    () async {
      final actor = actors['professor']!;
      final id = await actor.messages.openCollegeConversation(peer.id);
      createdConversations.add(id);
      await peer.messages.sendMessage(
        conversationId: id,
        content: 'Existing history before revocation',
      );
      final persisted = (await actor.messages.getMessages(id)).first;
      await actor.client
          .from('conversation_members')
          .update({
            'last_read_at': DateTime.now()
                .toUtc()
                .add(const Duration(days: 1))
                .toIso8601String(),
          })
          .eq('conversation_id', id)
          .eq('user_id', actor.id);
      final legacyReceipt = (await actor.messages.getConversation(
        id,
      ))!.members.singleWhere((member) => member.userId == actor.id);
      expect(
        legacyReceipt.lastReadAt.isAtSameMomentAs(persisted.createdAt),
        isTrue,
        reason:
            'Older clock-based clients remain functional without storing future read cutoffs.',
      );
      await admin
          .from('user_roles')
          .update({
            'granted_at': DateTime.now()
                .toUtc()
                .subtract(const Duration(minutes: 2))
                .toIso8601String(),
            'expires_at': DateTime.now()
                .toUtc()
                .subtract(const Duration(minutes: 1))
                .toIso8601String(),
          })
          .eq('user_id', actor.id);
      expect(await actor.client.rpc<bool>('can_access_messaging'), isFalse);
      expect(await actor.messages.getMessages(id), isEmpty);
      await expectLater(
        actor.messages.sendMessage(conversationId: id, content: 'Expired'),
        throwsA(
          isA<PostgrestException>().having(
            (error) => error.code,
            'authorization denial',
            '42501',
          ),
        ),
      );
      await admin
          .from('user_roles')
          .update({'expires_at': null})
          .eq('user_id', actor.id);
      await expectLater(
        admin
            .from('profiles')
            .update({'department_id': departmentIds[2]})
            .eq('id', actor.id),
        throwsA(
          isA<PostgrestException>().having(
            (e) => e.code,
            'department/college constraint',
            '23503',
          ),
        ),
      );
      expect(await actor.messages.canMessageCollegeMember(peer.id), isTrue);

      await admin
          .from('profiles')
          .update({'department_id': departmentIds[0], 'college_id': null})
          .eq('id', actor.id);
      expect(await actor.client.rpc<bool>('can_access_messaging'), isTrue);
      expect(
        await ProfileDirectoryRepository(actor.client).searchMessagePeople(),
        isEmpty,
      );
      expect(
        await actor.messages.getMessages(id),
        isNotEmpty,
        reason: 'Existing member history is preserved without broad discovery.',
      );
      await admin
          .from('profiles')
          .update({'college_id': collegeIds[0]})
          .eq('id', actor.id);
      for (final flag in ['is_banned', 'is_active']) {
        await admin
            .from('profiles')
            .update({flag: flag == 'is_banned'})
            .eq('id', actor.id);
        expect(await actor.client.rpc<bool>('can_access_messaging'), isFalse);
        await admin
            .from('profiles')
            .update({flag: flag != 'is_banned'})
            .eq('id', actor.id);
      }
      // A creator who has left must not receive conversation previews or events.
      final removed = _Changes(actor.messages.watchMessageChanges(id));
      addTearDown(removed.subscription.cancel);
      await removed.joined();
      await admin
          .from('conversation_members')
          .delete()
          .eq('conversation_id', id)
          .eq('user_id', actor.id);
      expect(await actor.messages.getConversation(id), isNull);
      expect(await actor.messages.getMessages(id), isEmpty);
      await peer.messages.sendMessage(
        conversationId: id,
        content: 'After membership revocation',
      );
      await Future<void>.delayed(const Duration(seconds: 1));
      expect(
        removed.count,
        1,
        reason: 'Former creator receives no private preview event.',
      );
      await admin
          .from('user_roles')
          .update({
            'granted_at': DateTime.now()
                .toUtc()
                .add(const Duration(hours: 1))
                .toIso8601String(),
            'expires_at': null,
          })
          .eq('user_id', actor.id);
      expect(await actor.client.rpc<bool>('can_access_messaging'), isFalse);
      await admin
          .from('user_roles')
          .update({
            'granted_at': DateTime.now()
                .toUtc()
                .subtract(const Duration(minutes: 2))
                .toIso8601String(),
          })
          .eq('user_id', actor.id);
      await admin
          .from('profiles')
          .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
          .eq('id', actor.id);
      expect(await actor.client.rpc<bool>('can_access_messaging'), isFalse);
      await admin
          .from('profiles')
          .update({'deleted_at': null})
          .eq('id', actor.id);
      await admin
          .from('colleges')
          .update({'is_active': false})
          .eq('id', collegeIds[0]);
      expect(await actor.messages.canMessageCollegeMember(peer.id), isFalse);
      expect(
        await ProfileDirectoryRepository(actor.client).searchMessagePeople(),
        isEmpty,
      );
      await admin
          .from('colleges')
          .update({'is_active': true})
          .eq('id', collegeIds[0]);
      final guest = actors['guest']!;
      await admin.from('user_roles').insert({
        'user_id': guest.id,
        'role_id': roleIds['professor'],
      });
      expect(await guest.client.rpc<bool>('can_access_messaging'), isTrue);
      final multiId = await guest.messages.openCollegeConversation(peer.id);
      createdConversations.add(multiId);
      await admin
          .from('user_roles')
          .delete()
          .eq('user_id', guest.id)
          .eq('role_id', roleIds['professor']!);
      expect(await guest.client.rpc<bool>('can_access_messaging'), isFalse);
      expect(await guest.messages.getConversation(multiId), isNull);
      await expectLater(
        guest.client.from('user_roles').insert({
          'user_id': guest.id,
          'role_id': roleIds['rector'],
        }),
        throwsA(
          isA<PostgrestException>().having(
            (error) => error.code,
            'authorization denial',
            '42501',
          ),
        ),
      );
      await expectLater(
        actor.client
            .from('profiles')
            .update({'college_id': collegeIds[1]})
            .eq('id', actor.id),
        throwsA(
          isA<PostgrestException>().having(
            (error) => error.code,
            'authorization denial',
            '42501',
          ),
        ),
      );
    },
  );
}
