import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;
import 'package:horus/features/academic/presentation/providers/professor_provider.dart';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/data/models/professor_profile_models.dart';
import 'package:horus/features/academic/data/repositories/professor_repository.dart';
import 'package:horus/features/academic/presentation/screens/manage_groups_screen.dart';
import 'package:horus/features/academic/presentation/screens/manage_tas_screen.dart';

class _StaffIdentity extends AuthController {
  @override
  AuthState build() => AuthState(
    user: User(
      id: 'professor',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-01-01T00:00:00Z',
    ),
    profile: ProfileModel(
      id: 'professor',
      email: 'professor@example.invalid',
      fullName: 'Professor',
      roles: const [UserRole.professor],
      collegeId: 'college-fixture',
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: {RolePermission.manageTAs.code},
  );
}

class _LocalProfessorRepository implements ProfessorRepository {
  final added = <Map<String, dynamic>>[];
  final removed = <String>[];
  bool fail = false;

  @override
  Future<void> addTA({
    required String courseId,
    required String assistantId,
  }) async {
    added.add({'course_id': courseId, 'profile_id': assistantId});
    if (fail) throw StateError('fixture add failure');
  }

  @override
  Future<void> removeTA(String id) async {
    removed.add(id);
    if (fail) throw StateError('fixture removal failure');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _capture(WidgetTester tester, String name) async {
  const output = String.fromEnvironment('HORUS_VISUAL_OUTPUT');
  if (output.isEmpty) return;
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('staff-capture')),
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
  GoogleFonts.config.allowRuntimeFetching = false;
  final profile = ProfessorProfile(
    id: 'professor',
    name: 'Professor',
    role: 'professor',
    department: 'Department',
    generalRating: 0,
    curriculumRating: 0,
    email: '',
    officeSymbol: '',
    bio: '',
    groups: [
      StudentGroup(
        id: 'group',
        name: 'Group fixture',
        description: 'Group description',
        studentCount: 12,
      ),
    ],
    teachingAssistants: [
      TeachingAssistant(
        id: 'ta',
        courseId: 'course-fixture',
        name: 'Assistant fixture',
        email: 'ta@example.invalid',
        role: 'Assistant',
      ),
      TeachingAssistant(
        id: 'different-course-assignment',
        profileId: 'candidate',
        courseId: 'another-course',
        name: 'Already assigned elsewhere',
        email: '',
        role: 'teaching_assistant',
      ),
    ],
  );
  final sizes = <(Size, double, bool, bool)>[
    (const Size(320, 800), 2, true, false),
    (const Size(390, 844), 1, false, false),
    (const Size(600, 320), 2, false, false),
    (const Size(768, 1024), 1, false, true),
    (const Size(1440, 900), 1, false, true),
  ];
  for (final (size, scale, rtl, dark) in sizes) {
    testWidgets(
      'staff management interactions at $size scale $scale RTL $rtl',
      (tester) async {
        await tester.runAsync(
          () => LocaleSettings.setLocale(rtl ? AppLocale.ar : AppLocale.en),
        );
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        Widget app(Widget screen) => TranslationProvider(
          child: ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(_StaffIdentity.new),
              professorProfileProvider.overrideWith((ref) async => profile),
              teachingAssignmentsProvider.overrideWith(
                (ref, courseId) async => profile.teachingAssistants
                    .where((ta) => courseId == null || ta.courseId == courseId)
                    .toList(),
              ),
              availableTAsProvider.overrideWith(
                (ref) async => [
                  TeachingAssistant(
                    id: 'candidate',
                    name: 'Candidate fixture',
                    email: 'candidate@example.invalid',
                    role: 'teaching_assistant',
                  ),
                ],
              ),
            ],
            child: RepaintBoundary(
              key: const ValueKey('staff-capture'),
              child: MaterialApp(
                theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
                locale: Locale(rtl ? 'ar' : 'en'),
                supportedLocales: AppLocaleUtils.supportedLocales,
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!,
                ),
                home: Banner(
                  message: 'VISUAL FIXTURE',
                  location: BannerLocation.bottomEnd,
                  child: screen,
                ),
              ),
            ),
          ),
        );
        await tester.pumpWidget(app(ManageGroupsScreen(profile: profile)));
        await tester.pumpAndSettle();
        await _capture(tester, 'groups-${size.width.toInt()}');
        await tester.tap(find.text('Group fixture'));
        await tester.pumpAndSettle();
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(find.text(t.shared.coming_soon), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(
          app(ManageTasScreen(courseId: 'course-fixture')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Assistant fixture'), findsOneWidget);
        await _capture(tester, 'tas-${size.width.toInt()}');
        await tester.tap(find.byTooltip(t.academic.remove));
        await tester.pumpAndSettle();
        expect(find.text(t.academic.confirm_removal), findsOneWidget);
        await tester.tap(find.text(t.academic.cancel));
        await tester.pumpAndSettle();
        expect(find.text('Assistant fixture'), findsOneWidget);
        await tester.tap(find.byTooltip(t.academic.add_new_ta));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Candidate fixture'),
          150,
          scrollable: find.byType(Scrollable).last,
        );
        expect(find.text('Candidate fixture'), findsOneWidget);
        await _capture(tester, 'ta-picker-${size.width.toInt()}');
        expect(tester.takeException(), isNull);
      },
    );
  }
  for (final fail in [false, true]) {
    testWidgets(
      'TA add and removal ${fail ? 'failure' : 'success'} preserve repository calls',
      (tester) async {
        await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
        final repository = _LocalProfessorRepository()..fail = fail;
        final available = TeachingAssistant(
          id: 'candidate',
          name: 'Candidate fixture',
          email: 'candidate@example.invalid',
          role: 'teaching_assistant',
        );
        await tester.pumpWidget(
          TranslationProvider(
            child: ProviderScope(
              overrides: [
                authControllerProvider.overrideWith(_StaffIdentity.new),
                professorRepositoryProvider.overrideWith((ref) => repository),
                teachingAssignmentsProvider.overrideWith(
                  (ref, courseId) async => profile.teachingAssistants
                      .where(
                        (ta) => courseId == null || ta.courseId == courseId,
                      )
                      .toList(),
                ),
                availableTAsProvider.overrideWith((ref) async => [available]),
              ],
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                home: ManageTasScreen(courseId: 'course-fixture'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(t.academic.remove));
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.academic.cancel));
        await tester.pumpAndSettle();
        expect(repository.removed, isEmpty);
        await tester.tap(find.byTooltip(t.academic.remove));
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.academic.remove).last);
        await tester.pumpAndSettle();
        expect(repository.removed, ['ta']);
        if (fail) {
          expect(find.text(t.academic.error), findsOneWidget);
          expect(find.text(t.academic.removed_successfully), findsNothing);
        } else {
          expect(find.text(t.academic.removed_successfully), findsOneWidget);
        }
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(t.academic.add_new_ta));
        await tester.pumpAndSettle();
        expect(find.text('Candidate fixture'), findsOneWidget);
        await tester.tap(find.text(t.academic.add));
        await tester.pumpAndSettle();
        expect(repository.added, [
          {'course_id': 'course-fixture', 'profile_id': 'candidate'},
        ]);
        if (fail) {
          expect(find.text(t.academic.error), findsOneWidget);
          expect(find.text(t.academic.added_successfully), findsNothing);
        } else {
          expect(find.text(t.academic.added_successfully), findsOneWidget);
        }
      },
    );
  }
}
