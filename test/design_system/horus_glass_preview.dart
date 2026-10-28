// Isolated visual fixture entry point. This is never imported by lib/main.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/navigation/horus_primary_destination.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/providers/course_catalog_provider.dart';
import 'package:horus/features/academic/presentation/screens/courses_screen.dart';
import 'package:horus/features/academic/presentation/widgets/horus_schedule_view.dart';
import 'package:horus/features/onboarding/presentation/screens/colleges_screen.dart';
import 'package:horus/shared/layout/horus_app_shell.dart';
import 'package:horus/shared/widgets/horus_glass_surface.dart';
import 'glass_preview_fixtures.dart';
import 'package:horus/features/university/presentation/screens/university_home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  final options = Uri.base.queryParameters;
  final locale = options['locale'] == 'en' ? AppLocale.en : AppLocale.ar;
  await LocaleSettings.setLocale(locale, listenToDeviceLocale: false);
  final screen = switch (options['screen']) {
    'colleges' => const CollegesScreen(),
    'university' => const UniversityHomeScreen(),
    'schedule' => Scaffold(
      appBar: AppBar(title: Text(t.schedule.title)),
      body: const HorusScheduleView(
        meetings: [
          StudentScheduleRecord(
            id: 'visual-schedule',
            courseId: 'software',
            day: ScheduleDay.sunday,
            startTime: '09:00:00',
            endTime: '10:30:00',
            scheduleType: ScheduleType.lecture,
            room: 'B204',
            sectionName: 'Group A',
            course: CourseScheduleSummary(
              nameEn: 'Software Engineering',
              nameAr: 'هندسة البرمجيات',
            ),
          ),
        ],
      ),
    ),
    _ => const CoursesScreen(),
  };
  runApp(
    TranslationProvider(
      child: ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(GlassPreviewAuth.new),
          courseCatalogProvider(
            'visual-user',
          ).overrideWith((ref) async => glassPreviewCatalog),
        ],
        child: MaterialApp(
          title: 'Horus Glass — isolated visual fixture',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightThemeFor(locale.flutterLocale),
          darkTheme: AppTheme.darkThemeFor(locale.flutterLocale),
          themeMode: options['theme'] == 'dark'
              ? ThemeMode.dark
              : ThemeMode.light,
          locale: locale.flutterLocale,
          supportedLocales: AppLocaleUtils.supportedLocales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Banner(
            message: 'VISUAL FIXTURE',
            location: BannerLocation.topStart,
            child: HorusBackdrop(
              child: HorusAppShell.primary(
                workspace: screen,
                selectedDestination: switch (options['screen']) {
                  'colleges' => HorusPrimaryDestination.colleges,
                  'university' ||
                  'schedule' => HorusPrimaryDestination.university,
                  _ => HorusPrimaryDestination.courses,
                },
                onPrimaryDestinationSelected: (_) {},
                navigationLabel: t.navigation.app_navigation,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
