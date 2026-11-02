import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/profiles/domain/profile_changes.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(supabaseClientProvider)),
);

class ProfileRepository {
  ProfileRepository(this._client);

  final SupabaseClient _client;

  Session _sessionFor(String userId) {
    final session = _client.auth.currentSession;
    if (session == null || session.user.id != userId) {
      throw SecurityException(
        code: 'PROFILE-SESSION',
        message: t.auth.access_pending.body,
      );
    }
    return session;
  }

  Future<void> updateOwnProfile(String userId, ProfileChanges changes) async {
    final session = _sessionFor(userId);
    await _client
        .rpc(
          'update_my_profile',
          params: {
            'p_full_name': changes.fullName,
            'p_phone': changes.phone,
            'p_bio': changes.bio,
            if (changes.avatarUrl != null) 'p_avatar_url': changes.avatarUrl,
          },
        )
        .setHeader('Authorization', 'Bearer ${session.accessToken}');
  }

  Future<String> uploadAvatar(
    String userId, {
    required Uint8List bytes,
    required String fileName,
  }) async {
    final session = _sessionFor(userId);
    final extension = fileName.split('.').last;
    final path = '$userId/${DateTime.now().millisecondsSinceEpoch}.$extension';
    final avatars = _client.storage.from('avatars');
    await avatars.uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(
        headers: {'Authorization': 'Bearer ${session.accessToken}'},
      ),
    );
    return avatars.getPublicUrl(path);
  }
}
