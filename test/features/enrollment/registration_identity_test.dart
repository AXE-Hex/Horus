import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/providers/semester_provider.dart';
import 'package:horus/features/enrollment/data/repositories/registration_repository.dart';
import 'package:horus/features/enrollment/presentation/providers/registration_preview_provider.dart';
import 'package:horus/features/enrollment/presentation/screens/registration_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, User, AuthClientOptions;

AuthState _student(String college) => AuthState(
  user: User(
    id: 'same-student',
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  ),
  profile: ProfileModel(
    id: 'same-student',
    email: 'fixture@example.invalid',
    fullName: 'Fixture Student',
    roles: const [UserRole.student],
    collegeId: college,
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
  ),
  permissionCodes: {RolePermission.enrollCourses.code},
);

class _Identity extends AuthController {
  @override
  AuthState build() => _student('college-a');
  void activate(String college) => state = _student(college);
  void refresh() => state = state.copyWith(isLoading: true);
}

class _RealtimeRegistrationRepository extends RegistrationRepository {
  _RealtimeRegistrationRepository(super.client, this.events);
  final Stream<int> events;

  @override
  Stream<int> watchRegistrationWindowChanges({
    required String userId,
    required String collegeId,
    required String semesterId,
  }) => events;
}

class _RegistrationHarness {
  final identity = _Identity();
  String college = 'college-a';
  String term = 'term';
  var loaded = Completer<void>();
  int courseRequests = 0;
  int statusRequests = 0;
  final windowEvents = StreamController<int>.broadcast();
  List<Map<String, Object>>? scheduledCourses;
  Future<http.Response> Function(http.Request)? statusResponse;
  Future<http.Response> Function(http.Request)? tuitionResponse;
  Completer<http.Response>? blockedCourse;
  final courseStarted = Completer<http.Request>();
  late final SupabaseClient client;

  Future<http.Response> _respond(http.Request request) async {
    final table = request.url.pathSegments.last;
    if (table == 'courses') {
      courseRequests++;
      final blocked = blockedCourse;
      if (blocked != null) {
        blockedCourse = null;
        courseStarted.complete(request);
        return blocked.future;
      }
    }
    if (table == 'get_my_registration_status') {
      statusRequests++;
      if (!loaded.isCompleted) loaded.complete();
      final respond = statusResponse;
      if (respond != null) return respond(request);
    }
    if (table == 'get_my_tuition_registration' && tuitionResponse != null) {
      return tuitionResponse!(request);
    }
    final Object payload = switch (table) {
      'get_my_tuition_registration' => {'status': 'not_submitted'},
      'course_sections' => [
        {'course_id': 'course-$college'},
      ],
      'courses' => scheduledCourses ?? _courses(college),
      'get_my_registration_status' => {
        'semester_id': term,
        'server_now': '2026-01-01T00:00:00Z',
        'status': 'unconfigured',
      },
      _ => <Object>[],
    };
    return response(request, payload);
  }

  List<Map<String, Object>> _courses(String scope) => [
    {
      'id': 'course-$scope',
      'code': scope,
      'name_en': 'PRIVATE $scope',
      'credit_hours': 3,
      'department_id': 'department-$scope',
      'is_active': true,
    },
  ];

