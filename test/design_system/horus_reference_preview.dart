import 'package:horus/features/academic/presentation/providers/exam_schedule_provider.dart';
// Isolated visual verification only. Never imported by the production entrypoint.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/navigation/horus_router_shell.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/providers/student_attendance_provider.dart';
import 'package:horus/features/academic/presentation/screens/attendance_reference_screen.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/features/colleges/presentation/legacy_college_data.dart';
import 'package:horus/features/onboarding/presentation/screens/colleges_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/college_details_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/academic_staff_screen.dart';
import 'package:horus/features/profiles/data/models/directory_profile_model.dart';
import 'package:horus/features/academic/presentation/widgets/horus_schedule_view.dart';
import 'package:horus/core/router/routes/home_routes.dart';
import 'package:horus/core/router/routes/onboarding_routes.dart';
import 'package:horus/features/academic/presentation/screens/exam_schedule_screen.dart';
import 'package:horus/features/academic/presentation/screens/grades_screen.dart';
import 'package:horus/features/academic/presentation/screens/subject_results_screen.dart';
import 'package:horus/features/academic/presentation/providers/semester_provider.dart';
import 'package:horus/features/academic/presentation/providers/student_grades_provider.dart';

import 'package:horus/features/feed/domain/models/post_model.dart';
import 'package:horus/features/feed/presentation/providers/feed_provider.dart';
import 'package:horus/features/feed/presentation/screens/feed_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

