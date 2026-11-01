import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/academic/data/repositories/professor_repository.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:horus/features/profiles/profiles.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test(
    'isolated college messaging persists, reuses concurrent pairs and denies nonmembers',
    () async {
      const settingsPath = String.fromEnvironment('HORUS_LOCAL_STATUS_FILE');
      const credentialsPath = String.fromEnvironment(
        'HORUS_LOCAL_CREDENTIALS_FILE',
      );
      final settings =
          jsonDecode(File(settingsPath).readAsStringSync())
              as Map<String, dynamic>;
      final fixtures =
          jsonDecode(File(credentialsPath).readAsStringSync())
              as Map<String, dynamic>;
      final url = settings['API_URL'] as String;
      final endpoint = Uri.parse(url);
      expect(endpoint.host, '127.0.0.1');
      expect(
        endpoint.port,
        57321,
        reason: 'Never run write contracts against hosted Supabase.',
      );
      final clients = <SupabaseClient>[];
      Future<SupabaseClient> login(String key) async {
        final client = SupabaseClient(
          url,
          settings['ANON_KEY'] as String,
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        );
        clients.add(client);
        final credentials = fixtures[key] as Map<String, dynamic>;
        await client.auth.signInWithPassword(
          email: credentials['email'] as String,
          password: credentials['password'] as String,
        );
        return client;
      }

      addTearDown(() async {
        for (final client in clients) {
          await client.dispose();
        }
      });
      final student = await login('student');
      final professor = await login('professor');
      final other = await login('unrelated');
      final guest = await login('guest');
      final professorId = professor.auth.currentUser!.id;
      final studentId = student.auth.currentUser!.id;
      final admin = SupabaseClient(
        url,
        settings['SERVICE_ROLE_KEY'] as String,
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      clients.add(admin);
      final existing = await admin
          .from('conversations')
          .select('id,conversation_members(user_id)')
          .eq('is_group', false);
      final pair = {studentId, professorId};
      expect(
        existing.where((row) {
          final members = (row['conversation_members'] as List)
              .map((member) => member['user_id'] as String)
              .toSet();
          return members.length == 2 && members.containsAll(pair);
        }),
        isEmpty,
        reason:
            'Use an isolated fixture pair; never alter an existing conversation.',
      );
      String? createdConversation;
      addTearDown(() async {
        if (createdConversation != null) {
          await admin
              .from('conversations')
              .delete()
              .eq('id', createdConversation);
        }
      });
      final studentRepository = ConversationRepository(student);
      final professorRepository = ConversationRepository(professor);
      expect(
        await studentRepository.canMessageCollegeMember(professorId),
        isTrue,
      );
      expect(
        await ConversationRepository(
          guest,
        ).canMessageCollegeMember(professorId),
        isFalse,
      );
      final profile = await ProfessorRepository(
        student,
      ).getFullProfessorProfile(professorId);
      expect(profile?.id, professorId);
      expect(profile?.name, 'Development Professor');
      expect(
        profile?.roles,
        isNotEmpty,
        reason: 'Actual public academic roles must be displayed.',
      );
      expect(
        profile?.email,
        isEmpty,
        reason: 'Public academic profile must not reveal private email.',
      );
      final people = await ProfileDirectoryRepository(
        student,
      ).searchMessagePeople(query: 'Professor');
      expect(people.map((person) => person.id), contains(professorId));
      expect(people.every((person) => person.collegeId != null), isTrue);
      final conversations = await Future.wait([
        for (var i = 0; i < 12; i++)
          i.isEven
              ? studentRepository.openCollegeConversation(professorId)
              : professorRepository.openCollegeConversation(studentId),
      ]);
      expect(
        conversations.toSet(),
        hasLength(1),
        reason: 'Opposite callers must share one atomic pair.',
      );
      final id = conversations.first;
      createdConversation = id;
      final peerReady = Completer<void>();
      final delivered = Completer<void>();
      final unrelatedReady = Completer<void>();
      var unrelatedEvents = 0;
      final peerChanges = professorRepository
          .watchMessageChanges(id)
          .listen(
            (_) {
              if (!peerReady.isCompleted) {
                peerReady.complete();
              } else if (!delivered.isCompleted) {
                delivered.complete();
              }
            },
            onError: (Object error) {
              if (!peerReady.isCompleted) {
                peerReady.completeError(error);
              } else if (!delivered.isCompleted) {
                delivered.completeError(error);
              }
            },
          );
      final unrelatedChanges = ConversationRepository(other)
          .watchMessageChanges(id)
          .listen(
            (_) {
              unrelatedEvents++;
              if (!unrelatedReady.isCompleted) unrelatedReady.complete();
            },
            onError: (Object error) {
              if (!unrelatedReady.isCompleted) {
                unrelatedReady.completeError(error);
              }
            },
          );
      addTearDown(() async {
        await peerChanges.cancel();
        await unrelatedChanges.cancel();
      });
      await Future.wait([peerReady.future, unrelatedReady.future]).timeout(
        const Duration(seconds: 15),
        onTimeout: () =>
            throw StateError('Local recipient subscriptions did not join'),
      );
      final marker =
          'Isolated messaging contract ${DateTime.now().microsecondsSinceEpoch} 🎓';
      final sent = await studentRepository.sendMessage(
        conversationId: id,
        content: marker,
      );
      expect(sent.content, marker);
      expect(sent.senderId, studentId);
      await delivered.future.timeout(
        const Duration(seconds: 15),
        onTimeout: () => throw StateError(
          'Committed message was not delivered by local Realtime',
        ),
      );
      await Future<void>.delayed(const Duration(seconds: 1));
      expect(
        unrelatedEvents,
        1,
        reason: 'Only subscribe acknowledgement is allowed for a nonmember.',
      );
      await peerChanges.cancel();
      await unrelatedChanges.cancel();
      await Future.wait([
        for (var i = 0; i < 12; i++)
          (i.isEven ? studentRepository : professorRepository).sendMessage(
            conversationId: id,
            content: '$marker concurrent $i',
          ),
      ]);
      final concurrentHistory = await professorRepository.getMessages(id);
      final inbox = await professorRepository.getConversation(id);
      expect(
        inbox!.lastMessage,
        concurrentHistory.first.content,
        reason:
            'Concurrent sends must not overwrite the preview with an older message.',
      );
      await professor.auth.signOut();
      final restored = await login('professor');
      final peerRepository = ConversationRepository(restored);
      final history = await peerRepository.getMessages(id);
      expect(
        history.where((message) => message.id == sent.id).single.content,
        marker,
      );
      await peerRepository.markConversationRead(
        id,
        messageId: history.first.id,
        createdAt: history.first.createdAt,
      );
      final conversation = await peerRepository.getConversation(id);
      final reader = conversation!.members.singleWhere(
        (member) => member.userId == professorId,
      );
      expect(
        reader.lastReadAt.isAtSameMomentAs(history.first.createdAt),
        isTrue,
        reason:
            'Receipt cutoff must match a persisted message, not the client clock.',
      );
      final newer = await studentRepository.sendMessage(
        conversationId: id,
        content: '$marker unseen',
      );
      final afterReceipt = await peerRepository.getConversation(id);
      expect(
        afterReceipt!.lastMessageAt!.isAfter(reader.lastReadAt),
        isTrue,
        reason:
            'Messages arriving after the acknowledged cutoff must remain unread.',
      );
      expect(afterReceipt.lastMessage, newer.content);
      expect(conversation.members.map((member) => member.userId).toSet(), {
        studentId,
        professorId,
      });
      expect(await ConversationRepository(other).getMessages(id), isEmpty);
      expect(await ConversationRepository(other).getConversation(id), isNull);
      await expectLater(
        ConversationRepository(
          other,
        ).sendMessage(conversationId: id, content: 'Unauthorized delivery'),
        throwsA(
          isA<PostgrestException>().having(
            (error) => error.code,
            'code',
            '42501',
          ),
        ),
      );
      await expectLater(
        ConversationRepository(guest).openCollegeConversation(studentId),
        throwsA(
          isA<PostgrestException>().having(
            (error) => error.code,
            'code',
            '42501',
          ),
        ),
      );
    },
  );
}
