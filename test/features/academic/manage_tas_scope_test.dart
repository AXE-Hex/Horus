import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/academic/data/models/professor_profile_models.dart';
import 'package:horus/features/academic/data/repositories/professor_repository.dart';
import 'package:horus/features/academic/presentation/providers/professor_provider.dart';
import 'package:horus/features/academic/presentation/screens/manage_tas_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, User, AuthClientOptions;

class _Staff extends AuthController {
  AuthState _actor(String college) => AuthState(
    user: User(
      id: 'professor',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-01-01T00:00:00Z',
    ),
    profile: ProfileModel(
      id: 'professor',
      email: 'professor@example.invalid',
      fullName: 'Professor',
      roles: const [UserRole.professor],
      collegeId: college,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: {RolePermission.manageTAs.code},
  );
  @override
  AuthState build() => _actor('college-a');
  void refresh() => state = state.copyWith(isLoading: true);
  void changeCollege(String college) => state = _actor(college);
}

void main() {
  for (final transition in ['none', 'college', 'roundtrip']) {
    final changeScope = transition != 'none';
    testWidgets(
      'TA removal confirmation respects the $transition scope transition',
      (tester) async {
        await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
        final profile = ProfessorProfile(
          id: 'professor',
          name: 'Professor',
          role: 'Professor',
          department: 'Department',
          generalRating: 0,
          curriculumRating: 0,
          email: 'professor@example.invalid',
          officeSymbol: '',
          bio: '',
          teachingAssistants: [
            TeachingAssistant(
              id: 'assignment',
              name: 'Assistant',
              email: 'assistant@example.invalid',
              role: 'Teaching Assistant',
            ),
          ],
        );
        var writes = 0;
        final client = (await tester.runAsync(
          () async => SupabaseClient(
            'http://localhost:56321',
            'test-key',
            authOptions: const AuthClientOptions(autoRefreshToken: false),
            httpClient: MockClient((request) async {
              expect(request.method, 'PATCH');
              expect(request.url.path, endsWith('/teaching_assistants'));
              writes++;
              return http.Response(
                jsonEncode({'id': 'assignment', 'is_active': false}),
                200,
                request: request,
                headers: {'content-type': 'application/json'},
              );
            }),
          ),
        ))!;
        addTearDown(() => tester.runAsync(client.dispose));
        final identity = _Staff();
        await tester.pumpWidget(
          TranslationProvider(
            child: ProviderScope(
              overrides: [
                authControllerProvider.overrideWith(() => identity),
                teachingAssignmentsProvider.overrideWith(
                  (ref, courseId) async => profile.teachingAssistants
                      .where(
                        (ta) => courseId == null || ta.courseId == courseId,
                      )
                      .toList(),
                ),
                professorRepositoryProvider.overrideWithValue(
                  ProfessorRepository(client),
                ),
              ],
              child: MaterialApp(
                home: Consumer(
                  builder: (context, ref, child) {
                    ref.watch(authControllerProvider);
                    return const ManageTasScreen();
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(t.academic.remove));
        await tester.pumpAndSettle();
        expect(find.text(t.academic.confirm_removal), findsOneWidget);
        if (changeScope) {
          identity.changeCollege('college-b');
          if (transition == 'roundtrip') {
            identity.changeCollege('college-a');
          }
          await tester.pump();
        }
        await tester.tap(
          find.widgetWithText(ElevatedButton, t.academic.remove),
        );
        await tester.runAsync(() async {});
        await tester.pumpAndSettle();
        expect(writes, changeScope ? 0 : 1);
        expect(
          find.text(t.academic.removed_successfully),
          changeScope ? findsNothing : findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
  for (final transition in [
    'none',
    'college',
    'roundtrip',
    'refresh',
    'pending',
  ]) {
    testWidgets('TA addition sheet respects the $transition scope transition', (
      tester,
    ) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final profile = ProfessorProfile(
        id: 'professor',
        name: 'Professor',
        role: 'Professor',
        department: 'Department',
        generalRating: 0,
        curriculumRating: 0,
        email: 'professor@example.invalid',
        officeSymbol: '',
        bio: '',
        teachingAssistants: [
          TeachingAssistant(
            id: 'existing-assignment',
            profileId: 'existing-profile',
            courseId: 'course-a',
            name: 'Already assigned assistant',
            email: '',
            role: 'teaching_assistant',
          ),
        ],
      );
      var writes = 0;
      final pendingResponse = transition == 'pending'
          ? Completer<void>()
          : null;
      final client = (await tester.runAsync(
        () async => SupabaseClient(
          'http://localhost:56321',
          'test-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
          httpClient: MockClient((request) async {
            expect(request.method, 'POST');
            expect(
              request.url.path,
              endsWith('/rpc/ensure_course_teaching_assistant'),
            );
            final payload = jsonDecode(request.body) as Map;
            expect(payload, {
              'p_course_id': 'course-a',
              'p_assistant_id': 'new-assistant',
            });
            writes++;
            if (pendingResponse != null) await pendingResponse.future;
            return http.Response(
              '"new-assignment"',
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }),
        ),
      ))!;
      addTearDown(() => tester.runAsync(client.dispose));
      final identity = _Staff();
      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(() => identity),
              teachingAssignmentsProvider.overrideWith(
                (ref, courseId) async => profile.teachingAssistants
                    .where((ta) => courseId == null || ta.courseId == courseId)
                    .toList(),
              ),
              availableTAsProvider.overrideWith(
                (ref) async => [
                  TeachingAssistant(
                    id: 'existing-profile',
                    name: 'Already assigned assistant',
                    email: '',
                    role: 'teaching_assistant',
                  ),
                  TeachingAssistant(
                    id: 'new-assistant',
                    name: 'Available Assistant',
                    email: 'assistant@example.invalid',
                    role: 'teaching_assistant',
                  ),
                ],
              ),
              professorRepositoryProvider.overrideWithValue(
                ProfessorRepository(client),
              ),
            ],
            child: MaterialApp(home: ManageTasScreen(courseId: 'course-a')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(t.roles.names.teaching_assistant), findsOneWidget);
      await tester.tap(find.byTooltip(t.academic.add_new_ta));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Already assigned assistant'),
        ),
        findsNothing,
      );
      expect(find.text('Available Assistant'), findsOneWidget);
      expect(
        tester.getSize(find.byType(BottomSheet)).height,
        lessThan(
          tester.view.physicalSize.height / tester.view.devicePixelRatio / 2,
        ),
      );
      final add = find.widgetWithText(TextButton, t.academic.add);
      final gesture = await tester.startGesture(tester.getCenter(add));
      if (transition != 'none' && pendingResponse == null) {
        if (transition == 'refresh') {
          identity.refresh();
        } else {
          identity.changeCollege('college-b');
          if (transition == 'roundtrip') {
            identity.changeCollege('college-a');
          }
        }
        await tester.pump();
      }
      await gesture.up();
      await tester.runAsync(() async {});
      if (pendingResponse != null) {
        try {
          await tester.pump();
          expect(writes, 1);
          await tester.tap(add);
          await tester.runAsync(() async {});
          expect(writes, 1);
        } finally {
          pendingResponse.complete();
        }
        await tester.runAsync(() async {});
      }
      if (transition == 'refresh') {
        await tester.pump();
      } else {
        await tester.pumpAndSettle();
      }
      if (transition == 'refresh') {
        expect(find.text(t.shared.loading), findsOneWidget);
        expect(writes, 0);
        expect(find.text('Available Assistant'), findsNothing);
        identity.changeCollege('college-a');
        await tester.pumpAndSettle();
        expect(find.text('Available Assistant'), findsOneWidget);
        await tester.tap(find.widgetWithText(TextButton, t.academic.add));
        await tester.runAsync(() async {});
        await tester.pumpAndSettle();
      }
      final shouldWrite =
          transition == 'none' ||
          transition == 'refresh' ||
          transition == 'pending';
      expect(writes, shouldWrite ? 1 : 0);
      expect(find.text('Available Assistant'), findsNothing);
      expect(
        find.text(t.academic.added_successfully),
        shouldWrite ? findsOneWidget : findsNothing,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
