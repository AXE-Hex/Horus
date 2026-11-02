import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, AuthClientOptions;
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/data/models/professor_profile_models.dart';
import 'package:horus/features/academic/presentation/screens/professor_profile_screen.dart';
import 'package:horus/features/academic/presentation/widgets/course_file_actions.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import '../../core/router/support/deep_link_fixture.dart'
    show FixtureAuth, fixtureAuth;

final _profile = ProfessorProfile(
  id: '22222222-2222-2222-2222-222222222222',
  name: 'Visual fixture professor with a longer academic name',
  role: 'Visual fixture professor',
  department: 'Visual fixture department',
  generalRating: 0,
  curriculumRating: 0,
  totalRatings: 0,
  email: 'private-professor@example.invalid',
  officeSymbol: 'Visual fixture office',
  bio: 'Visual fixture academic biography.',
  teachingAssistants: [
    TeachingAssistant(
      id: 'assistant',
      name: 'Visual fixture assistant',
      email: 'private-assistant@example.invalid',
      role: 'Teaching assistant',
    ),
  ],
  groups: [
    StudentGroup(
      id: 'group',
      name: 'Visual fixture group',
      description: 'Recorded group description',
      studentCount: 12,
    ),
  ],
  announcements: [
    ProfessorAnnouncement(
      id: 'urgent',
      title: 'Urgent fixture notice',
      content: 'Recorded urgent notice content.',
      date: DateTime(2026, 10, 27),
      isUrgent: true,
    ),
    ProfessorAnnouncement(
      id: 'routine',
      title: 'Routine fixture notice',
      content: 'Recorded routine notice content.',
      date: DateTime(2026, 10, 26),
      isUrgent: false,
    ),
  ],
  sharedFiles: [
    SharedFileRecord(
      id: 'file',
      uploaderId: 'professor',
      title: 'Visual fixture file',
      path: 'private/reference.pdf',
      fileType: SharedFileType.pdf,
      fileSizeBytes: null,
      downloadCount: 0,
      isPublic: false,
      createdAt: DateTime(2026),
      courseId: 'course',
    ),
  ],
  officeHours: [
    OfficeHour(
      id: 'office',
      dayOfWeek: 'Visual fixture day',
      timeRange: '10:00 – 12:00',
      location: 'Visual fixture office with a long location description',
      isWalkIn: true,
    ),
  ],
);
Future<GoRouter> _pump(
  WidgetTester tester, {
  double scale = 1,
  bool dark = true,
  bool messaging = true,
}) async {
  final client = (await tester.runAsync(
    () async => SupabaseClient(
      'http://127.0.0.1:1',
      'fixture-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient(
        (request) async => http.Response(
          'false',
          200,
          request: request,
          headers: {'content-type': 'application/json'},
        ),
      ),
    ),
  ))!;
  addTearDown(client.dispose);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => ProfessorProfileScreen(profile: _profile),
      ),
      GoRoute(
        path: '/professor-chat',
        builder: (_, state) =>
            Scaffold(body: Text((state.extra! as ProfessorProfile).id)),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    TranslationProvider(
      child: ProviderScope(
        overrides: [
          supabaseClientProvider.overrideWithValue(client),
          authControllerProvider.overrideWith(
            () => FixtureAuth(
              fixtureAuth(permissions: messaging ? {'messaging.access'} : {}),
            ),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
          locale: Locale(t.$meta.locale.languageCode),
          supportedLocales: AppLocaleUtils.supportedLocales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: RepaintBoundary(
              key: const ValueKey('professor-capture'),
              child: child!,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

void main() {
  setUpAll(() async {
    for (final (family, asset) in [
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
      (
        'packages/lucide_icons_flutter/Lucide',
        'packages/lucide_icons_flutter/assets/lucide.ttf',
      ),
      ('Cairo', 'assets/fonts/Cairo-Regular.ttf'),
      ('Inter', 'assets/fonts/Inter-Regular.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });
  for (final (width, locale, scale, dark) in [
    (320.0, AppLocale.ar, 2.0, true),
    (390.0, AppLocale.en, 1.0, false),
    (600.0, AppLocale.en, 2.0, true),
    (768.0, AppLocale.en, 1.0, true),
    (1440.0, AppLocale.en, 1.0, true),
  ]) {
    testWidgets('source-backed professor profile fits $width at $scale', (
      tester,
    ) async {
      await tester.runAsync(
        () => LocaleSettings.setLocale(locale, listenToDeviceLocale: false),
      );
      tester.view.physicalSize = Size(width, width == 600 ? 320 : 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await _pump(tester, scale: scale, dark: dark);
      expect(
        tester
            .widget<CircleAvatar>(find.byType(CircleAvatar).first)
            .foregroundImage,
        isNull,
      );
      expect(find.textContaining(t.professor.stats.rating), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Urgent fixture notice'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Urgent fixture notice'), findsOneWidget);
      expect(find.text('Routine fixture notice'), findsOneWidget);
      expect(find.text('private-assistant@example.invalid'), findsNothing);
      expect(find.text('private-professor@example.invalid'), findsNothing);
      expect(find.text(t.professor.join), findsNothing);
      expect(find.text('PDF · —'), findsOneWidget);
      final action = tester.widget<CourseFileActions>(
        find.byType(CourseFileActions),
      );
      expect(action.courseId, 'course');
      expect(action.fileId, 'file');
      expect(tester.takeException(), isNull);
      const output = String.fromEnvironment('HORUS_VISUAL_OUTPUT');
      if (output.isNotEmpty) {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('professor-capture')),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final file = File('$output/professor-${width.toInt()}.png');
          await file.parent.create(recursive: true);
          await file.writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
      await tester.scrollUntilVisible(
        find.text('Visual fixture office with a long location description'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
      final message = find.byKey(const ValueKey('professor-team-message'));
      await tester.ensureVisible(message);
      await tester.pumpAndSettle();
      await tester.tap(message);
      await tester.pumpAndSettle();
      expect(find.text(_profile.id), findsOneWidget);
    });
  }
  testWidgets('message action respects the existing route permission', (
    tester,
  ) async {
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    await _pump(tester, messaging: false);
    expect(find.byKey(const ValueKey('professor-team-message')), findsNothing);
    expect(find.byType(BackButton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
