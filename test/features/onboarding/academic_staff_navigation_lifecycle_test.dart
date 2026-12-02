import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/roles.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/academic/data/repositories/professor_repository.dart';
import 'package:horus/features/colleges/presentation/legacy_college_data.dart';
import 'package:horus/features/onboarding/presentation/screens/academic_staff_screen.dart';
import 'package:horus/features/profiles/profiles.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, AuthClientOptions;

const _professorId = '11111111-1111-1111-1111-111111111111';
const _collegeId = '22222222-2222-2222-2222-222222222222';

void main() {
  for (final cancel in [false, true]) {
    for (final failure in [false, true]) {
      testWidgets(
        'staff lookup retains its page: cancel=$cancel, failure=$failure',
        (tester) async {
          await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
          final started = Completer<void>();
          final release = Completer<void>();
          final client = (await tester.runAsync(
            () async => SupabaseClient(
              'http://localhost:56321',
              'test-key',
              authOptions: const AuthClientOptions(autoRefreshToken: false),
              httpClient: MockClient((request) async {
                expect(request.url.path, endsWith('/profiles'));
                started.complete();
                await release.future;
                return http.Response(
                  failure
                      ? '{"code":"42501","message":"private policy"}'
                      : 'null',
                  failure ? 403 : 200,
                  request: request,
                  headers: {'content-type': 'application/json'},
                );
              }),
            ),
          ))!;
          addTearDown(() => tester.runAsync(client.dispose));
          final router = GoRouter(
            initialLocation: '/home',
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, _) => const Scaffold(body: Text('Home fixture')),
              ),
              GoRoute(
                path: '/staff',
                builder: (_, _) =>
                    const AcademicStaffScreen(collegeData: {'id': _collegeId}),
              ),
            ],
          );
          addTearDown(router.dispose);
          await tester.pumpWidget(
            TranslationProvider(
              child: ProviderScope(
                overrides: [
                  legacyCollegeStaffProvider.overrideWith(
                    (ref, id) async => [
                      DirectoryProfileModel(
                        id: _professorId,
                        fullName: 'Fixture Professor',
                        roles: const [UserRole.professor],
                        collegeId: _collegeId,
                        createdAt: DateTime.utc(2026),
                      ),
                    ],
                  ),
                  professorRepositoryProvider.overrideWithValue(
                    ProfessorRepository(client),
                  ),
                ],
                child: MaterialApp.router(routerConfig: router),
              ),
            ),
          );
          router.push<void>('/staff');
          await tester.pumpAndSettle();
          await tester.tap(find.text('Fixture Professor'));
          await tester.pump();
          await tester.runAsync(() => started.future);
          if (cancel) {
            router.pop();
            await tester.pumpAndSettle();
          }
          await tester.runAsync(() async {
            release.complete();
            await Future<void>(() {});
          });
          await tester.pumpAndSettle();
          expect(find.byType(AcademicStaffScreen), findsOneWidget);
          expect(
            GoRouterState.of(
              tester.element(find.byType(AcademicStaffScreen)),
            ).uri.path,
            '/staff',
          );
          expect(
            find.text(t.academic.error),
            cancel ? findsNothing : findsOneWidget,
          );
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
        },
      );
    }
  }
}
