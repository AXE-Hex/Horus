import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Scoped invalidation stream. Never trust a change payload as a student's
/// effective registration status. RLS protects the published table.
Stream<int> registrationWindowChanges(
  SupabaseClient client, {
  required String userId,
  required String collegeId,
  required String semesterId,
}) {
  if (client.auth.currentUser?.id != userId) return const Stream.empty();
  RealtimeChannel? channel;
  var sequence = 0;
  var cancelled = false;
  late final StreamController<int> controller;

  void notify() {
    if (!cancelled &&
        !controller.isClosed &&
        client.auth.currentUser?.id == userId) {
      controller.add(++sequence);
    }
  }

  controller = StreamController<int>(
    onListen: () {
      channel = client
          .channel(
            'registration_windows_${userId}_${collegeId}_${semesterId}_${identityHashCode(controller)}',
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'registration_windows',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'college_id',
              value: collegeId,
            ),
            callback: (payload) {
              final row = payload.newRecord.isNotEmpty
                  ? payload.newRecord
                  : payload.oldRecord;
              if (row['semester_id'] == semesterId ||
                  payload.eventType == PostgresChangeEvent.delete) {
                notify();
              }
            },
          )
          .subscribe((status, _) {
            // A catch-up read after joining also covers missed events while
            // reconnecting or between the first RPC and subscription setup.
            if (status == RealtimeSubscribeStatus.subscribed) notify();
          });
    },
    onCancel: () async {
      cancelled = true;
      final current = channel;
      channel = null;
      if (current != null) await client.removeChannel(current);
      // Do not await close from onCancel.
      unawaited(controller.close());
    },
  );
  return controller.stream;
}
