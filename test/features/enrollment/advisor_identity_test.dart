import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:horus/features/enrollment/data/repositories/advisor_repository.dart';
import 'package:horus/features/enrollment/presentation/providers/advisor_provider.dart';
import 'package:horus/features/enrollment/presentation/screens/advisor_approval_screen.dart';
import 'package:horus/shared/widgets/app_button.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, AuthClientOptions, User;

import '../../support/supabase_session.dart';

AuthState _identity(String id) => AuthState(
  user: User(
    id: id,
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  ),
  profile: ProfileModel(
    id: id,
    email: '$id@example.invalid',
    fullName: id,
    roles: const [UserRole.academicAdvisor],
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
  ),
  permissionCodes: const {'students.advise', 'profiles.read'},
);

class _Auth extends AuthController {
  @override
  AuthState build() => _identity('first');
  void change(AuthState identity) => state = identity;
}

SupabaseClient _client(Future<http.Response> Function(http.Request) handler) {
  final client = SupabaseClient(
    'http://localhost:54321',
    'test-key',
    authOptions: const AuthClientOptions(autoRefreshToken: false),
    httpClient: MockClient(handler),
  );
  addTearDown(client.dispose);
  return client;
}

http.Response _response(http.Request request, Object rows) => http.Response(
  jsonEncode(rows),
  200,
  request: request,
  headers: {'content-type': 'application/json'},
);

class _ReviewRepository implements AdvisorRepository {
  final completion = Completer<void>();
  final decisions = <({String requestId, String? notes})>[];
  RegistrationStatus status = RegistrationStatus.pending;

  @override
  Future<List<RegistrationRequest>> getAdvisorRequests({
    String? statusFilter,
  }) async => [
    RegistrationRequest.fromJson({
      'id': 'review-request',
      'student_id': 'student',
      'status': status.name,
      if (status != RegistrationStatus.pending)
        'reviewed_at': '2026-11-23T08:00:00Z',
      'semester': 'Test term with a long label',
      'submitted_at': '2026-01-01T00:00:00Z',
      'student': {'id': 'student', 'full_name': 'Synthetic advisee'},
    }),
  ];

  @override
  Future<void> approveRequest(String requestId, {String? notes}) =>
      _recordDecision(requestId, notes, RegistrationStatus.approved);

  @override
  Future<void> rejectRequest(String requestId, {String? notes}) =>
      _recordDecision(requestId, notes, RegistrationStatus.rejected);

