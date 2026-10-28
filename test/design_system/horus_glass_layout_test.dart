import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/router/routes/home_routes.dart';
import 'package:horus/core/router/routes/onboarding_routes.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_catalog.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_catalog_screens.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/features/colleges/presentation/legacy_college_data.dart';
import 'package:horus/features/colleges/presentation/screens/college_portal_screen.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/navigation/horus_primary_destination.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/providers/course_catalog_provider.dart';
import 'package:horus/features/academic/presentation/screens/courses_screen.dart';
import 'package:horus/features/academic/presentation/screens/grades_screen.dart';
import 'package:horus/features/academic/presentation/providers/student_grades_provider.dart';
import 'package:horus/features/academic/presentation/widgets/horus_schedule_view.dart';
import 'package:horus/features/auth/presentation/screens/login_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/colleges_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/college_details_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/department_detail_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/academic_staff_screen.dart';
import 'package:horus/features/profiles/data/models/directory_profile_model.dart';
import 'package:horus/features/institutional/institutional.dart';
import 'package:horus/features/university/presentation/screens/university_home_screen.dart';
import 'package:horus/shared/layout/horus_app_shell.dart';
import 'package:horus/shared/widgets/horus_glass_surface.dart';
import 'glass_preview_fixtures.dart';
import 'package:horus/features/academic/presentation/providers/course_workspace_provider.dart';
import 'package:horus/features/academic/presentation/screens/course_workspace_screen.dart';

final _previewScheduleMeetings = [
  for (final day in ScheduleDay.values.where(
    (day) => day != ScheduleDay.unknown,
  ))
    StudentScheduleRecord(
      id: 'visual-schedule-${day.name}',
      courseId: 'visual-course-${day.name}',
      day: day,
      startTime: '09:00:00',
      endTime: '10:30:00',
      scheduleType: ScheduleType.lecture,
      professorName: 'Visual fixture instructor',
      room: 'A101',
      course: const CourseScheduleSummary(
        nameEn: 'Visual fixture course',
        nameAr: null,
      ),
    ),
];

