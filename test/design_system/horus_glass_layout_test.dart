import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/navigation/horus_primary_destination.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/providers/course_catalog_provider.dart';
import 'package:horus/features/academic/presentation/screens/courses_screen.dart';
import 'package:horus/features/academic/presentation/widgets/horus_schedule_view.dart';
import 'package:horus/features/auth/presentation/screens/login_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/colleges_screen.dart';
import 'package:horus/features/university/presentation/screens/university_home_screen.dart';
import 'package:horus/shared/layout/horus_app_shell.dart';
import 'package:horus/shared/widgets/horus_glass_surface.dart';
import 'glass_preview_fixtures.dart';
import 'package:horus/features/academic/presentation/providers/course_workspace_provider.dart';
import 'package:horus/features/academic/presentation/screens/course_workspace_screen.dart';

Widget _host(Widget screen, {bool dark = false, double scale = 1}) =>
    TranslationProvider(
      child: ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(GlassPreviewAuth.new),
          courseWorkspaceCourseProvider.overrideWith(
            (ref, courseId) async => glassPreviewCatalog.courses.first,
          ),
          courseWorkspaceScheduleProvider.overrideWith(
            (ref, courseId) async => const [],
          ),
          courseCatalogProvider(
            'visual-user',
          ).overrideWith((ref) async => glassPreviewCatalog),
        ],
        child: MaterialApp(
          theme: AppTheme.lightThemeFor(Locale(t.$meta.locale.languageCode)),
          darkTheme: AppTheme.darkThemeFor(Locale(t.$meta.locale.languageCode)),
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          locale: Locale(t.$meta.locale.languageCode),
          supportedLocales: AppLocaleUtils.supportedLocales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: HorusBackdrop(child: child!),
          ),
          home: RepaintBoundary(
            key: const ValueKey('glass-visual'),
            child: HorusAppShell.primary(
              workspace: screen,
              selectedDestination:
                  screen is UniversityHomeScreen || screen is CollegesScreen
                  ? HorusPrimaryDestination.university
                  : HorusPrimaryDestination.courses,
              onPrimaryDestinationSelected: (_) {},
              navigationLabel: t.navigation.app_navigation,
            ),
          ),
        ),
      ),
    );