  http.Response response(http.Request request, Object payload) => http.Response(
    jsonEncode(payload),
    200,
    request: request,
    headers: {'content-type': 'application/json'},
  );

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    client = (await tester.runAsync(
      () async => SupabaseClient(
        'http://localhost:56321',
        'test-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient(_respond),
      ),
    ))!;
    addTearDown(() => tester.runAsync(client.dispose));
    addTearDown(windowEvents.close);
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(() => identity),
            currentSemesterProvider.overrideWith(
              (ref) async => AcademicSemester(
                id: term,
                code: term.toUpperCase(),
                nameEn: term,
              ),
            ),
            registrationRepositoryProvider.overrideWithValue(
              _RealtimeRegistrationRepository(client, windowEvents.stream),
            ),
          ],
          child: const MaterialApp(home: RegistrationScreen()),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.runAsync(
      () => loaded.future.timeout(const Duration(seconds: 5)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> switchCollege(WidgetTester tester, String next) async {
    loaded = Completer<void>();
    college = next;
    identity.activate(next);
    await tester.pump();
    await settle(tester);
  }

  bool selected(WidgetTester tester) => tester
      .widget<CheckboxListTile>(find.byType(CheckboxListTile).first)
      .value!;
}

void main() {
  testWidgets(
    'a semester change discards the previous registration selection',
    (tester) async {
      final harness = _RegistrationHarness();
      await harness.open(tester);
      await harness.settle(tester);
      await tester.tap(find.byType(CheckboxListTile).first);
      await tester.pumpAndSettle();
      expect(harness.selected(tester), isTrue);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(RegistrationScreen)),
      );
      harness.loaded = Completer<void>();
      harness.term = 'next-term';
      container.invalidate(currentSemesterProvider);
      await tester.pump();
      await harness.settle(tester);
      expect(harness.selected(tester), isFalse);
      expect(harness.courseRequests, 2);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('opening registration requests the initial policy only once', (
    tester,
  ) async {
    final harness = _RegistrationHarness();
    await harness.open(tester);
    await harness.settle(tester);
    expect(find.byType(CheckboxListTile), findsOneWidget);
    expect(harness.statusRequests, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('window events silently revalidate without resetting selection', (
    tester,
  ) async {
    final harness = _RegistrationHarness();
    await harness.open(tester);
    await harness.settle(tester);
    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    final before = harness.statusRequests;
    final coursesBefore = harness.courseRequests;
    harness.windowEvents.add(1);
    harness.windowEvents.add(2);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(harness.selected(tester), isTrue);
    expect(harness.statusRequests, before + 1);
    expect(harness.courseRequests, coursesBefore);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('rapid course selection validates only the final selection', (
    tester,
  ) async {
    final harness = _RegistrationHarness();
    harness.scheduledCourses = [
      ...harness._courses('one'),
      ...harness._courses('two'),
    ];
    await harness.open(tester);
    await harness.settle(tester);
    final before = harness.statusRequests;
    final tiles = find.byType(CheckboxListTile);
    await tester.tap(tiles.first);
    await tester.pump();
    expect(tester.widget<CheckboxListTile>(tiles.first).value, isTrue);
    await tester.tap(tiles.last);
    await tester.pump();
    expect(tester.widget<CheckboxListTile>(tiles.last).value, isTrue);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(harness.statusRequests - before, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final priorityApplies in [false, true]) {
    testWidgets(
      'registration countdown respects server priority policy ($priorityApplies)',
      (tester) async {
        final harness = _RegistrationHarness();
        harness.statusResponse = (request) async => harness.response(request, {
          'semester_id': 'term',
          'server_now': '2026-01-01T00:00:00Z',
          'status': 'priority_not_open',
          'priority_applies': priorityApplies,
          'priority_tier': priorityApplies ? 4 : null,
          'priority_opens_at': '2026-01-01T01:00:00Z',
          'registration_closes_at': '2026-01-02T02:00:00Z',
          'min_credits': 9,
          'max_credits': 18,
        });
        await harness.open(tester);
        await harness.settle(tester);

        expect(
          find.textContaining('Priority registration opens in'),
          priorityApplies ? findsOneWidget : findsNothing,
        );
        expect(
          find.textContaining('Registration opens in'),
          priorityApplies ? findsNothing : findsOneWidget,
        );
        expect(
          find.text(t.ui.registration.priority_tier),
          priorityApplies ? findsOneWidget : findsNothing,
        );
        final context = tester.element(find.text(t.ui.registration.opens));
        for (final utc in [
          DateTime.utc(2026, 1, 1, 1),
          DateTime.utc(2026, 1, 2, 2),
        ]) {
          final local = utc.toLocal();
          expect(
            find.text(
              t.ui.formats.registration_window_date_time(
                date: MaterialLocalizations.of(
                  context,
                ).formatCompactDate(local),
                time: TimeOfDay.fromDateTime(local).format(context),
              ),
            ),
            findsOneWidget,
          );
        }
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets(
    'pending tuition status restores a locked receipt instead of an editor',
    (tester) async {
      final harness = _RegistrationHarness();
      harness.tuitionResponse = (request) async {
        if (!harness.loaded.isCompleted) harness.loaded.complete();
        return harness.response(request, {
          'status': 'pending_payment',
          'invoice_id': 'invoice-fixture',
          'credits': 3,
          'amount': 9000,
          'currency': 'EGP',
          'group_name': 'Group B',
          'section_name': 'B3',
          'courses': [
            {
              'id': 'course-a',
              'code': 'CS101',
              'name_en': 'Saved course',
              'credit_hours': 3,
            },
          ],
        });
      };
      await harness.open(tester);
      await harness.settle(tester);
      expect(
        find.text(t.ui.registration.awaiting_tuition_payment),
        findsWidgets,
      );
      expect(find.text('Saved course'), findsOneWidget);
      expect(find.text('B3'), findsOneWidget);
      expect(find.byType(CheckboxListTile), findsNothing);
      expect(find.text(t.ui.registration.submit_registration), findsNothing);
      expect(find.text(t.ui.registration.review_registration), findsNothing);
      expect(harness.courseRequests, 0);
      expect(harness.statusRequests, 0);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('a late tuition response cannot cross a changed faculty scope', (
    tester,
  ) async {
    final harness = _RegistrationHarness();
    final oldRequest = Completer<http.Request>();
    final previous = Completer<http.Response>();
    harness.tuitionResponse = (request) async {
      if (harness.college == 'college-a') {
        oldRequest.complete(request);
        return previous.future;
      }
      return harness.response(request, {'status': 'not_submitted'});
    };
    await harness.open(tester);
    final captured = (await tester.runAsync(() => oldRequest.future))!;
    await harness.switchCollege(tester, 'college-b');
    expect(find.textContaining('PRIVATE college-b'), findsWidgets);
    await tester.runAsync(() async {
      previous.complete(
        harness.response(captured, {'status': 'pending_payment'}),
      );
      await previous.future;
    });
    await tester.pumpAndSettle();

    expect(find.text(t.ui.registration.awaiting_tuition_payment), findsNothing);
    expect(find.textContaining('PRIVATE college-a'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final verified in [false, true]) {
    testWidgets(
      'registration distinguishes a real zero GPA from its allocation fallback ($verified)',
      (tester) async {
        final harness = _RegistrationHarness()
          ..statusResponse = (request) async => http.Response(
            jsonEncode({
              'semester_id': 'term',
              'server_now': '2026-01-01T00:00:00Z',
              'status': 'priority_not_open',
              'cumulative_gpa': 0,
              'has_official_gpa': verified,
              'priority_tier': 5,
            }),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        await harness.open(tester);
        await harness.settle(tester);

        expect(find.text('0.00'), verified ? findsOneWidget : findsNothing);
        expect(
          find.text(t.ui.registration.pending_publication),
          verified ? findsNothing : findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets('an empty catalog shows no unusable review or preview', (
    tester,
  ) async {
    final harness = _RegistrationHarness()..scheduledCourses = [];
    await harness.open(tester);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await harness.settle(tester);

    expect(
      find.text(t.ui.registration.registration_schedule_is_not_configured),
      findsOneWidget,
    );
    expect(find.text(t.courses.no_courses_available), findsOneWidget);
    expect(find.text(t.ui.registration.review_registration), findsNothing);
    expect(find.text(t.ui.registration.live_timetable_preview), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'scope changes discard registration data and drafts, refresh preserves them',
    (tester) async {
      final harness = _RegistrationHarness();
      await harness.open(tester);
      await harness.settle(tester);
      expect(find.textContaining('PRIVATE college-a'), findsWidgets);
      await tester.tap(find.byType(CheckboxListTile).first);
      await tester.runAsync(() async {});
      await tester.pumpAndSettle();
      expect(harness.selected(tester), isTrue);
      harness.identity.refresh();
      await tester.pump();
      expect(find.textContaining('PRIVATE college-a'), findsNothing);
      expect(find.byType(CheckboxListTile), findsNothing);
      harness.identity.activate(harness.college);
      await tester.pumpAndSettle();
      expect(harness.selected(tester), isTrue);
      expect(harness.courseRequests, 1);
      await harness.switchCollege(tester, 'college-b');
      expect(find.textContaining('PRIVATE college-a'), findsNothing);
      expect(find.textContaining('PRIVATE college-b'), findsWidgets);
      expect(harness.selected(tester), isFalse);
      await tester.tap(find.byType(CheckboxListTile).first);
      await tester.runAsync(() async {});
      await tester.pumpAndSettle();
      // A round trip before the next frame must still invalidate the old draft.
      harness.loaded = Completer<void>();
      harness.identity.activate('college-a');
      harness.identity.activate('college-b');
      await tester.pump();
      await harness.settle(tester);
      expect(harness.selected(tester), isFalse);
      expect(harness.courseRequests, 3);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'late course response cannot repopulate or continue the previous scope',
    (tester) async {
      final harness = _RegistrationHarness();
      final blocked = Completer<http.Response>();
      harness.blockedCourse = blocked;
      await harness.open(tester);
      final oldRequest = (await tester.runAsync(
        () => harness.courseStarted.future,
      ))!;
      await harness.switchCollege(tester, 'college-b');
      expect(find.textContaining('PRIVATE college-b'), findsWidgets);
      final statusRequests = harness.statusRequests;
      await tester.runAsync(() async {
        blocked.complete(
          harness.response(oldRequest, harness._courses('college-a')),
        );
        await blocked.future;
      });
      await tester.pumpAndSettle();
      expect(find.textContaining('PRIVATE college-a'), findsNothing);
      expect(find.textContaining('PRIVATE college-b'), findsWidgets);
      expect(harness.statusRequests, statusRequests);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  for (final failOld in [false, true]) {
    testWidgets(
      'obsolete selection ${failOld ? 'failure' : 'status'} cannot overwrite the current registration preview',
      (tester) async {
        final harness = _RegistrationHarness();
        harness.scheduledCourses = [
          ...harness._courses('one'),
          ...harness._courses('two'),
        ];
        final oldStarted = Completer<void>();
        final oldRelease = Completer<void>();
        final latestReturned = Completer<void>();
        harness.statusResponse = (request) async {
          final ids = (jsonDecode(request.body) as Map)['p_course_ids'] as List;
          if (ids.length == 1) {
            oldStarted.complete();
            await oldRelease.future;
            if (failOld) {
              return http.Response(
                '{"message":"private policy detail","code":"42501"}',
                403,
                request: request,
                headers: {'content-type': 'application/json'},
              );
            }
          }
          if (ids.length == 2) latestReturned.complete();
          return harness.response(request, {
            'semester_id': 'term',
            'server_now': '2026-01-01T00:00:00Z',
            'status': 'unconfigured',
            'cumulative_gpa': ids.length == 1 ? 1.5 : 3.0,
          });
        };
        await harness.open(tester);
        await harness.settle(tester);
        await tester.tap(find.byType(CheckboxListTile).first);
        await tester.pump(RegistrationPreviewController.selectionDebounce);
        await tester.runAsync(() => oldStarted.future);
        await tester.tap(find.byType(CheckboxListTile).last);
        await tester.pump(RegistrationPreviewController.selectionDebounce);
        await tester.runAsync(() => latestReturned.future);
        await tester.pumpAndSettle();
        final currentCredits = find.text(
          t.ui.formats.selected_credits(
            value1: '6',
            value2: '18',
            minimum: '9',
          ),
        );
        expect(currentCredits, findsOneWidget);
        await tester.runAsync(() async {
          oldRelease.complete();
          await Future<void>(() {});
        });
        await tester.pumpAndSettle();
        expect(currentCredits, findsOneWidget);
        expect(find.text(t.resource_errors.forbidden), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
