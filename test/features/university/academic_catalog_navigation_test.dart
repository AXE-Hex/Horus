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
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/route_arguments.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/core/router/routes/home_routes.dart';
import 'package:horus/core/router/routes/onboarding_routes.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_artwork.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_catalog.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_catalog_screens.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_catalog_widgets.dart';
import 'package:horus/features/colleges/presentation/legacy_college_data.dart';
import 'package:horus/features/colleges/presentation/screens/college_portal_screen.dart';
import '../../core/router/support/deep_link_fixture.dart'
    show FixtureAuth, fixtureAuth;

final _catalog = AcademicCatalog.parse(
  File('assets/academic_catalog.json').readAsStringSync(),
);
Future<GoRouter> _pump(
  WidgetTester tester,
  String location, {
  double scale = 1,
  bool dark = true,
  AuthState? identity,
  Future<AcademicCatalog> Function()? load,
}) async {
  final auth =
      identity ?? fixtureAuth(permissions: {RolePermission.viewProfile.code});
  final router = GoRouter(
    initialLocation: location,
    redirect: (_, state) => redirectForAuthState(state.matchedLocation, auth),
    routes: [
      ...homeRoutes,
      ...onboardingRoutes,
      GoRoute(
        path: '/login',
        builder: (_, _) => const Scaffold(body: Text('Sign in destination')),
      ),
      GoRoute(
        path: '/more',
        builder: (_, _) => const Scaffold(body: Text('Account destination')),
      ),
      GoRoute(
        path: '/feed',
        builder: (_, _) => const Scaffold(body: Text('Feed destination')),
      ),
    ],
  );
  await tester.pumpWidget(
    TranslationProvider(
      child: ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(() => FixtureAuth(auth)),
          if (load != null)
            academicCatalogProvider.overrideWith((ref) => load()),
          legacyCollegeStatsProvider.overrideWith((ref, id) async => const {}),
          legacyCollegeStaffProvider.overrideWith((ref, id) async => const []),
        ],
        child: MaterialApp.router(
          theme: dark
              ? AppTheme.darkThemeFor(Locale(t.$meta.locale.languageCode))
              : AppTheme.lightThemeFor(Locale(t.$meta.locale.languageCode)),
          locale: Locale(t.$meta.locale.languageCode),
          supportedLocales: AppLocaleUtils.supportedLocales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: RepaintBoundary(
              key: const ValueKey('catalog-capture'),
              child: Banner(
                message: 'LOCAL CATALOG',
                location: BannerLocation.topEnd,
                color: AppColors.navy900,
                textStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 10,
                  color: AppColors.white,
                ),
                child: child!,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    router.dispose();
  });
  return router;
}

Future<void> _capture(WidgetTester tester, String name) async {
  const output = String.fromEnvironment('HORUS_VISUAL_OUTPUT');
  if (output.isEmpty) return;
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('catalog-capture')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('$output/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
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
  setUp(() async {
    await LocaleSettings.setLocale(AppLocale.en, listenToDeviceLocale: false);
  });

  testWidgets(
    'each of the eleven faculties restores its own page without extra data',
    (tester) async {
      final router = await _pump(
        tester,
        academicFacultyLocation(allColleges.first.id),
      );
      for (final college in allColleges) {
        router.go(academicFacultyLocation(college.id));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<CollegePortalScreen>(find.byType(CollegePortalScreen))
              .college
              .id,
          college.id,
        );
        expect(find.text(college.nameEn), findsOneWidget);
        expect(find.byType(AcademicArtwork), findsWidgets);
        if (college.id == 'nursing') {
          expect(
            find.text(t.academic_catalog.notes.nursing_unknown),
            findsOneWidget,
          );
        }
        expect(tester.takeException(), isNull, reason: college.id);
      }
    },
  );
  testWidgets(
    'all eleven directory entries open the correct faculty after bilingual search',
    (tester) async {
      final router = await _pump(tester, '/colleges-selection');
      for (final college in allColleges) {
        for (final name in [college.nameEn, college.nameAr]) {
          router.go('/colleges-selection');
          await tester.pumpAndSettle();
          await tester.enterText(
            find.byKey(const ValueKey('college-search')),
            name,
          );
          await tester.pumpAndSettle();
          final row = find.byKey(ValueKey('college-${college.id}'));
          await tester.ensureVisible(row);
          await tester.pumpAndSettle();
          expect(row.hitTestable(), findsOneWidget);
          await tester.tap(row);
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<CollegePortalScreen>(find.byType(CollegePortalScreen))
                .college
                .id,
            college.id,
          );
          expect(tester.takeException(), isNull);
        }
      }
    },
  );

  testWidgets(
    'every documented department and offering has a valid scoped deep link',
    (tester) async {
      final router = await _pump(
        tester,
        academicEntryLocation(_catalog.entries.first),
      );
      for (final entry in _catalog.entries) {
        router.go(academicEntryLocation(entry));
        await tester.pumpAndSettle();
        expect(
          find.byType(
            entry.kind == AcademicEntryKind.department
                ? AcademicDepartmentDetailScreen
                : AcademicProgramDetailScreen,
          ),
          findsOneWidget,
          reason: entry.id,
        );
        expect(find.text(entry.nameEn), findsWidgets, reason: entry.id);
        expect(tester.takeException(), isNull, reason: entry.id);
      }
    },
  );
  testWidgets(
    'department programs and back fallback preserve the true academic parent',
    (tester) async {
      await _pump(
        tester,
        academicEntryLocation(
          _catalog.entry('ai-intelligence', facultyId: 'ai')!,
        ),
      );
      final programs = find.byKey(const ValueKey('department-programs'));
      await tester.scrollUntilVisible(
        programs,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(programs.hitTestable(), findsOneWidget);
      await tester.tap(programs);
      await tester.pumpAndSettle();
      expect(find.byType(AcademicProgramsScreen), findsOneWidget);
      expect(
        find.byKey(const ValueKey('academic-ai-robotics')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('academic-ai-security')), findsNothing);
      final robotics = find.byKey(const ValueKey('academic-ai-robotics'));
      await tester.ensureVisible(robotics);
      await tester.pumpAndSettle();
      expect(robotics.hitTestable(), findsOneWidget);
      await tester.tap(robotics);
      await tester.pumpAndSettle();
      expect(find.byType(AcademicProgramDetailScreen), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(AcademicProgramsScreen), findsOneWidget);
    },
  );
  testWidgets('invalid and cross-faculty catalog query IDs recover safely', (
    tester,
  ) async {
    final router = await _pump(
      tester,
      '/college-portal?collegeKey=medicine&programKey=ai-security',
    );
    for (final path in [
      '/college-portal?collegeKey=medicine&programKey=ai-security',
      '/department-detail?collegeKey=ai&catalogId=medicine-anatomy',
      '/college-portal?collegeKey=ai&view=programs&departmentKey=medicine-anatomy',
    ]) {
      router.go(path);
      await tester.pumpAndSettle();
      expect(find.byType(RouteArgumentRecoveryScreen), findsOneWidget);
      expect(find.byType(AcademicProgramDetailScreen), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });
  testWidgets('catalog pages retain existing route authorization', (
    tester,
  ) async {
    await _pump(
      tester,
      '/college-portal?collegeKey=ai&programKey=ai-security',
      identity: fixtureAuth(permissions: {RolePermission.editOwnProfile.code}),
    );
    expect(find.text('Account destination'), findsOneWidget);
    expect(find.byType(AcademicProgramDetailScreen), findsNothing);
  });
  testWidgets(
    'direct scoped program directory backs to its validated department',
    (tester) async {
      await _pump(
        tester,
        academicProgramsLocation('ai', departmentId: 'ai-intelligence'),
      );
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(AcademicDepartmentDetailScreen), findsOneWidget);
      expect(
        tester
            .widget<AcademicDepartmentDetailScreen>(
              find.byType(AcademicDepartmentDetailScreen),
            )
            .entry
            .id,
        'ai-intelligence',
      );
    },
  );
  testWidgets(
    'catalog errors keep navigation and retry without exposing internal details',
    (tester) async {
      var calls = 0;
      await _pump(
        tester,
        academicEntryLocation(_catalog.entries.first),
        load: () async {
          calls++;
          if (calls == 1) throw StateError('private fixture failure');
          return _catalog;
        },
      );
      expect(find.text(t.academic.error), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);
      expect(find.textContaining('private fixture'), findsNothing);
      await tester.tap(find.text(t.shared.retry));
      await tester.pumpAndSettle();
      expect(find.byType(AcademicDepartmentDetailScreen), findsOneWidget);
      expect(calls, 2);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('signed-out catalog deep link redirects before loading data', (
    tester,
  ) async {
    var calls = 0;
    await _pump(
      tester,
      academicProgramsLocation('ai'),
      identity: const AuthState(),
      load: () async {
        calls++;
        return _catalog;
      },
    );
    expect(find.text('Sign in destination'), findsOneWidget);
    expect(calls, 0);
  });
  testWidgets(
    'department rows support keyboard activation and labeled touch targets',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await _pump(tester, academicDepartmentsLocation('ai'));
        expect(tester.takeException(), isNull);
        final label = tester.element(find.text('Basic Sciences'));
        for (var i = 0; i < 10 && !Focus.of(label).hasFocus; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
        }
        expect(Focus.of(label).hasFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.byType(AcademicDepartmentDetailScreen), findsOneWidget);
        expect(
          tester
              .widget<AcademicDepartmentDetailScreen>(
                find.byType(AcademicDepartmentDetailScreen),
              )
              .entry
              .id,
          'ai-basic',
        );
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets('department artwork opens a larger preview and closes in place', (
    tester,
  ) async {
    final entry = _catalog.entry('ai-intelligence', facultyId: 'ai')!;
    await _pump(tester, academicEntryLocation(entry));
    final artwork = find.descendant(
      of: find.byType(AcademicCatalogHero),
      matching: find.byType(AcademicArtwork),
    );
    await tester.tap(artwork);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    final preview = tester.getSize(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.byType(AcademicArtwork),
      ),
    );
    expect(preview.width, greaterThan(tester.getSize(artwork.first).width));
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(find.byType(AcademicDepartmentDetailScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final (width, columns) in [(390.0, 1), (768.0, 2), (1440.0, 4)]) {
    testWidgets('department cards use $columns columns at width $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await _pump(tester, academicDepartmentsLocation('medicine'));
      final entries = _catalog.departments('medicine');
      final first = tester.getRect(
        find.byKey(ValueKey('academic-${entries[0].id}')),
      );
      for (var index = 1; index < columns; index++) {
        final next = tester.getRect(
          find.byKey(ValueKey('academic-${entries[index].id}')),
        );
        expect(next.top, first.top);
        expect(next.left, greaterThan(first.left));
      }
      final nextRow = tester.getRect(
        find.byKey(ValueKey('academic-${entries[columns].id}')),
      );
      expect(nextRow.top, greaterThan(first.bottom));
      expect(nextRow.left, first.left);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (width, locale, scale, dark) in [
    (320.0, AppLocale.ar, 2.0, true),
    (390.0, AppLocale.en, 1.0, false),
    (600.0, AppLocale.en, 2.0, true),
    (768.0, AppLocale.en, 1.0, true),
    (1440.0, AppLocale.en, 1.0, true),
  ]) {
    testWidgets('catalog search and complete hierarchy fit $width at $scale', (
      tester,
    ) async {
      await tester.runAsync(
        () => LocaleSettings.setLocale(locale, listenToDeviceLocale: false),
      );
      tester.view.physicalSize = Size(width, width == 600 ? 320 : 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final router = await _pump(
        tester,
        academicDepartmentsLocation('ai'),
        scale: scale,
        dark: dark,
      );
      await _capture(tester, 'departments-${width.toInt()}');
      final search = find.byKey(const ValueKey('academic-catalog-search'));
      for (final query in [
        'Artificial Intelligence',
        _catalog.entry('ai-intelligence', facultyId: 'ai')!.nameAr,
      ]) {
        await tester.enterText(search, query);
        await tester.pumpAndSettle();
        expect(find.byType(AcademicEntryRow), findsOneWidget);
        expect(
          find.byKey(const ValueKey('academic-ai-intelligence')),
          findsOneWidget,
        );
      }
      await tester.enterText(search, 'no-match');
      await tester.pumpAndSettle();
      expect(find.text(t.academic_catalog.no_results), findsOneWidget);
      router.go(academicProgramsLocation('health'));
      await tester.pumpAndSettle();
      expect(find.byType(AcademicProgramsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _capture(tester, 'programs-${width.toInt()}');
      router.go(
        academicEntryLocation(_catalog.entry('ai-security', facultyId: 'ai')!),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AcademicProgramDetailScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _capture(tester, 'program-detail-${width.toInt()}');
      router.go(
        academicEntryLocation(
          _catalog.entry('ai-intelligence', facultyId: 'ai')!,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _capture(tester, 'department-detail-${width.toInt()}');
      router.go(academicFacultyLocation('nursing'));
      await tester.pumpAndSettle();
      final heroArtwork = find
          .byWidgetPredicate(
            (widget) => widget is AcademicArtwork && widget.caption,
          )
          .first;
      final illustration = find
          .descendant(of: heroArtwork, matching: find.byType(AspectRatio))
          .first;
      final caption = find.descendant(
        of: heroArtwork,
        matching: find.text(t.academic_catalog.placeholder),
      );
      expect(
        tester.getRect(caption).top,
        greaterThanOrEqualTo(tester.getRect(illustration).bottom),
      );
      final nursingNote = find.text(t.academic_catalog.notes.nursing_unknown);
      await tester.scrollUntilVisible(
        nursingNote,
        200,
        scrollable: find
            .descendant(
              of: find.byType(CollegePortalScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();

      expect(
        find.text(t.academic_catalog.notes.nursing_unknown),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await _capture(tester, 'nursing-${width.toInt()}');
      for (final label in [
        t.academic_catalog.departments,
        t.academic_catalog.programs,
      ]) {
        final summary = find.ancestor(
          of: find.text(label),
          matching: find.byType(ListTile),
        );
        await tester.scrollUntilVisible(
          summary,
          120,
          scrollable: find
              .descendant(
                of: find.byType(CollegePortalScreen),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(
          find.descendant(
            of: summary,
            matching: find.text(t.academic_catalog.unconfirmed),
          ),
          findsOneWidget,
        );
      }

      for (final college in allColleges) {
        router.go(academicFacultyLocation(college.id));
        await tester.pumpAndSettle();
        expect(find.text(facultyName(college)), findsOneWidget);
        expect(
          tester.takeException(),
          isNull,
          reason: '${college.id}: $width, $scale',
        );
        await _capture(tester, 'faculty-${college.id}-${width.toInt()}');
      }
    });
  }
}
