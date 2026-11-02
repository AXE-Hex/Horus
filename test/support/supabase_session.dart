import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> restoreTestSession(SupabaseClient client, String userId) async {
  await client.auth.recoverSession(
    jsonEncode({
      'access_token': '$userId-token',
      'refresh_token': '$userId-refresh',
      'token_type': 'bearer',
      'expires_in': 3600,
      'expires_at': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
      'user': {
        'id': userId,
        'aud': 'authenticated',
        'app_metadata': <String, Object>{},
        'user_metadata': <String, Object>{},
        'created_at': '2026-01-01T00:00:00Z',
      },
    }),
  );
}
