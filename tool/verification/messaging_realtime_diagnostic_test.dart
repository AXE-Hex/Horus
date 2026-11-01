import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  test('local Realtime subscription reports database readiness', () async {
    final settings =
        jsonDecode(File('/tmp/horus-regression-status.json').readAsStringSync())
            as Map;
    final accounts =
        jsonDecode(
              File('/tmp/horus-regression-credentials.json').readAsStringSync(),
            )
            as Map;
    expect(settings['API_URL'], 'http://127.0.0.1:57321');
    final client = SupabaseClient(
      settings['API_URL'] as String,
      settings['ANON_KEY'] as String,
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    await client.auth.signInWithPassword(
      email: accounts['professor']['email'] as String,
      password: accounts['professor']['password'] as String,
    );
    final event = Completer<Map<String, dynamic>>();
    final channel = client
        .channel('horus:local-diagnostic')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'conversations',
          callback: (_) {},
        )
        .onSystemEvents((payload) {
          final row = Map<String, dynamic>.from(payload as Map);
          if (!event.isCompleted) event.complete(row);
        })
        .subscribe();
    try {
      final state = await event.future.timeout(const Duration(seconds: 15));
      print(
        'Local CDC status: ${state['status']}; extension: ${state['extension']}',
      );
      expect(state['status'], 'ok');
    } finally {
      await client.removeChannel(channel);
      await client.dispose();
    }
  });
}