Widget _host(Widget screen, {bool dark = false, double scale = 1}) {
  final rootScreen = screen is Banner ? screen.child : screen;
  final router = GoRouter(
    routes: [
      ShellRoute(
        builder: (context, state, child) => RepaintBoundary(
          key: const ValueKey('glass-visual'),
          child: HorusAppShell.primary(
            workspace: child,
            selectedDestination:
                state.uri.path != '/' ||
                    rootScreen is CollegesScreen ||
                    rootScreen is CollegePortalScreen ||
                    rootScreen is CollegeDetailsScreen ||
                    rootScreen is DepartmentDetailScreen ||
                    rootScreen is AcademicStaffScreen
                ? HorusPrimaryDestination.colleges
                : rootScreen is UniversityHomeScreen
                ? HorusPrimaryDestination.university
                : HorusPrimaryDestination.courses,
            onPrimaryDestinationSelected: (_) {},
            navigationLabel: t.navigation.app_navigation,
          ),
        ),
        routes: [
          GoRoute(path: '/', builder: (_, _) => screen),
          ...homeRoutes.whereType<GoRoute>().where(
            (route) => route.path == '/college-portal',
          ),
          ...onboardingRoutes.whereType<GoRoute>().where(
            (route) => [
              '/college-departments',
              '/department-detail',
            ].contains(route.path),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  return TranslationProvider(
    child: ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(GlassPreviewAuth.new),
        studentGradesProvider.overrideWith(
          (ref) async => [
            for (final semester in ['Visual Fall', 'Visual Spring'])
              GradeRecord(
                id: 'visual-grade-$semester',
                studentId: 'visual-user',
                courseId: 'visual-course-$semester',
                semester: semester,
                isPublished: true,
                createdAt: DateTime(2026),
                updatedAt: DateTime(2026),
                gradeLetter: semester == 'Visual Fall' ? 'A' : null,
                gpaPoints: semester == 'Visual Fall' ? 4 : null,
                total: semester == 'Visual Fall' ? 92 : null,
                course: GradeCourseSummary(
                  creditHours: 3,
                  code: semester == 'Visual Fall' ? 'VIS-101' : 'VIS-102',
                  nameEn: 'Visual fixture course $semester',
                  nameAr: 'Visual fixture course $semester',
                ),
              ),
          ],
        ),
        legacyCollegeStatsProvider.overrideWith(
          (ref, collegeId) async => {
            'students': 123,
            'faculty': 8,
            'assistants': 10,
            'research': 4,
          },
        ),
        legacyCollegeStaffProvider.overrideWith(
          (ref, collegeId) async => collegeId == 'visual-college'
              ? [
                  DirectoryProfileModel(
                    id: 'visual-staff',
                    fullName: 'Visual fixture academic staff',
                    roles: const [UserRole.professor],
                    createdAt: DateTime(2026),
                  ),
                ]
              : const [],
        ),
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
      child: MaterialApp.router(
        routerConfig: router,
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
      ),
    ),
  );
}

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

  for (final (width, locale, scale) in [
    (320.0, AppLocale.ar, 2.0),
    (768.0, AppLocale.en, 1.0),
    (1440.0, AppLocale.en, 1.0),
  ]) {
    testWidgets('college portal sections remain functional at $width', (
      tester,
    ) async {
      await tester.runAsync(
        () => LocaleSettings.setLocale(locale, listenToDeviceLocale: false),
      );
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final college = allColleges.first;
      await tester.pumpWidget(
        _host(
          Banner(
            message: 'VISUAL FIXTURE',
            location: BannerLocation.topEnd,
            color: AppColors.navy900,
            textStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 10,
              color: AppColors.white,
            ),
            child: CollegePortalScreen(college: college),
          ),
          dark: true,
          scale: scale,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('123'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _capture(tester, 'college-portal-overview-${width.toInt()}');
      final staff = find.byKey(const ValueKey('college-section-1'));
      await tester.ensureVisible(staff);
      await tester.tap(staff);
      await tester.pumpAndSettle();
      expect(find.text(t.extracted.no_staff_registered_yet), findsOneWidget);
      expect(find.text('123'), findsNothing);
      expect(tester.takeException(), isNull);
      await _capture(tester, 'college-portal-staff-${width.toInt()}');
      final departments = find.byKey(const ValueKey('college-section-2'));
      await tester.ensureVisible(departments);
      await tester.tap(departments);
      await tester.pumpAndSettle();
      expect(find.byType(AcademicDepartmentsScreen), findsOneWidget);
      final catalog = AcademicCatalog.parse(
        File('assets/academic_catalog.json').readAsStringSync(),
      );
      final firstDepartment = catalog
          .departments(college.id)
          .first
          .name(locale == AppLocale.ar);
      expect(find.text(firstDepartment), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _capture(tester, 'college-portal-departments-${width.toInt()}');
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final (width, locale, scale) in [
    (320.0, AppLocale.ar, 2.0),
    (768.0, AppLocale.en, 1.0),
    (1440.0, AppLocale.en, 1.0),
  ]) {
    testWidgets('college and department detail reconstruction at $width', (
      tester,
    ) async {
      await tester.runAsync(
        () => LocaleSettings.setLocale(locale, listenToDeviceLocale: false),
      );
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final college = <String, dynamic>{
        'id': 'visual-college',
        'title': (Translations translations) => 'Visual fixture college',
        'stats': {
          'students': 123,
          'academic_staff': 8,
          'teaching_assistants': 10,
          'published_articles': 4,
        },
      };
      Widget fixture(Widget child) => _host(
        Banner(
          message: 'VISUAL FIXTURE',
          location: BannerLocation.topEnd,
          color: AppColors.navy900,
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 10,
            color: AppColors.white,
          ),
          child: child,
        ),
        dark: true,
        scale: scale,
      );
      await tester.pumpWidget(
        fixture(CollegeDetailsScreen(collegeData: college)),
      );
      await tester.pumpAndSettle();
      expect(find.text('123'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _capture(tester, 'college-detail-overview-${width.toInt()}');
      final staff = find.byKey(const ValueKey('college-detail-section-1'));
      await tester.ensureVisible(staff);
      await tester.tap(staff);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('college-detail-all-staff')),
        findsOneWidget,
      );
      expect(find.text('Visual fixture academic staff'), findsOneWidget);
      expect(find.text('123'), findsNothing);
      expect(tester.takeException(), isNull);
      await _capture(tester, 'college-detail-staff-${width.toInt()}');
      final department = DepartmentModel(
        id: 'visual-department',
        collegeId: 'visual-college',
        nameEn: 'Visual fixture department',
        nameAr: 'Visual fixture department',
        code: 'VISUAL',
        descriptionEn: 'Visual fixture department description.',
        building: 'Visual fixture building',
        floor: 2,
        createdAt: DateTime(2026),
      );
      await tester.pumpWidget(
        fixture(
          DepartmentDetailScreen(
            department: department,
            color: AppColors.gold500,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(department.nameEn), findsOneWidget);
      expect(find.text(department.descriptionEn!), findsOneWidget);
      expect(find.text(department.building!), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _capture(tester, 'department-detail-${width.toInt()}');
      await tester.pumpWidget(
        fixture(AcademicStaffScreen(collegeData: college)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Visual fixture academic staff'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _capture(tester, 'academic-staff-${width.toInt()}');
      await tester.enterText(
        find.byKey(const ValueKey('academic-staff-search')),
        'unmatched-staff',
      );
      await tester.pumpAndSettle();
      expect(find.text(t.academic.no_data), findsOneWidget);
      expect(find.text('Visual fixture academic staff'), findsNothing);
      await tester.enterText(
        find.byKey(const ValueKey('academic-staff-search')),
        '  ACADEMIC STAFF  ',
      );
      await tester.pumpAndSettle();
      expect(find.text('Visual fixture academic staff'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final (width, locale, scale, dark) in [
    (320.0, AppLocale.ar, 2.0, true),
    (390.0, AppLocale.en, 1.0, false),
    (768.0, AppLocale.en, 1.0, true),
    (1440.0, AppLocale.en, 1.0, true),
  ]) {
    testWidgets('academic results preserve semester data at $width', (
      tester,
    ) async {
      await tester.runAsync(
        () => LocaleSettings.setLocale(locale, listenToDeviceLocale: false),
      );
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        _host(
          const Banner(
            message: 'VISUAL FIXTURE',
            location: BannerLocation.topEnd,
            color: AppColors.navy900,
            textStyle: TextStyle(
              fontFamily: 'Inter',
              fontSize: 10,
              color: AppColors.white,
            ),
            child: GradesScreen(),
          ),
          dark: dark,
          scale: scale,
        ),
      );
      await tester.pumpAndSettle();
      final fall = find.text('VIS-101');
      await tester.ensureVisible(fall);
      expect(fall, findsOneWidget);
      expect(find.text('92.0/100'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _capture(tester, 'grades-${width.toInt()}');
      final spring = find.byKey(const ValueKey('grade-semester-Visual Spring'));
      await tester.ensureVisible(spring);
      await tester.tap(spring);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('VIS-102'));
      expect(find.text('VIS-101'), findsNothing);
      expect(find.text('VIS-102'), findsOneWidget);
      expect(find.text('92.0/100'), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.text('—'), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets(
    'academic staff remains scrollable in a short enlarged-text window',
    (tester) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      tester.view.physicalSize = const Size(600, 320);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        _host(
          AcademicStaffScreen(
            collegeData: {
              'id': 'visual-college',
              'title': (Translations strings) => 'Visual fixture college',
            },
          ),
          dark: true,
          scale: 2,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final member = find.text('Visual fixture academic staff');
      await tester.scrollUntilVisible(
        member,
        200,
        scrollable: find
            .descendant(
              of: find.byType(AcademicStaffScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(member.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'weekly schedule displays meetings and opens the correct course',
    (tester) async {
      await tester.runAsync(
        () =>
            LocaleSettings.setLocale(AppLocale.en, listenToDeviceLocale: false),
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
          course: CourseScheduleSummary(
            nameEn: 'Wednesday course',
            nameAr: null,
          ),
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
      final wednesday = find.byKey(const ValueKey('schedule-day-3'));
      expect(
        find.descendant(of: wednesday, matching: find.text('Wednesday course')),
        findsOneWidget,
      );
      expect(find.text('Monday course'), findsOneWidget);
      expect(find.text('Lab C102'), findsOneWidget);
      expect(find.text('Group A'), findsOneWidget);
      await tester.ensureVisible(find.text('Wednesday course'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Wednesday course'));
      expect(opened, 'wed-course');
      expect(tester.takeException(), isNull);
      await _capture(tester, 'schedule-daily');
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final (width, locale, scale) in [
    (320.0, AppLocale.ar, 2.0),
    (768.0, AppLocale.en, 1.0),
    (1366.0, AppLocale.en, 1.0),
  ]) {
    testWidgets('schedule modes fit $width at text scale $scale', (
      tester,
    ) async {
      await tester.runAsync(
        () => LocaleSettings.setLocale(locale, listenToDeviceLocale: false),
      );
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        _host(
          Scaffold(body: HorusScheduleView(meetings: _previewScheduleMeetings)),
          dark: true,
          scale: scale,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CalendarDatePicker), findsNothing);
      expect(find.byKey(const ValueKey('schedule-mode-true')), findsNothing);
      expect(find.byKey(const ValueKey('schedule-mode-false')), findsNothing);
      expect(
        find.byKey(const ValueKey('schedule-week-cards-false')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('schedule-week-cards-true')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ChoiceChip>(
              find.byKey(const ValueKey('schedule-week-cards-true')),
            )
            .selected,
        isTrue,
      );
      expect(tester.takeException(), isNull);
      await _capture(tester, 'schedule-cards-${width.toInt()}');
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final width in [390.0, 1440.0]) {
    testWidgets('weekly schedule keeps all seven days reachable at $width', (
      tester,
    ) async {
      await tester.runAsync(
        () =>
            LocaleSettings.setLocale(AppLocale.en, listenToDeviceLocale: false),
      );
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        _host(
          Scaffold(body: HorusScheduleView(meetings: _previewScheduleMeetings)),
          dark: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CalendarDatePicker), findsNothing);
      for (var day = 1; day <= 7; day++) {
        expect(find.byKey(ValueKey('schedule-day-$day')), findsOneWidget);
      }
      final first = find.byKey(const ValueKey('schedule-day-6'));
      final last = find.byKey(const ValueKey('schedule-day-5'));
      if (width >= 1000) {
        final workspace = tester.getRect(find.byType(HorusScheduleView));
        expect(
          tester.getRect(first).left,
          greaterThanOrEqualTo(workspace.left),
        );
        expect(tester.getRect(last).right, lessThanOrEqualTo(workspace.right));
      } else {
        await tester.ensureVisible(last);
        await tester.pumpAndSettle();
        expect(last.hitTestable(), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
      await _capture(tester, 'schedule-weekly-${width.toInt()}');
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('timetable omits the retired date navigation', (tester) async {
    await tester.runAsync(
      () => LocaleSettings.setLocale(AppLocale.en, listenToDeviceLocale: false),
    );
    await tester.pumpWidget(
      _host(
        Scaffold(body: HorusScheduleView(meetings: _previewScheduleMeetings)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CalendarDatePicker), findsNothing);
    expect(find.byKey(const ValueKey('schedule-mode-true')), findsNothing);
    expect(find.byKey(const ValueKey('schedule-mode-false')), findsNothing);
    expect(find.byTooltip(t.glass_ui.previous_week), findsNothing);
    expect(find.byTooltip(t.glass_ui.next_week), findsNothing);
    expect(find.widgetWithText(TextButton, t.glass_ui.today), findsNothing);
    expect(find.byType(ChoiceChip), findsNWidgets(2));
    expect(tester.takeException(), isNull);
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
