import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';
import 'package:horus/features/profiles/profiles.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test(
    'local profile, avatar and course contracts enforce caller identity',
    () async {
      const statusFile = String.fromEnvironment('HORUS_LOCAL_STATUS_FILE');
      const credentialsFile = String.fromEnvironment(
        'HORUS_LOCAL_CREDENTIALS_FILE',
      );
      expect(
        statusFile,
        isNotEmpty,
        reason: 'Provide credentials for the isolated local stack.',
      );
      final settings =
          jsonDecode(File(statusFile).readAsStringSync())
              as Map<String, dynamic>;
      final fixtures =
          jsonDecode(File(credentialsFile).readAsStringSync())
              as Map<String, dynamic>;
      final url = settings['API_URL'] as String;
      expect(Uri.parse(url).host, '127.0.0.1');
      expect(Uri.parse(url).port, 56321);
      final owner = fixtures['1'] as Map<String, dynamic>;
      final other = fixtures['11'] as Map<String, dynamic>;
      final client = SupabaseClient(
        url,
        settings['ANON_KEY'] as String,
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      addTearDown(client.dispose);
      await client.auth.signInWithPassword(
        email: owner['email'] as String,
        password: owner['password'] as String,
      );
      final ownerId = owner['id'] as String;
      expect(client.auth.currentUser!.id, ownerId);
      final privateRows = await client.rpc('get_my_profile_private') as List;
      expect(privateRows, hasLength(1));
      final original = privateRows.single as Map<String, dynamic>;
      expect(original['email'], owner['email']);
      final publicProfile = await client
          .from('profiles')
          .select('full_name')
          .eq('id', ownerId)
          .single();
      final repository = ProfileRepository(client);
      final marker =
          'Local contract verification ${DateTime.now().microsecondsSinceEpoch}';
      try {
        await repository.updateOwnProfile(
          ownerId,
          ProfileChanges(
            fullName: publicProfile['full_name'] as String,
            phone: original['phone'] as String? ?? '',
            bio: marker,
          ),
        );
        final updated = await client.rpc('get_my_profile_private') as List;
        expect((updated.single as Map)['bio'], marker);
      } finally {
        await repository.updateOwnProfile(
          ownerId,
          ProfileChanges(
            fullName: publicProfile['full_name'] as String,
            phone: original['phone'] as String? ?? '',
            bio: original['bio'] as String? ?? '',
          ),
        );
      }
      final image = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVQIHWP4z8DwHwAFgAI/ScL8WQAAAABJRU5ErkJggg==',
      );
      final avatarUrl = await repository.uploadAvatar(
        ownerId,
        bytes: image,
        fileName: 'contract.png',
      );
      final path = Uri.parse(avatarUrl).path.split('/avatars/').last;
      try {
        expect(path, startsWith('$ownerId/'));
        expect(await client.storage.from('avatars').download(path), image);
        await expectLater(
          client.storage
              .from('avatars')
              .uploadBinary(
                '${other['id']}/forbidden.png',
                image,
                fileOptions: const FileOptions(contentType: 'image/png'),
              ),
          throwsA(isA<StorageException>()),
        );
        final registrations = await client
            .from('student_course_registrations')
            .select('course_id');
        expect(registrations, hasLength(1));
        final course = await AcademicRepository(
          client,
        ).getCourse(registrations.single['course_id'] as String);
        expect(course.name, startsWith('Synthetic AI Test Practicum'));
        expect(course.credits, 3);
      } finally {
        await client.storage.from('avatars').remove([path]);
        await client.auth.signOut();
      }
    },
  );
}
