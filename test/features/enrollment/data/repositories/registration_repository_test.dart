import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/enrollment/data/repositories/registration_repository.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

http.Response _response(http.Request request, String body) => http.Response(
  body,
  200,
  request: request,
  headers: {'content-type': 'application/json'},
);

void main() {
  for (final (serverMessage, localizedMessage) in [
    (
      'conflict',
      'This registration period has already started. This action cannot change it.',
    ),
    (
      'course_unavailable',
      'Select an active term and publish the priority tiers before saving the registration period.',
    ),
  ]) {
    test(
      'registration window errors keep their server meaning ($serverMessage)',
      () async {
        await LocaleSettings.setLocale(AppLocale.en);
        final client = SupabaseClient(
          'http://localhost:54321',
          'test-public-key',
          httpClient: MockClient((request) async {
            expect(request.url.path, '/rest/v1/rpc/save_registration_window');
            expect(
              (jsonDecode(request.body) as Map)['p_semester_id'],
              'term-1',
            );
            return http.Response(
              jsonEncode({
                'code': 'P0001',
                'message': serverMessage,
                'details': 'fixture-private',
              }),
              400,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }),
        );
        addTearDown(client.dispose);
        await expectLater(
          RegistrationRepository(client).saveRegistrationWindow(
            semesterId: 'term-1',
            collegeId: 'college-1',
            opensAt: DateTime.utc(2026, 12, 2, 9),
            closesAt: DateTime.utc(2026, 12, 2, 17),
          ),
          throwsA(
            isA<AppException>()
                .having((error) => error.kind, 'kind', AppErrorKind.conflict)
                .having((error) => error.message, 'message', localizedMessage),
          ),
        );
      },
    );
  }

  const rejections = [
    (
      'below_minimum_credits',
      '{"minimum":5,"internal":"synthetic-private-detail"}',
      RegistrationFailure.belowMinimumCredits,
      'Select at least 5 credit hours.',
    ),
    (
      'above_maximum_credits',
      '{"maximum":21}',
      RegistrationFailure.aboveMaximumCredits,
      'Select no more than 21 credit hours.',
    ),
    (
      'below_minimum_credits',
      '{"minimum":"synthetic-private-detail"}',
      RegistrationFailure.belowMinimumCredits,
      'The selected credits are below your minimum.',
    ),
  ];
  for (final (code, details, failure, message) in rejections) {
    test(
      'credit rejection presents only a validated bound ($message)',
      () async {
        await LocaleSettings.setLocale(AppLocale.en);
        final client = SupabaseClient(
          'http://localhost:54321',
          'test-public-key',
          httpClient: MockClient(
            (request) async => http.Response(
              jsonEncode({
                'code': 'P0001',
                'message': code,
                'details': details,
              }),
              400,
              request: request,
              headers: {'content-type': 'application/json'},
            ),
          ),
        );
        addTearDown(client.dispose);

        await expectLater(
          RegistrationRepository(client).confirmStudentRegistration(
            semesterId: 'semester-1',
            groupId: 'group-1',
            sectionId: 'section-1',
            courseIds: ['course-1'],
          ),
          throwsA(
            isA<RegistrationAppException>()
                .having((error) => error.failure, 'failure', failure)
                .having((error) => error.message, 'message', message),
          ),
        );
      },
    );
  }

  const outcomes = {
    'registered': RegistrationConfirmationStatus.registered,
    'pending_payment': RegistrationConfirmationStatus.pendingPayment,
    'paid_pending_registration':
        RegistrationConfirmationStatus.paidPendingRegistration,
    'payment_review': RegistrationConfirmationStatus.paymentReview,
    'hold_expired': RegistrationConfirmationStatus.holdExpired,
  };
  for (final MapEntry(key: status, value: outcome) in outcomes.entries) {
    test('confirmation surfaces the real server outcome $status', () async {
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-public-key',
        httpClient: MockClient((request) async {
          expect(request.url.path, '/rest/v1/rpc/confirm_student_registration');
          return _response(request, jsonEncode({'status': status}));
        }),
      );
      addTearDown(client.dispose);

      final result = await RegistrationRepository(client)
          .confirmStudentRegistration(
            semesterId: 'semester-1',
            groupId: 'group-1',
            sectionId: 'section-1',
            courseIds: ['course-1', 'course-2', 'course-3'],
          );
      expect(result, outcome);
    });
  }

  test('an unknown confirmation outcome is never treated as success', () async {
    final client = SupabaseClient(
      'http://localhost:54321',
      'test-public-key',
      httpClient: MockClient(
        (request) async => _response(request, '{"status":"undocumented"}'),
      ),
    );
    addTearDown(client.dispose);

    await expectLater(
      RegistrationRepository(client).confirmStudentRegistration(
        semesterId: 'semester-1',
        groupId: 'group-1',
        sectionId: 'section-1',
        courseIds: ['course-1'],
      ),
      throwsA(isA<AppException>()),
    );
  });

  for (final (body, statusCode, outcome) in [
    (
      '{"status":"pending_payment"}',
      200,
      RegistrationConfirmationStatus.pendingPayment,
    ),
    ('{"status":"not_submitted"}', 200, null),
    ('{"code":"PGRST202","message":"Function not found"}', 404, null),
  ]) {
    test(
      'reads tuition registration for the authenticated student ($body)',
      () async {
        final client = SupabaseClient(
          'http://localhost:54321',
          'test-public-key',
          httpClient: MockClient((request) async {
            expect(
              request.url.path,
              '/rest/v1/rpc/get_my_tuition_registration',
            );
            expect(jsonDecode(request.body), {'p_semester_id': 'term-1'});
            return http.Response(
              body,
              statusCode,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }),
        );
        addTearDown(client.dispose);

        expect(
          await RegistrationRepository(
            client,
          ).fetchMyTuitionRegistrationStatus('term-1'),
          outcome,
        );
      },
    );
  }

  test(
    'tuition permission denial is never treated as an empty account',
    () async {
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-public-key',
        httpClient: MockClient(
          (request) async => http.Response(
            '{"code":"42501","message":"forbidden"}',
            403,
            request: request,
            headers: {'content-type': 'application/json'},
          ),
        ),
      );
      addTearDown(client.dispose);

      await expectLater(
        RegistrationRepository(
          client,
        ).fetchMyTuitionRegistrationStatus('term-1'),
        throwsA(
          isA<AppException>().having(
            (error) => error.kind,
            'kind',
            AppErrorKind.forbidden,
          ),
        ),
      );
    },
  );

  test('registration lock is read by semester id', () async {
    final requests = <Uri>[];
    final client = SupabaseClient(
      'http://localhost:54321',
      'test-public-key',
      httpClient: MockClient((request) async {
        requests.add(request.url);
        expect(request.url.pathSegments.last, 'student_registrations');
        expect(request.url.queryParameters['student_id'], 'eq.student-1');
        expect(request.url.queryParameters['semester_id'], 'eq.semester-1');
        return _response(
          request,
          jsonEncode([
            {'id': 'registration-1'},
          ]),
        );
      }),
    );
    addTearDown(client.dispose);

    final registered = await RegistrationRepository(client)
        .hasStudentRegistration(
          studentId: 'student-1',
          semesterId: 'semester-1',
          semesterCode: 'DEV-2026-FALL',
        );

    expect(registered, isTrue);
    expect(requests, hasLength(1));
  });

  test(
    'semester code catches legacy registration rows without a matching id',
    () async {
      final requests = <Uri>[];
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-public-key',
        httpClient: MockClient((request) async {
          requests.add(request.url);
          if (request.url.queryParameters.containsKey('semester_id')) {
            return _response(request, '[]');
          }
          expect(request.url.queryParameters['student_id'], 'eq.student-1');
          expect(request.url.queryParameters['semester'], 'eq.DEV-2026-FALL');
          return _response(
            request,
            jsonEncode([
              {'id': 'legacy-registration'},
            ]),
          );
        }),
      );
      addTearDown(client.dispose);

      final registered = await RegistrationRepository(client)
          .hasStudentRegistration(
            studentId: 'student-1',
            semesterId: 'semester-1',
            semesterCode: 'DEV-2026-FALL',
          );

      expect(registered, isTrue);
      expect(requests, hasLength(2));
    },
  );

  test(
    'full-section RPC errors become safe typed registration failures',
    () async {
      await LocaleSettings.setLocale(AppLocale.en);
      addTearDown(() => LocaleSettings.setLocale(AppLocale.en));
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-public-key',
        httpClient: MockClient((request) async {
          expect(request.url.path, '/rest/v1/rpc/confirm_student_registration');
          return http.Response(
            jsonEncode({
              'code': 'P0001',
              'details': '{"section_id":"private-row-id"}',
              'hint': null,
              'message': 'section_full',
            }),
            400,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      addTearDown(client.dispose);

      await expectLater(
        RegistrationRepository(client).confirmStudentRegistration(
          semesterId: 'semester-1',
          groupId: 'group-1',
          sectionId: 'section-1',
          courseIds: ['course-1', 'course-2', 'course-3'],
        ),
        throwsA(
          isA<RegistrationAppException>()
              .having(
                (error) => error.failure,
                'failure',
                RegistrationFailure.sectionFull,
              )
              .having(
                (error) => error.message,
                'safe message',
                'This section has no remaining seats.',
              )
              .having(
                (error) => error.message,
                'does not expose the database detail',
                isNot(contains('private-row-id')),
              ),
        ),
      );

      await LocaleSettings.setLocale(AppLocale.ar);
      await expectLater(
        RegistrationRepository(client).confirmStudentRegistration(
          semesterId: 'semester-1',
          groupId: 'group-1',
          sectionId: 'section-1',
          courseIds: ['course-1', 'course-2', 'course-3'],
        ),
        throwsA(
          isA<RegistrationAppException>()
              .having(
                (error) => error.failure,
                'failure',
                RegistrationFailure.sectionFull,
              )
              .having(
                (error) => error.message,
                'Arabic message',
                isNot('This section has no remaining seats.'),
              )
              .having(
                (error) => error.message,
                'no database details',
                isNot(contains('private-row-id')),
              ),
        ),
      );
    },
  );
}
