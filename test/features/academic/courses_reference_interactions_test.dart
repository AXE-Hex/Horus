import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/presentation/providers/course_catalog_provider.dart';
import 'package:horus/features/academic/presentation/screens/courses_screen.dart';
import 'package:http/http.dart' as http;
import '../feed/support/feed_test_backend.dart';

class _CourseBackend extends FeedTestBackend {
  @override
  Future<http.Response> respond(http.Request request) async {
    final path = request.url.path;
    if (path.endsWith('/courses') || path.endsWith('/enrollments')) {
      requests.add(request);
      final rows = path.endsWith('/courses')
          ? [
              for (var i = 1; i <= 3; i++)
                {
                  'id': 'fixture-course-$i',
                  'code': 'CS10$i',
                  'name_en': 'Fixture course $i',
                  'credit_hours': i,
                  'department_id': 'fixture-department',
                  'is_active': true,
                },
            ]
          : [
              for (var i = 1; i <= 2; i++)
                {
                  'id': 'fixture-enrollment-$i',
                  'student_id': firstFeedUser,
                  'course_id': 'fixture-course-$i',
                  'status': i == 1 ? 'approved' : 'pending',
                  'semester': 'fixture-term',
                  'enrolled_at': '2026-01-01T00:00:00Z',
                  'created_at': '2026-01-01T00:00:00Z',
                  'updated_at': '2026-01-01T00:00:00Z',
                },
            ];
      return http.Response(
        jsonEncode(rows),
        200,
        headers: {'content-type': 'application/json'},
        request: request,
      );
    }
    final response = await super.respond(request);
    if (!path.endsWith('/role_permissions')) {
      return response;
    }
    final permissions = jsonDecode(response.body) as List;
    permissions.add({
      'role_id': 'student-role',
      'permissions': {'id': 'courses-enroll', 'code': 'courses.enroll'},
    });
    return http.Response(
      jsonEncode(permissions),
      200,
      headers: response.headers,
      request: request,
    );
  }
}

