import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/feed/presentation/screens/create_post_screen.dart';
import 'package:horus/features/institutional/institutional.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, User, AuthClientOptions;

class _Author extends AuthController {
  @override
  AuthState build() => AuthState(
    user: User(
      id: 'author',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-01-01T00:00:00Z',
    ),
    profile: ProfileModel(
      id: 'author',
      email: 'author@example.invalid',
      fullName: 'Author',
      roles: const [UserRole.student],
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: {RolePermission.createPost.code},
  );
}

void main() {
  for (final failOld in [false, true]) {
    testWidgets(
      'late college A ${failOld ? 'failure' : 'result'} cannot replace the selected college B department',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
        final catalogLoaded = Completer<void>();
        final firstStarted = Completer<void>();
        final firstRelease = Completer<void>();
        final secondLoaded = Completer<void>();
        final client = (await tester.runAsync(
          () async => SupabaseClient(
            'http://localhost:56321',
            'test-key',
            authOptions: const AuthClientOptions(autoRefreshToken: false),
            httpClient: MockClient((request) async {
              final Object payload;
              if (request.url.path.endsWith('/colleges')) {
                payload = [
                  for (final id in ['a', 'b'])
                    {
                      'id': id,
                      'name_en': 'College ${id.toUpperCase()}',
                      'name_ar': 'College ${id.toUpperCase()}',
                      'created_at': '2026-01-01T00:00:00Z',
                    },
                ];
                catalogLoaded.complete();
              } else {
                expect(request.url.path, endsWith('/departments'));
                final id = request.url.queryParameters['college_id'] == 'eq.a'
                    ? 'a'
                    : 'b';
                if (id == 'a') {
                  firstStarted.complete();
                  await firstRelease.future;
                  if (failOld) {
                    return http.Response(
                      '{"message":"private policy diagnostics","code":"42501"}',
                      403,
                      request: request,
                      headers: {'content-type': 'application/json'},
                    );
                  }
                } else {
                  secondLoaded.complete();
                }
                payload = [
                  {
                    'id': 'department-$id',
                    'college_id': id,
                    'name_en': 'Department ${id.toUpperCase()}',
                    'name_ar': 'Department ${id.toUpperCase()}',
                    'created_at': '2026-01-01T00:00:00Z',
                  },
                ];
              }
              return http.Response(
                jsonEncode(payload),
                200,
                request: request,
                headers: {'content-type': 'application/json'},
              );
            }),
          ),
        ))!;
        addTearDown(() => tester.runAsync(client.dispose));
        await tester.pumpWidget(
          TranslationProvider(
            child: ProviderScope(
              overrides: [
                authControllerProvider.overrideWith(_Author.new),
                institutionalRepositoryProvider.overrideWithValue(
                  InstitutionalRepository(client),
                ),
              ],
              child: const MaterialApp(home: CreatePostScreen()),
            ),
          ),
        );
        await tester.runAsync(() => catalogLoaded.future);
        await tester.pumpAndSettle();
        await tester.tap(find.byType(DropdownButton<String>).first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('College A').last);
        await tester.pump();
        await tester.runAsync(() => firstStarted.future);
        await tester.tap(find.byType(DropdownButton<String>).first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('College B').last);
        await tester.pump();
        await tester.runAsync(() => secondLoaded.future);
        await tester.pumpAndSettle();
        await tester.tap(find.byType(DropdownButton<String>).last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Department B').last);
        await tester.pumpAndSettle();
        expect(find.text('Department B'), findsOneWidget);
        await tester.runAsync(() async {
          firstRelease.complete();
          await Future<void>(() {});
        });
        await tester.pumpAndSettle();
        expect(find.text('Department B'), findsOneWidget);
        expect(find.text('Department A'), findsNothing);
        expect(find.text(t.academic.error), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
