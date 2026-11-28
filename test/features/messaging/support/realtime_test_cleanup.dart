import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Complete async provider-stream cancellation before the widget invariant check.
/// A stream's finally block may unsubscribe an already removed channel after
/// client disposal, scheduling the SDK's deferred empty-socket disconnect again.
/// Keep the normal SDK timings and timer-leak assertions enabled.
Future<void> finishRealtimeTestCleanup(
  WidgetTester tester,
  SupabaseClient client,
) async {
  await tester.pump();
  await tester.runAsync(() => client.realtime.disconnect());
  expect(client.getChannels(), isEmpty);
}
