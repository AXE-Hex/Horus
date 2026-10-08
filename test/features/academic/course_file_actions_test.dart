import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/academic/data/repositories/course_file_repository.dart';
import 'package:horus/features/academic/presentation/widgets/course_file_actions.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, AuthClientOptions, User;

class _Identity extends AuthController {
  @override
  AuthState build() => AuthState(
    user: User(
      id: 'file-actions-user',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-10-04T00:00:00Z',
    ),
  );

  void clear() => state = const AuthState();
}

class _Files extends CourseFileRepository {
  _Files(super.client);

  Completer<Uri> pending = Completer<Uri>();
  int calls = 0;

  @override
  Future<Uri> accessUrl({
    required String courseId,
    required String fileId,
    bool download = false,
  }) {
    calls++;
    return pending.future;
  }
}

void main() {
  for (final switchIdentity in [false, true]) {
    testWidgets(
      'pending access recovers safely; identity switch=$switchIdentity',
      (tester) async {
        LocaleSettings.setLocale(AppLocale.en);
        final client = await tester.runAsync(
          () async => SupabaseClient(
            'http://localhost:54321',
            'test-public-key',
            authOptions: const AuthClientOptions(autoRefreshToken: false),
          ),
        );
        final files = _Files(client!);
        final container = ProviderContainer(
          overrides: [
            authControllerProvider.overrideWith(_Identity.new),
            courseFileRepositoryProvider.overrideWithValue(files),
          ],
        );
        addTearDown(() async {
          container.dispose();
          await tester.runAsync(client.dispose);
        });
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TranslationProvider(
              child: const MaterialApp(
                home: Scaffold(
                  body: CourseFileActions(courseId: 'course', fileId: 'file'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.byType(PopupMenuButton<bool>));
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.course_workspace.open_material).last);
        await tester.pump();
        expect(files.calls, 1);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        if (switchIdentity) {
          (container.read(authControllerProvider.notifier) as _Identity)
              .clear();
          files.pending.complete(
            Uri.parse('https://example.invalid/private-file'),
          );
        } else {
          files.pending.completeError(StateError('private policy diagnostic'));
        }
        await tester.pumpAndSettle();
        expect(find.byType(PopupMenuButton<bool>), findsOneWidget);
        expect(find.text('private policy diagnostic'), findsNothing);
        expect(
          find.text(t.course_workspace.file_action_failed),
          switchIdentity ? findsNothing : findsOneWidget,
        );
      },
    );
  }
}