void main() {
  setUpAll(() async {
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    await (FontLoader(
      'Inter',
    )..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))).load();
    await (FontLoader(
      'Cairo',
    )..addFont(rootBundle.load('assets/fonts/Cairo-Regular.ttf'))).load();
  });
  testWidgets(
    'reference course cards preserve enrollment access, navigation and search across tabs',
    (tester) async {
      GoogleFonts.config.allowRuntimeFetching = false;
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final backend = _CourseBackend();
      final client = (await tester.runAsync(
        () async => backend.createClient(),
      ))!;
      final container = (await tester.runAsync(
        () => feedTestContainer(client),
      ))!;
      final router = GoRouter(
        initialLocation: '/courses',
        overridePlatformDefaultLocation: true,
        routes: [
          GoRoute(path: '/courses', builder: (_, _) => const CoursesScreen()),
          GoRoute(
            path: '/courses/:courseId',
            builder: (_, state) =>
                Scaffold(body: Text(state.pathParameters['courseId']!)),
          ),
        ],
      );
      try {
        await tester.runAsync(
          () => container.read(courseCatalogProvider(firstFeedUser).future),
        );
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TranslationProvider(
              child: MaterialApp.router(
                debugShowCheckedModeBanner: false,
                theme: AppTheme.darkTheme,
                routerConfig: router,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('CS101'), findsOneWidget);
        expect(find.text('CS102'), findsOneWidget);
        expect(find.text('CS103'), findsNothing);
        expect(
          find.bySemanticsLabel(
            RegExp(RegExp.escape(t.course_workspace.access_denied)),
          ),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const ValueKey('course-card-fixture-course-2')),
        );
        await tester.pumpAndSettle();
        expect(router.canPop(), isFalse);
        expect(find.byType(CoursesScreen), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey('course-card-fixture-course-1')),
        );
        await tester.pumpAndSettle();
        expect(find.text('fixture-course-1'), findsOneWidget);
        expect(router.canPop(), isTrue);
        router.pop();
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('course-search')),
          'CS103',
        );
        await tester.pumpAndSettle();
        expect(find.text(t.glass_ui.no_search_results), findsOneWidget);
        await tester.tap(find.text(t.courses.available));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .controller
              .text,
          'CS103',
        );
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('course-card-fixture-course-3')),
            matching: find.text('CS103'),
          ),
          findsOneWidget,
        );
        expect(find.text('CS101'), findsNothing);
        await tester.tap(
          find.byKey(const ValueKey('course-card-fixture-course-3')),
        );
        await tester.pumpAndSettle();
        expect(router.canPop(), isFalse);
        expect(find.byType(CoursesScreen), findsOneWidget);
        expect(
          backend.requests.where(
            (r) =>
                r.url.path.endsWith('/courses') ||
                r.url.path.endsWith('/enrollments'),
          ),
          hasLength(2),
        );
        expect(
          backend.requests
              .where(
                (r) =>
                    r.url.path.endsWith('/courses') ||
                    r.url.path.endsWith('/enrollments'),
              )
              .every((r) => r.method == 'GET'),
          isTrue,
        );
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        router.dispose();
        container.dispose();
        await tester.runAsync(client.dispose);
      }
    },
    semanticsEnabled: true,
  );
  for (final (width, locale, scale) in [
    (390.0, AppLocale.en, 1.0),
    (768.0, AppLocale.en, 1.0),
    (1366.0, AppLocale.en, 1.0),
    (320.0, AppLocale.ar, 2.0),
  ]) {
    testWidgets(
      'source-backed fixture course layout at $width / $locale / $scale',
      (tester) async {
        GoogleFonts.config.allowRuntimeFetching = false;
        await tester.runAsync(() => LocaleSettings.setLocale(locale));
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final client = (await tester.runAsync(
          () async => _CourseBackend().createClient(),
        ))!;
        final container = (await tester.runAsync(
          () => feedTestContainer(client),
        ))!;
        try {
          await tester.runAsync(
            () => container.read(courseCatalogProvider(firstFeedUser).future),
          );
          await tester.pumpWidget(
            RepaintBoundary(
              key: const ValueKey('course-reference-frame'),
              child: UncontrolledProviderScope(
                container: container,
                child: TranslationProvider(
                  child: MaterialApp(
                    debugShowCheckedModeBanner: false,
                    theme: width == 320
                        ? AppTheme.lightTheme
                        : AppTheme.darkTheme,
                    builder: (context, child) => MediaQuery(
                      data: MediaQuery.of(
                        context,
                      ).copyWith(textScaler: TextScaler.linear(scale)),
                      child: Directionality(
                        textDirection: locale == AppLocale.ar
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        child: child!,
                      ),
                    ),
                    home: const CoursesScreen(),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.runAsync(
            () => precacheImage(
              const AssetImage('assets/images/HUE1.jpg'),
              tester.element(find.byType(CoursesScreen)),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('CS101'), findsOneWidget);
          expect(find.text('CS102'), findsOneWidget);
          expect(tester.takeException(), isNull);
          const directory = String.fromEnvironment(
            'HORUS_COURSE_VISUAL_OUTPUT',
          );
          if (directory.isNotEmpty) {
            final boundary = tester.renderObject<RenderRepaintBoundary>(
              find.byKey(const ValueKey('course-reference-frame')),
            );
            await tester.runAsync(() async {
              final image = await boundary.toImage();
              try {
                final png = await image.toByteData(
                  format: ui.ImageByteFormat.png,
                );
                final file = File(
                  '$directory/courses-${width.toInt()}-${locale.languageCode}-$scale.png',
                );
                await file.parent.create(recursive: true);
                await file.writeAsBytes(png!.buffer.asUint8List());
              } finally {
                image.dispose();
              }
            });
          }
        } finally {
          await tester.pumpWidget(const SizedBox.shrink());
          container.dispose();
          await tester.runAsync(client.dispose);
        }
      },
    );
  }
}
