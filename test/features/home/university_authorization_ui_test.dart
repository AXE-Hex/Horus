import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/university/presentation/screens/university_home_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthClientOptions, RealtimeClientOptions, SupabaseClient;

const _userId = '11111111-1111-1111-1111-111111111111';

class _WorkspaceBackend {
  _WorkspaceBackend(this.roleCode, this.operation);
  final String roleCode;
  final RolePermission operation;
  bool grantOperation = true;
  bool denyRead = false;
  Completer<void>? pendingRoles;

  Future<http.Response> respond(http.Request request) async {
    final path = request.url.path;
    if (path.endsWith('/user_roles') && pendingRoles != null) {
      await pendingRoles!.future;
    }
    if (denyRead) {
      return http.Response(
        jsonEncode({'code': '42501', 'message': 'Denied'}),
        403,
        headers: {'content-type': 'application/json'},
        request: request,
      );
    }
    final Object body;
    if (path.endsWith('/profiles')) {
      body = {
        'id': _userId,
        'full_name': 'Workspace Test User',
        'created_at': '2026-01-01T00:00:00Z',
        'updated_at': '2026-01-01T00:00:00Z',
      };
    } else if (path.endsWith('/get_my_profile_private')) {
      body = [
        {
          'email': 'workspace@horus.edu.eg',
          'is_active': true,
          'is_banned': false,
        },
      ];
    } else if (path.endsWith('/user_roles')) {
      body = [
        {
          'role_id': 'workspace-role',
          'expires_at': null,
          'role_definitions': {
            'id': 'workspace-role',
            'code': roleCode,
            'priority': 1,
          },
        },
      ];
    } else if (path.endsWith('/can_access_messaging')) {
      body = false;
    } else if (path.endsWith('/role_permissions')) {
      body = [
        for (final permission in [
          RolePermission.viewProfile,
          RolePermission.viewSchedule,
          if (grantOperation) operation,
        ])
          {
            'role_id': 'workspace-role',
            'permissions': {'id': permission.code, 'code': permission.code},
          },
      ];
    } else {
      throw StateError('Unexpected fixture endpoint: $path');
    }
    return http.Response(
      jsonEncode(body),
      200,
      headers: {'content-type': 'application/json'},
      request: request,
    );
  }
}

Future<void> _recover(SupabaseClient client) async {
  await client.auth.recoverSession(
    jsonEncode({
      'access_token': 'fixture-access-token',
      'refresh_token': 'fixture-refresh-token',
      'token_type': 'bearer',
      'expires_in': 3600,
      'expires_at': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
      'user': {
        'id': _userId,
        'email': 'workspace@horus.edu.eg',
        'aud': 'authenticated',
        'app_metadata': <String, Object>{},
        'user_metadata': <String, Object>{},
        'created_at': '2026-01-01T00:00:00Z',
      },
    }),
  );
}

Future<void> _waitForState(
  WidgetTester tester,
  ProviderContainer container,
  AuthPhase phase,
) async {
  for (var attempt = 0; attempt < 50; attempt++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
    if (container.read(authControllerProvider).phase == phase) return;
  }
  final actual = container.read(authControllerProvider);
  fail('Expected $phase; received ${actual.phase}, ${actual.error}');
}

void _resume(WidgetTester tester) {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
}

void main() {
  for (final (role, operation, route) in [
    ('professor', RolePermission.manageSchedules, '/schedule-builder'),
    ('teaching_assistant', RolePermission.adviseStudents, '/advisor-approval'),
    ('dean', RolePermission.assignAdvisors, '/dean-assignment'),
  ]) {
    testWidgets(
      '$role workspace drops revoked operations before reload completes',
      (tester) async {
        GoogleFonts.config.allowRuntimeFetching = false;
        await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
        final backend = _WorkspaceBackend(role, operation);
        final client = (await tester.runAsync(
          () async => SupabaseClient(
            'http://127.0.0.1:1',
            'fixture-public-key',
            authOptions: const AuthClientOptions(autoRefreshToken: false),
            httpClient: MockClient(backend.respond),
            realtimeClientOptions: RealtimeClientOptions(
              transport: (_, _) =>
                  throw StateError('Synthetic realtime unavailable'),
            ),
          ),
        ))!;
        final container = ProviderContainer(
          overrides: [supabaseClientProvider.overrideWithValue(client)],
        );
        try {
          await tester.runAsync(() async {
            await _recover(client);
            container.read(authControllerProvider);
          });
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: TranslationProvider(
                child: MaterialApp(
                  theme: AppTheme.lightTheme,
                  home: const UniversityHomeScreen(),
                ),
              ),
            ),
          );
          await _waitForState(tester, container, AuthPhase.ready);
          await tester.pumpAndSettle();
          expect(
            canAccessRouteForState(
              route,
              container.read(authControllerProvider),
            ),
            isTrue,
          );
          expect(
            find.byKey(const ValueKey('university-operations')),
            findsOneWidget,
          );
          expect(find.byKey(ValueKey(route)), findsOneWidget);
          await tester.ensureVisible(find.byKey(ValueKey(route)));
          await tester.pumpAndSettle();

          backend.grantOperation = false;
          backend.pendingRoles = Completer<void>();
          await tester.runAsync(() async => _resume(tester));
          await tester.pump();
          expect(
            container.read(authControllerProvider).phase,
            AuthPhase.loadingIdentity,
          );
          expect(
            canAccessRouteForState(
              route,
              container.read(authControllerProvider),
            ),
            isFalse,
          );
          expect(find.byKey(ValueKey(route)), findsNothing);
          expect(
            find.byKey(const ValueKey('university-operations')),
            findsNothing,
          );
          backend.pendingRoles!.complete();
          await _waitForState(tester, container, AuthPhase.ready);
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('university-workspace')),
            findsOneWidget,
          );
          expect(find.byKey(ValueKey(route)), findsNothing);
          expect(
            canAccessRouteForState(
              route,
              container.read(authControllerProvider),
            ),
            isFalse,
          );

          backend.denyRead = true;
          await tester.runAsync(() async => _resume(tester));
          await _waitForState(tester, container, AuthPhase.failed);
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('university-operations')),
            findsNothing,
          );
          expect(find.byKey(ValueKey(route)), findsNothing);
          expect(
            find.text(t.navigation.destination_unavailable),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        } finally {
          if (backend.pendingRoles case final pending?
              when !pending.isCompleted) {
            pending.complete();
          }
          await tester.pumpWidget(const SizedBox.shrink());
          container.dispose();
          await tester.runAsync(client.dispose);
        }
      },
    );
  }
}