  Future<void> _recordDecision(
    String requestId,
    String? notes,
    RegistrationStatus outcome,
  ) async {
    decisions.add((requestId: requestId, notes: notes));
    await completion.future;
    status = outcome;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'review requires a returned row and filters by actor and pending state',
    () async {
      var represented = true;
      final client = _client((request) async {
        expect(request.method, 'PATCH');
        expect(request.url.queryParameters, {
          'id': 'eq.request',
          'advisor_id': 'eq.first',
          'status': 'eq.pending',
          'select': 'id',
        });
        expect(request.headers['prefer'], contains('return=representation'));
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['status'], represented ? 'approved' : 'rejected');
        expect(body['advisor_notes'], represented ? 'Reviewed' : null);
        return _response(
          request,
          represented
              ? [
                  {'id': 'request'},
                ]
              : [],
        );
      });
      await restoreTestSession(client, 'first');
      final repository = AdvisorRepository(client);
      await repository.approveRequest('request', notes: 'Reviewed');
      represented = false;
      await expectLater(
        repository.rejectRequest('request'),
        throwsA(
          isA<AppException>().having(
            (error) => error.kind,
            'kind',
            AppErrorKind.conflict,
          ),
        ),
      );
    },
  );

  for (final (accepted, approveRequest) in [
    (true, true),
    (false, true),
    (true, false),
  ]) {
    testWidgets(
      'review locks both decisions and displays outcome $accepted / approve $approveRequest',
      (tester) async {
        final repository = _ReviewRepository();
        await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
        tester.view.physicalSize = const Size(320, 760);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(_Auth.new),
              advisorRepositoryProvider.overrideWithValue(repository),
            ],
            child: TranslationProvider(
              child: MaterialApp(
                home: const AdvisorApprovalScreen(),
                builder: (_, child) => MediaQuery(
                  data: MediaQueryData.fromView(
                    tester.view,
                  ).copyWith(textScaler: const TextScaler.linear(2)),
                  child: child!,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Synthetic advisee'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), '  Checked   ');
        final decision = find.widgetWithText(
          AppButton,
          approveRequest ? t.enrollment.approve : t.enrollment.reject,
        );
        await tester.ensureVisible(decision);
        await tester.pumpAndSettle();
        await tester.tap(decision);
        await tester.pump();
        expect(repository.decisions, [
          (requestId: 'review-request', notes: 'Checked'),
        ]);
        final decisions = tester.widgetList<AppButton>(find.byType(AppButton));
        expect(decisions, hasLength(2));
        expect(decisions.every((button) => button.onPressed == null), isTrue);
        expect(decisions.where((button) => button.isLoading), hasLength(1));
        if (accepted) {
          repository.completion.complete();
        } else {
          repository.completion.completeError(
            MappedAppException(
              kind: AppErrorKind.forbidden,
              code: 'DB-DENIED',
              message: t['resource_errors.forbidden'],
              cause: 'Private backend detail',
            ),
          );
        }
        await tester.pumpAndSettle();

        final snackbar = find.byType(SnackBar);
        expect(
          find.descendant(
            of: snackbar,
            matching: find.text(
              accepted
                  ? (approveRequest
                        ? t.enrollment.approved_1
                        : t.enrollment.request_rejected)
                  : t['resource_errors.forbidden'],
            ),
          ),
          findsOneWidget,
        );
        expect(find.text('Private backend detail'), findsNothing);
        expect(
          find.byType(TextField),
          accepted ? findsNothing : findsOneWidget,
        );
        if (accepted && find.textContaining('Reviewed on').evaluate().isEmpty) {
          await tester.ensureVisible(find.text('Synthetic advisee'));
          await tester.tap(find.text('Synthetic advisee'));
          await tester.pumpAndSettle();
        }
        expect(
          find.textContaining('Reviewed on'),
          accepted ? findsOneWidget : findsNothing,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  test(
    'adviser count reloads on identity change and clears on logout',
    () async {
      final client = _client(
        (request) async => _response(
          request,
          request.url.queryParameters['advisor_id'] == 'eq.first'
              ? [
                  {'id': 'one'},
                ]
              : [
                  {'id': 'two'},
                  {'id': 'three'},
                ],
        ),
      );
      await restoreTestSession(client, 'first');
      final auth = _Auth();
      final container = ProviderContainer(
        overrides: [
          supabaseClientProvider.overrideWithValue(client),
          authControllerProvider.overrideWith(() => auth),
        ],
      );
      addTearDown(container.dispose);
      container.read(authControllerProvider);
      final listener = container.listen(pendingRequestCountProvider, (_, _) {});
      addTearDown(listener.close);
      expect(await container.read(pendingRequestCountProvider.future), 1);
      await restoreTestSession(client, 'second');
      auth.change(_identity('second'));
      expect(await container.read(pendingRequestCountProvider.future), 2);
      auth.change(AuthState());
      expect(await container.read(pendingRequestCountProvider.future), 0);
    },
  );

  test(
    'adviser backend failure stays an error rather than a zero count',
    () async {
      final client = _client(
        (request) async => http.Response(
          '{"message":"forbidden","code":"42501"}',
          403,
          request: request,
          headers: {'content-type': 'application/json'},
        ),
      );
      await restoreTestSession(client, 'first');
      await expectLater(
        AdvisorRepository(client).getPendingRequestCount(),
        throwsA(
          isA<AppException>().having(
            (e) => e.kind,
            'kind',
            AppErrorKind.forbidden,
          ),
        ),
      );
    },
  );

  test('late refresh never restores another adviser requests', () async {
    final pending = Completer<http.Response>();
    http.Request? waiting;
    var firstReads = 0;
    final client = _client((request) async {
      final first = request.url.queryParameters['advisor_id'] == 'eq.first';
      if (first && ++firstReads == 2) {
        waiting = request;
        return pending.future;
      }
      return _response(request, [
        {
          'id': first ? 'first-request' : 'second-request',
          'student_id': 'student',
          'semester': 'test',
          'submitted_at': '2026-01-01T00:00:00Z',
        },
      ]);
    });
    await restoreTestSession(client, 'first');
    final auth = _Auth();
    final container = ProviderContainer(
      overrides: [
        supabaseClientProvider.overrideWithValue(client),
        authControllerProvider.overrideWith(() => auth),
      ],
    );
    addTearDown(container.dispose);
    container.read(authControllerProvider);
    final listener = container.listen(advisorRequestsProvider, (_, _) {});
    addTearDown(listener.close);
    expect(
      (await container.read(advisorRequestsProvider.future)).single.id,
      'first-request',
    );
    final refresh = container.read(advisorRequestsProvider.notifier).refresh();
    await Future<void>.delayed(Duration.zero);
    await restoreTestSession(client, 'second');
    auth.change(_identity('second'));
    await container.pump();
    expect(waiting, isNotNull);
    pending.complete(
      _response(waiting!, [
        {
          'id': 'stale-request',
          'student_id': 'student',
          'semester': 'test',
          'submitted_at': '2026-01-01T00:00:00Z',
        },
      ]),
    );
    await refresh;
    expect(
      (await container.read(advisorRequestsProvider.future)).single.id,
      'second-request',
    );
  });
}
