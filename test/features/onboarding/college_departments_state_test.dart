import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/colleges/colleges.dart';
import 'package:horus/features/institutional/institutional.dart';
import 'package:horus/features/onboarding/presentation/screens/college_departments_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, AuthClientOptions;

import '../../core/router/support/deep_link_fixture.dart'
    show FixtureAuth, fixtureAuth, collegeId, departmentId;

void main() {
  for (final failsFirst in [false, true]) {
    testWidgets('department reads survive catalog rebuild; retry=$failsFirst', (
      tester,
    ) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final catalogReady = Completer<AcademicCatalog>();
      var reads = 0;
      var repositoryBuilds = 0;
      final client = (await tester.runAsync(
        () async => SupabaseClient(
          'http://localhost:56321',
          'test-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
          httpClient: MockClient((request) async {
            reads++;
            expect(request.url.path, endsWith('/departments'));
            expect(request.url.queryParameters['college_id'], 'eq.$collegeId');
            final fails = failsFirst && reads == 1;
            return http.Response(
              jsonEncode(
                fails
                    ? {'code': '42501', 'message': 'Private fixture denial'}
                    : [
                        {
                          'id': departmentId,
                          'college_id': collegeId,
                          'name_en': 'Scoped Department',
                          'name_ar': 'قسم تجريبي',
                          'created_at': '2026-01-01T00:00:00Z',
                        },
                      ],
              ),
              fails ? 403 : 200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }),
        ),
      ))!;
      addTearDown(() => tester.runAsync(client.dispose));
      final identity = FixtureAuth(fixtureAuth());
      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            // Exercise manual retry independently of Riverpod's automatic timer.
            retry: (_, _) => null,
            overrides: [
              authControllerProvider.overrideWith(() => identity),
              institutionalRepositoryProvider.overrideWith((ref) {
                repositoryBuilds++;
                return InstitutionalRepository(client);
              }),
              academicCatalogProvider.overrideWith(
                (ref) => catalogReady.future,
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: CollegeDepartmentsScreen(
                college: CollegeModel(
                  id: collegeId,
                  nameEn: 'College fixture',
                  nameAr: 'كلية تجريبية',
                  createdAt: DateTime.utc(2026),
                ),
                color: AppTheme.lightTheme.colorScheme.primary,
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {});
      await tester.pumpAndSettle();
      if (failsFirst) {
        expect(find.text(t.enrollment.error_loading), findsOneWidget);
        expect(find.text('Private fixture denial'), findsNothing);
        await tester.tap(find.text(t.shared.retry));
        await tester.runAsync(() async {});
        await tester.pumpAndSettle();
        expect(
          repositoryBuilds,
          1,
          reason:
              'Retry must not recreate unrelated institutional dependencies',
        );
      }
      expect(find.text('Scoped Department'), findsOneWidget);
      final readsBeforeCatalog = reads;
      catalogReady.complete(const AcademicCatalog(entries: [], sources: {}));
      await tester.runAsync(() async {});
      await tester.pumpAndSettle();
      expect(find.text('Scoped Department'), findsOneWidget);
      expect(
        reads,
        readsBeforeCatalog,
        reason:
            'Presentation catalog readiness must not restart a server query',
      );
      final readsBeforeLogout = reads;
      identity.changeIdentity(AuthState());
      await tester.runAsync(() async {});
      await tester.pumpAndSettle();
      expect(find.text('Scoped Department'), findsNothing);
      expect(
        reads,
        readsBeforeLogout,
        reason: 'Unready identity cannot fetch institutional data',
      );
      expect(tester.takeException(), isNull);
    });
  }
}