class ReferencePreviewAuth extends AuthController {
  @override
  AuthState build() => AuthState(
    user: User(
      id: 'reference-fixture',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-10-26T00:00:00Z',
    ),
    profile: ProfileModel(
      id: 'reference-fixture',
      email: 'fixture@example.invalid',
      fullName: 'Preview Student',
      roles: [UserRole.student],
      isActive: true,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: {
      for (final permission in [
        RolePermission.viewProfile,
        RolePermission.accessForums,
        RolePermission.createPost,
        RolePermission.viewNotifications,
        RolePermission.editOwnProfile,
        RolePermission.viewSchedule,
        RolePermission.viewGrades,
        RolePermission.enrollCourses,
      ])
        permission.code,
    },
  );
}

class ReferencePreviewFeed extends FeedNotifier {
  @override
  Future<List<PostModel>> build() async => [
    for (var i = 0; i < 3; i++)
      PostModel(
        id: 'reference-post-$i',
        authorId: 'reference-author-$i',
        authorName: i == 0
            ? 'HORUS · Visual fixture'
            : 'Academic community · Visual fixture',
        content: i == 0
            ? 'Visual verification fixture. Explore university updates and stay connected with your academic community.'
            : 'Visual verification fixture. Share knowledge, discover new opportunities and connect with your peers.',
        mediaUrls: [
          Uri.base
              .resolve(
                'assets/assets/images/${i == 0 ? 'HUE.jpg' : 'HUE1.jpg'}',
              )
              .toString(),
        ],
        type: i == 0 ? PostType.announcement : PostType.image,
        createdAt: DateTime.now().subtract(Duration(hours: i + 1)),
        updatedAt: DateTime.now(),
        likesCount: 0,
        commentsCount: 0,
      ),
  ];
  @override
  bool get hasMore => false;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  final options = Uri.base.queryParameters;
  final locale = options['locale'] == 'ar' ? AppLocale.ar : AppLocale.en;
  await LocaleSettings.setLocale(locale, listenToDeviceLocale: false);
  final router = GoRouter(
    initialLocation: '/feed',
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            HorusRouterShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(path: '/feed', builder: (_, _) => const FeedScreen()),
          GoRoute(
            path: '/colleges-selection',
            builder: (_, _) => const CollegesScreen(),
          ),
          ...homeRoutes.whereType<GoRoute>().where(
            (route) => route.path == '/college-portal',
          ),
          ...onboardingRoutes.whereType<GoRoute>().where(
            (route) => [
              '/college-departments',
              '/department-detail',
            ].contains(route.path),
          ),
          GoRoute(
            path: '/exam-schedule',
            builder: (_, _) => const ExamScheduleScreen(),
          ),
          GoRoute(path: '/grades', builder: (_, _) => const GradesScreen()),
          GoRoute(
            path: '/subject-result',
            builder: (_, _) => const SubjectResultsScreen(),
          ),
          GoRoute(
            path: '/college-details',
            builder: (_, _) => CollegeDetailsScreen(
              collegeData: legacyCollegeVisualData(allColleges.first),
            ),
          ),
          GoRoute(
            path: '/academic-staff',
            builder: (_, _) => AcademicStaffScreen(
              collegeData: legacyCollegeVisualData(allColleges.first),
            ),
          ),
          GoRoute(
            path: '/schedule',
            builder: (context, _) => HorusScheduleView(
              meetings: [
                for (final day in ScheduleDay.values.where(
                  (day) => day != ScheduleDay.unknown,
                ))
                  StudentScheduleRecord(
                    id: 'visual-${day.name}',
                    courseId: 'visual-course',
                    day: day,
                    startTime: '09:00:00',
                    endTime: '10:30:00',
                    scheduleType: ScheduleType.lecture,
                    room: 'Visual fixture room',
                    professorName: 'Visual fixture instructor',
                    course: const CourseScheduleSummary(
                      nameEn: 'Visual fixture course',
                      nameAr: null,
                    ),
                  ),
              ],
            ),
          ),
          GoRoute(
            path: '/attendance',
            builder: (_, _) => const AttendanceReferenceScreen(),
          ),
        ],
      ),
    ],
  );
  runApp(
    TranslationProvider(
      child: ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(ReferencePreviewAuth.new),
          feedProvider.overrideWith(ReferencePreviewFeed.new),
          currentSemesterProvider.overrideWith(
            (ref) async => const AcademicSemester(
              id: 'visual-semester',
              code: 'VISUAL',
              nameEn: 'Visual fixture semester',
            ),
          ),
          examScheduleProvider.overrideWith(
            (ref, semester) async => [
              for (var i = 0; i < 3; i++)
                ExamScheduleRecord(
                  id: 'visual-exam-$i',
                  courseId: 'visual-course-$i',
                  examType: ExamType.finalExam,
                  examDate: DateTime.now().add(Duration(days: 7 + i)),
                  startTime: '09:00:00',
                  endTime: '11:00:00',
                  semester: semester,
                  createdAt: DateTime(2026),
                  courseName: 'Visual fixture exam ${i + 1}',
                  room: 'Visual fixture room',
                ),
            ],
          ),
          studentGradesProvider.overrideWith(
            (ref) async => [
              for (var i = 0; i < 3; i++)
                GradeRecord(
                  id: 'visual-grade-$i',
                  studentId: 'reference-fixture',
                  courseId: 'visual-course-$i',
                  semester: 'Visual fixture semester',
                  isPublished: true,
                  createdAt: DateTime(2026),
                  updatedAt: DateTime(2026),
                  total: i == 0 ? null : 90,
                  gradeLetter: i == 0 ? null : 'A',
                  gpaPoints: i == 0 ? null : 4,
                  course: GradeCourseSummary(
                    creditHours: 3,
                    code: 'VIS-${i + 1}',
                    nameEn: 'Visual fixture course ${i + 1}',
                  ),
                ),
            ],
          ),
          legacyCollegeStaffProvider.overrideWith(
            (ref, id) async => [
              DirectoryProfileModel(
                id: 'visual-staff',
                fullName: 'Visual fixture academic staff',
                roles: const [UserRole.professor],
                createdAt: DateTime(2026),
              ),
            ],
          ),
          legacyCollegeStatsProvider.overrideWith(
            (ref, id) async => {
              'students': 123,
              'faculty': 8,
              'assistants': 10,
              'research': 4,
            },
          ),
          studentAttendanceProvider.overrideWith(
            (ref, query) async => [
              for (var i = 0; i < 12; i++)
                AttendanceRecord(
                  id: 'visual-attendance-$i',
                  studentId: 'reference-fixture',
                  courseId: 'visual-course-${i ~/ 4}',
                  date: DateTime.utc(2026, 10, i + 1),
                  status: i % 4 == 0
                      ? AttendanceStatus.absent
                      : AttendanceStatus.present,
                  createdAt: DateTime.utc(2026, 10, i + 1),
                  course: GradeCourseSummary(
                    creditHours: 3,
                    nameEn: 'Visual fixture course ${i ~/ 4 + 1}',
                    nameAr: 'Visual fixture course ${i ~/ 4 + 1}',
                  ),
                ),
            ],
          ),
        ],
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'HORUS — NON-PRODUCTION VISUAL FIXTURE',
          routerConfig: router,
          theme: AppTheme.lightThemeFor(locale.flutterLocale),
          darkTheme: AppTheme.darkThemeFor(locale.flutterLocale),
          themeMode: options['theme'] == 'light'
              ? ThemeMode.light
              : ThemeMode.dark,
          locale: locale.flutterLocale,
          supportedLocales: AppLocaleUtils.supportedLocales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => Banner(
            message: 'VISUAL FIXTURE',
            location: BannerLocation.topEnd,
            child: child!,
          ),
        ),
      ),
    ),
  );
}