Future<void> _capture(WidgetTester tester, String name) async {
  const directory = String.fromEnvironment('HORUS_VISUAL_OUTPUT');
  if (directory.isEmpty) return;
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('glass-visual')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('$directory/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  setUpAll(() async {
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    await (FontLoader('packages/lucide_icons_flutter/Lucide')..addFont(
          rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'),
        ))
        .load();
    await (FontLoader('Cairo')
          ..addFont(rootBundle.load('assets/fonts/Cairo-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Cairo-Bold.ttf')))
        .load();
    await (FontLoader(
      'Inter',
    )..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))).load();
  });

  for (final (width, dark, locale, scale) in [
    (390.0, false, AppLocale.ar, 1.0),
    (430.0, true, AppLocale.ar, 1.0),
    (768.0, true, AppLocale.en, 1.0),
    (1024.0, false, AppLocale.ar, 1.0),
    (1366.0, false, AppLocale.en, 1.0),
    (1920.0, true, AppLocale.en, 1.0),
    (2560.0, false, AppLocale.ar, 1.0),
    (3440.0, true, AppLocale.en, 1.0),
    (1366.0, true, AppLocale.ar, 1.4),
    (320.0, false, AppLocale.ar, 2.0),
  ]) {
    testWidgets(
      'course and college glass layouts fit $width px, $locale, scale $scale',
      (tester) async {
        await tester.runAsync(
          () => LocaleSettings.setLocale(locale, listenToDeviceLocale: false),
        );
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          _host(const CoursesScreen(), dark: dark, scale: scale),
        );
        await tester.pumpAndSettle();
        expect(find.text('CS301'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await _capture(tester, 'courses-${width.toInt()}');
        await tester.pumpWidget(
          _host(const CollegesScreen(), dark: dark, scale: scale),
        );
        await tester.pumpAndSettle();
        expect(find.byType(CollegesScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
        await _capture(tester, 'colleges-${width.toInt()}');
        await tester.pumpWidget(
          _host(const UniversityHomeScreen(), dark: dark, scale: scale),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('university-workspace')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await _capture(tester, 'university-${width.toInt()}');
        await tester.pumpWidget(
          _host(
            const CourseWorkspaceScreen(courseId: 'software'),
            dark: dark,
            scale: scale,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text(
            'CS301 · ${locale == AppLocale.ar ? 'هندسة البرمجيات وتصميم النظم' : 'Software Engineering'}',
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await _capture(tester, 'workspace-${width.toInt()}');
      },
    );
  }

  testWidgets(
    'course search filters names and codes and recovers from no results',
    (tester) async {
      await tester.runAsync(
        () =>
            LocaleSettings.setLocale(AppLocale.en, listenToDeviceLocale: false),
      );
      await tester.pumpWidget(_host(const CoursesScreen()));
      await tester.pumpAndSettle();
      final search = find.byKey(const ValueKey('course-search')).first;
      await tester.enterText(search, 'cs305');
      await tester.pumpAndSettle();
      expect(find.text('CS301'), findsNothing);
      expect(find.text('CS305'), findsOneWidget);
      await tester.enterText(search, 'no matching course');
      await tester.pumpAndSettle();
      expect(find.text(t.glass_ui.no_search_results), findsOneWidget);
      await tester.enterText(search, '');
      await tester.pumpAndSettle();
      expect(find.text('CS301'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('daily schedule filters meetings and opens the correct course', (
    tester,
  ) async {
    await tester.runAsync(
      () => LocaleSettings.setLocale(AppLocale.en, listenToDeviceLocale: false),
    );
    String? opened;
    final meetings = [
      const StudentScheduleRecord(
        id: 'monday',
        courseId: 'mon-course',
        day: ScheduleDay.monday,
        startTime: '09:00:00',
        endTime: '10:30:00',
        scheduleType: ScheduleType.lecture,
        course: CourseScheduleSummary(nameEn: 'Monday course', nameAr: null),
      ),
      const StudentScheduleRecord(
        id: 'wednesday',
        courseId: 'wed-course',
        day: ScheduleDay.wednesday,
        startTime: '11:00:00',
        endTime: '12:30:00',
        scheduleType: ScheduleType.lab,
        room: 'Lab C102',
        sectionName: 'Group A',
        course: CourseScheduleSummary(nameEn: 'Wednesday course', nameAr: null),
      ),
    ];
    await tester.pumpWidget(
      _host(
        Scaffold(
          body: HorusScheduleView(
            meetings: meetings,
            onOpenCourse: (course) => opened = course,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final wednesday = find.byType(ChoiceChip).at(4);
    await tester.ensureVisible(wednesday);
    await tester.tap(wednesday);
    await tester.pumpAndSettle();
    expect(find.text('Wednesday course'), findsOneWidget);
    expect(find.text('Monday course'), findsNothing);
    expect(find.text('Lab C102'), findsOneWidget);
    expect(find.text('Group A'), findsOneWidget);
    await tester.tap(find.text('Wednesday course'));
    expect(opened, 'wed-course');
    expect(tester.takeException(), isNull);
    await _capture(tester, 'schedule-daily');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'glass chrome removes backdrop filters when effects are disabled',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: HorusVisualEffects(
            enabled: false,
            child: HorusBackdrop(
              child: const HorusGlassSurface(
                frosted: true,
                child: Text('Accessible surface'),
              ),
            ),
          ),
        ),
      );
      expect(find.byType(BackdropFilter), findsNothing);
      expect(find.text('Accessible surface'), findsOneWidget);
    },
  );

  testWidgets('new sign-in surface remains usable in Arabic and dark mode', (
    tester,
  ) async {
    await tester.runAsync(
      () => LocaleSettings.setLocale(AppLocale.ar, listenToDeviceLocale: false),
    );
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_host(const LoginScreen(), dark: true));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(tester.takeException(), isNull);
    await _capture(tester, 'login-dark');
  });
}
