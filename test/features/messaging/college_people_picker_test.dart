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
import 'package:horus/features/messaging/presentation/screens/college_people_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

const _peer = 'b8000000-0000-4000-8000-000000000002';
const _conversation = 'b8300000-0000-4000-8000-000000000002';

class _Identity extends AuthController {
  @override
  AuthState build() => _auth('first');
  void change(String id) => state = _auth(id);
}

AuthState _auth(String id) => AuthState(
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
    collegeId: 'college',
    roles: const [UserRole.regularStudent],
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
  ),
  permissionCodes: const {'messaging.access'},
);

class _Backend {
  final searches = <Map<String, dynamic>>[];
  final opens = <Map<String, dynamic>>[];
  bool fail = false;
  Completer<void>? holdOpen;

  Future<http.Response> respond(http.Request request) async {
    final params = jsonDecode(request.body) as Map<String, dynamic>;
    Object result;
    var status = 200;
    if (request.url.path.endsWith('/search_college_message_people')) {
      searches.add(params);
      if (fail) {
        result = {'code': '42501', 'message': 'Denied'};
        status = 403;
      } else {
        final query = params['p_query'] as String;
        result = query == 'Missing'
            ? []
            : [
                for (var i = 0; i < (query.isEmpty ? 30 : 1); i++)
                  {
                    'id': _peer,
                    'full_name': query.isEmpty ? 'Member $i' : 'Bilingual Peer',
                    'full_name_ar': query.isEmpty ? 'عضو $i' : 'طالب تجريبي',
                    'college_id': 'college',
                    'department_id': 'department',
                    'created_at': '2026-01-01T00:00:00Z',
                    'role_codes': ['regular_student'],
                  },
              ];
      }
    } else if (request.url.path.endsWith('/open_college_direct_conversation')) {
      opens.add(params);
      await holdOpen?.future;
      result = _conversation;
    } else {
      throw StateError('Unexpected test endpoint ${request.url.path}');
    }
    return http.Response(
      jsonEncode(result),
      status,
      headers: {'content-type': 'application/json'},
      request: request,
    );
  }
}

Future<void> _flush(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 20)),
  );
  await tester.pumpAndSettle();
}

Future<ProviderContainer> _pump(
  WidgetTester tester,
  _Backend backend, {
  AppLocale locale = AppLocale.en,
  double scale = 1,
  bool dark = false,
  _Identity? identity,
}) async {
  await tester.runAsync(() => LocaleSettings.setLocale(locale));
  final client = (await tester.runAsync(
    () async => SupabaseClient(
      'http://localhost:54321',
      'test-publishable-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient(backend.respond),
    ),
  ))!;
  final container = ProviderContainer(
    overrides: [
      supabaseClientProvider.overrideWithValue(client),
      authControllerProvider.overrideWith(() => identity ?? _Identity()),
    ],
  );
  addTearDown(() async {
    container.dispose();
    await client.dispose();
  });
  await tester.pumpWidget(
    TranslationProvider(
      child: UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
          locale: locale.flutterLocale,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: AppLocaleUtils.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                child: const Text('Compose'),
                onPressed: () async {
                  final id = await showDialog<String>(
                    context: context,
                    builder: (_) => const Dialog(
                      child: SizedBox(
                        height: 700,
                        width: 600,
                        child: CollegePeoplePicker(),
                      ),
                    ),
                  );
                  if (context.mounted && id != null) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(id)));
                  }
                },
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Compose'));
  await _flush(tester);
  return container;
}

void main() {
  testWidgets('repeated recipient activation opens one conversation', (
    tester,
  ) async {
    final backend = _Backend()..holdOpen = Completer<void>();
    await _pump(tester, backend);
    try {
      final recipient = find.byType(ListTile).first;
      await tester.tap(recipient);
      await tester.tap(recipient);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      expect(backend.opens, hasLength(1));
      backend.holdOpen!.complete();
      await _flush(tester);
      expect(find.byType(CollegePeoplePicker), findsNothing);
      expect(find.text('Compose'), findsOneWidget);
      expect(find.text(_conversation), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      if (!backend.holdOpen!.isCompleted) backend.holdOpen!.complete();
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
  for (final (width, locale, scale, dark) in [
    (320.0, AppLocale.ar, 2.0, true),
    (390.0, AppLocale.en, 1.0, false),
    (768.0, AppLocale.ar, 1.0, false),
    (1440.0, AppLocale.en, 1.0, true),
  ]) {
    testWidgets('college search and opening at $width, $locale, scale $scale', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final backend = _Backend();
      await _pump(tester, backend, locale: locale, scale: scale, dark: dark);
      final labels = MaterialLocalizations.of(
        tester.element(find.byType(CollegePeoplePicker)),
      );
      await tester.tap(find.byTooltip(labels.nextPageTooltip));
      await _flush(tester);
      expect(backend.searches.last['p_offset'], 30);
      await tester.enterText(
        find.byType(TextField),
        locale == AppLocale.ar ? 'طالب' : 'Peer',
      );
      await tester.pump(const Duration(milliseconds: 350));
      await _flush(tester);
      expect(backend.searches.last['p_offset'], 0);
      expect(
        find.text(locale == AppLocale.ar ? 'طالب تجريبي' : 'Bilingual Peer'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(ListTile).first);
      await _flush(tester);
      expect(backend.opens.single, {'p_peer_id': _peer});
      expect(find.byType(CollegePeoplePicker), findsNothing);
      expect(find.text(_conversation), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('role filter includes leadership and all canonical job titles', (
    tester,
  ) async {
    final backend = _Backend();
    await _pump(tester, backend);
    final dropdown = find.byType(DropdownButton<UserRole?>);
    final items = tester.widget<DropdownButton<UserRole?>>(dropdown).items!;
    expect(items.map((item) => item.value).toSet(), {null, ...UserRole.values});
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.roles.names.dean).last);
    await _flush(tester);
    expect(backend.searches.last['p_role'], 'dean');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'discovery denial recovers on retry and empty search remains truthful',
    (tester) async {
      final backend = _Backend()..fail = true;
      await _pump(tester, backend);
      expect(find.text(t.shared.error), findsWidgets);
      backend.fail = false;
      await tester.tap(find.text(t.shared.retry));
      await _flush(tester);
      expect(find.text('Member 0'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Missing');
      await tester.pump(const Duration(milliseconds: 350));
      await _flush(tester);
      expect(find.text(t.messaging.people_empty), findsOneWidget);
      expect(backend.opens, isEmpty);
    },
  );

  testWidgets('account switch discards pending conversation result', (
    tester,
  ) async {
    final backend = _Backend()..holdOpen = Completer<void>();
    final identity = _Identity();
    await _pump(tester, backend, identity: identity);
    await tester.tap(find.byType(ListTile).first);
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    expect(backend.opens.length, 1);
    identity.change('second');
    await tester.pump();
    backend.holdOpen!.complete();
    await _flush(tester);
    expect(find.byType(CollegePeoplePicker), findsOneWidget);
    expect(find.text(_conversation), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
