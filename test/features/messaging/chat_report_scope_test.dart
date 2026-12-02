import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_report_dialog.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, AuthClientOptions, User;

const _userId = '11111111-1111-1111-1111-111111111111';
AuthState _actor({String college = 'first'}) => AuthState(
  user: User(
    id: _userId,
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  ),
  profile: ProfileModel(
    id: _userId,
    email: 'report@example.invalid',
    fullName: 'Reporter',
    collegeId: college,
    roles: const [UserRole.student],
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
  ),
  permissionCodes: {RolePermission.accessMessaging.code},
);

class _ReportAuth extends AuthController {
  @override
  AuthState build() => _actor();
  void change(AuthState actor) => state = actor;
  AuthState get current => state;
}

void main() {
  for (final scenario in [
    'current',
    'currentArabic',
    'rebuild',
    'refresh',
    'college',
    'roundtrip',
    'replyRefresh',
    'replyLoading',
    'denialRefresh',
    'replyCollege',
    'coveredSuccess',
  ]) {
    testWidgets('report draft and completion own $scenario context', (
      tester,
    ) async {
      final compactArabic = scenario == 'currentArabic';
      final locale = compactArabic ? AppLocale.ar : AppLocale.en;
      tester.view.physicalSize = compactArabic
          ? const Size(320, 1000)
          : const Size(800, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(
        () => LocaleSettings.setLocale(locale, listenToDeviceLocale: false),
      );
      final started = Completer<http.Request>();
      final reply = Completer<http.Response>();
      final payloads = <Map<String, dynamic>>[];
      final client = (await tester.runAsync(() async {
        final client = SupabaseClient(
          'http://localhost:54321',
          'test-public-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
          httpClient: MockClient((request) async {
            expect(
              request.url.path,
              endsWith('/rpc/submit_chat_message_report'),
            );
            payloads.add(jsonDecode(request.body) as Map<String, dynamic>);
            if (payloads.length == 1) {
              started.complete(request);
              return reply.future;
            }
            return http.Response(
              jsonEncode('report-id'),
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }),
        );
        await client.auth.setInitialSession(
          jsonEncode({
            'access_token': 'fixture-token',
            'token_type': 'bearer',
            'user': {
              'id': _userId,
              'app_metadata': {},
              'user_metadata': {},
              'aud': 'authenticated',
              'created_at': '2026-01-01T00:00:00Z',
            },
          }),
        );
        return client;
      }))!;
      addTearDown(() => tester.runAsync(client.dispose));
      final auth = _ReportAuth();
      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(() => auth),
              supabaseClientProvider.overrideWithValue(client),
            ],
            child: MaterialApp(
              theme: compactArabic ? AppTheme.darkTheme : AppTheme.lightTheme,
              locale: locale.flutterLocale,
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              supportedLocales: AppLocaleUtils.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(compactArabic ? 2 : 1),
                ),
                child: child!,
              ),
              home: Scaffold(
                body: Builder(
                  builder: (context) => FilledButton(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => ChatReportDialog(
                        message: MessageRecord(
                          id: 'message-id',
                          conversationId: 'conversation-id',
                          senderId: 'sender-id',
                          content: 'Fixture message',
                          status: MessageStatus.sent,
                          isEdited: false,
                          createdAt: DateTime.utc(2026),
                        ),
                      ),
                    ),
                    child: const Text('Open report'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open report'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(t.messaging.reason_spam).last);
      await tester.tap(find.text(t.messaging.reason_spam).last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'Private draft');
      final initial = auth.current;
      if (scenario == 'rebuild') auth.change(_actor());
      if (scenario == 'refresh') {
        auth.change(initial.copyWith(isLoading: true));
        await tester.pump();
        expect(find.byType(TextField), findsNothing);
        auth.change(_actor());
      }
      if (scenario == 'college' || scenario == 'roundtrip') {
        auth.change(_actor(college: 'second'));
        if (scenario == 'roundtrip') auth.change(initial);
      }
      await tester.pumpAndSettle();
      if (scenario == 'college' || scenario == 'roundtrip') {
        expect(find.text(t.messaging.unavailable), findsOneWidget);
        expect(find.byType(TextField), findsNothing);
        expect(payloads, isEmpty);
      } else {
        expect(find.byType(TextField), findsOneWidget);
        if (compactArabic) {
          expect(
            Directionality.of(tester.element(find.byType(TextField))),
            TextDirection.rtl,
          );
        }
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller!.text,
          'Private draft',
        );
        await tester.tap(find.widgetWithText(FilledButton, t.messaging.report));
        await tester.pump();
        final request = (await tester.runAsync(() => started.future))!;
        if (scenario == 'replyRefresh' || scenario == 'denialRefresh') {
          auth.change(_actor());
        }
        if (scenario == 'replyLoading') {
          auth.change(initial.copyWith(isLoading: true));
        }
        if (scenario == 'replyCollege') auth.change(_actor(college: 'second'));
        await tester.pump();
        NavigatorState? coveringNavigator;
        if (scenario == 'coveredSuccess') {
          coveringNavigator = Navigator.of(
            tester.element(find.byType(ChatReportDialog)),
          );
          unawaited(
            coveringNavigator.push<void>(
              MaterialPageRoute(
                builder: (_) => const Scaffold(body: Text('New destination')),
              ),
            ),
          );
          await tester.pumpAndSettle();
        }
        reply.complete(
          http.Response(
            scenario == 'denialRefresh'
                ? jsonEncode({'code': '42501', 'message': 'Fixture denial'})
                : jsonEncode('report-id'),
            scenario == 'denialRefresh' ? 403 : 200,
            request: request,
            headers: {'content-type': 'application/json'},
          ),
        );
        await tester.runAsync(() async {
          await Future<void>.delayed(Duration.zero);
        });
        await tester.pumpAndSettle();
        if (scenario == 'replyCollege') {
          expect(find.text(t.messaging.unavailable), findsOneWidget);
          expect(find.byType(TextField), findsNothing);
        } else {
          if (scenario == 'coveredSuccess') {
            expect(find.text('New destination'), findsOneWidget);
            coveringNavigator!.pop();
            await tester.pumpAndSettle();
            expect(find.text('Open report'), findsOneWidget);
          }
          if (scenario == 'denialRefresh') {
            expect(find.text(t.messaging.action_failed), findsOneWidget);
            await tester.tap(
              find.widgetWithText(FilledButton, t.messaging.report),
            );
            await tester.runAsync(() async {
              await Future<void>.delayed(Duration.zero);
            });
            await tester.pumpAndSettle();
            expect(payloads, hasLength(2));
            expect(
              payloads[1]['p_operation_id'],
              payloads[0]['p_operation_id'],
            );
          }
          expect(find.byType(ChatReportDialog), findsNothing);
        }
        expect(payloads.first['p_reason'], 'spam');
        expect(payloads.first['p_notes'], 'Private draft');
      }
      expect(tester.takeException(), isNull);
    });
  }
}
