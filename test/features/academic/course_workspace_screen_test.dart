import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';
import 'package:horus/features/academic/presentation/providers/student_attendance_provider.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
// ignore: depend_on_referenced_packages
import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:horus/features/academic/presentation/providers/staff_attendance_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/data/repositories/course_material_audience_repository.dart';
import 'package:horus/features/academic/domain/course_material_audience.dart';
import 'package:horus/features/academic/presentation/providers/course_workspace_provider.dart';
import 'package:horus/features/academic/data/repositories/staff_attendance_repository.dart';
import 'package:horus/features/academic/presentation/screens/course_workspace_screen.dart';
import 'package:horus/features/academic/presentation/widgets/course_draft_folders_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/course_draft_upload_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/course_material_audience_folders.dart';
import 'package:horus/features/academic/presentation/widgets/course_material_folder_form.dart';
import 'package:horus/features/academic/presentation/providers/course_catalog_provider.dart';
import 'package:horus/features/academic/presentation/screens/courses_screen.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:horus/features/messaging/presentation/providers/conversation_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show User, SupabaseClient, AuthClientOptions;

class _FixtureMaterials implements CourseMaterialAudienceRepository {
  _FixtureMaterials({
    required this.hasFolders,
    this.writable = false,
    this.additionalHandoutFolders = const [],
  });

  final bool writable;
  final List<CourseMaterialFolder> additionalHandoutFolders;
  bool legacyAwaitingAudience = false;
  CourseMaterialAudience? legacyAudience;
  final created =
      <
        ({
          String? parent,
          String name,
          CourseMaterialAudience? audience,
          String? subject,
        })
      >[];

  @override
  Future<List<CourseMaterialVersion>> listVersions({
    required String courseId,
    required String folderId,
    required String fileId,
    required int offset,
  }) async {
    expect(writable, isTrue);
    expect(
      (courseId, folderId, fileId, offset),
      ('course-123', 'week-1', 'note-1', 0),
    );
    return [
      (
        id: 'prior-1',
        title: 'Previous handout',
        replacedAt: DateTime.utc(2026, 11, 30),
      ),
    ];
  }

  @override
  Future<bool> canAssignLegacyAudience({
    required String courseId,
    required String folderId,
  }) async => writable && legacyAwaitingAudience && folderId == 'handouts';

  @override
  Future<void> assignLegacyAudience({
    required String courseId,
    required String folderId,
    required CourseMaterialAudience audience,
    String? subjectId,
  }) async {
    expect(folderId, 'handouts');
    expect(subjectId, 'student-1');
    expect(legacyAwaitingAudience, isTrue);
    legacyAudience = audience;
    legacyAwaitingAudience = false;
  }

  @override
  Future<bool> canCreate({required String courseId, String? parentId}) async {
    expect(courseId, 'course-123');
    return writable && !(legacyAwaitingAudience && parentId == 'handouts');
  }

  @override
  Future<List<CourseMaterialAudienceChoice>> listChoices({
    required String courseId,
    required CourseMaterialAudience audience,
    required String search,
    required int offset,
  }) async {
    expect(courseId, 'course-123');
    expect(audience, CourseMaterialAudience.student);
    expect(offset, 0);
    lastRecipientSearch = search;
    if (search == 'Second') {
      return const [(id: 'student-2', label: 'Second Student')];
    }
    if (search.isNotEmpty) return const [];
    return const [(id: 'student-1', label: 'Enrolled Student')];
  }

  @override
  Future<String> createFolder({
    required String courseId,
    required String? parentId,
    required String name,
    CourseMaterialAudience? audience,
    String? subjectId,
  }) async {
    expect(courseId, 'course-123');
    expect(writable, isTrue);
    created.add((
      parent: parentId,
      name: name,
      audience: audience,
      subject: subjectId,
    ));
    return 'created-${created.length}';
  }

  bool multipleStudentsSupported = true;

  @override
  Future<bool> canCreateForStudents({required String courseId}) async {
    expect(courseId, 'course-123');
    return writable && multipleStudentsSupported;
  }

  ({String name, List<String> ids})? createdStudentSet;

  @override
  Future<String> createFolderForStudents({
    required String courseId,
    required String name,
    required List<String> studentIds,
  }) async {
    expect(courseId, 'course-123');
    expect(writable, isTrue);
    createdStudentSet = (name: name, ids: List.unmodifiable(studentIds));
    return 'selected-students-root';
  }

  final bool hasFolders;
  String title = 'Reading notes';
  int? byteCount;
  DateTime? readyAt;
  ({String query, CourseMaterialSort sort, CourseMaterialKind kind})?
  lastFileSearch;
  bool archived = false;
  bool rootArchived = false;
  bool removed = false;
  String placement = 'week-1';
  String weekOneName = 'Week one';
  AcademicDraftFileCopy? copy;
  bool folderPathAllowed = true;
  String? lastRecipientSearch;
  final openedFolderPaths = <String>[];

  bool fileDetailsAllowed = true;
  Future<CourseMaterialFileDetails?>? pendingDetails;
  int fileDetailsRequests = 0;

  @override
  Future<CourseMaterialFileDetails?> getFileDetails({
    required String courseId,
    required String folderId,
    required String fileId,
  }) async {
    expect((courseId, folderId, fileId), ('course-123', 'week-1', 'note-1'));
    fileDetailsRequests++;
    if (!fileDetailsAllowed) return null;
    if (pendingDetails case final pending?) return pending;
    return (
      title: 'Verified details fixture',
      mime: 'text/plain',
      byteCount: 2048,
      availableAt: DateTime.utc(2026, 11, 22, 8),
      modifiedAt: DateTime.utc(2026, 11, 24, 9),
      audience: CourseMaterialAudience.student,
    );
  }

  @override
  Future<List<CourseMaterialFolder>> getFolderPath({
    required String courseId,
    required String folderId,
  }) async {
    expect(courseId, 'course-123');
    openedFolderPaths.add(folderId);
    if (!folderPathAllowed || rootArchived || !hasFolders) return const [];
    const root = (id: 'handouts', name: 'Handouts');
    return switch (folderId) {
      'handouts' => [root],
      'week-1' => [root, (id: 'week-1', name: weekOneName)],
      'week-2' => [root, (id: 'week-2', name: 'Week two')],
      _ => [
        for (final extra in additionalHandoutFolders)
          if (extra.id == folderId) ...[root, extra],
        for (final (index, entry) in created.indexed)
          if ('created-${index + 1}' == folderId &&
              entry.parent == 'handouts') ...[
            root,
            (id: folderId, name: entry.name),
          ],
      ],
    };
  }

  @override
  Future<List<CourseMaterialFolder>> listFolders({
    required String courseId,
    required String? parentId,
    required int offset,
    String query = '',
    CourseMaterialSort sort = CourseMaterialSort.title,
  }) async {
    expect(courseId, 'course-123');
    expect(offset, 0);
    if (!hasFolders) return const [];
    final baseline = switch (parentId) {
      null =>
        rootArchived
            ? const <CourseMaterialFolder>[]
            : const [(id: 'handouts', name: 'Handouts')],
      'handouts' => [
        (id: 'week-1', name: weekOneName),
        (id: 'week-2', name: 'Week two'),
        ...additionalHandoutFolders,
      ],
      _ => const <CourseMaterialFolder>[],
    };
    return [
      ...baseline,
      if (parentId == null)
        if (createdStudentSet case final set?)
          (id: 'selected-students-root', name: set.name),
      for (final (i, item) in created.indexed)
        if (item.parent == parentId) (id: 'created-${i + 1}', name: item.name),
    ];
  }

  @override
  Future<List<CourseMaterialFile>> listFiles({
    required String courseId,
    required String folderId,
    required int offset,
    String query = '',
    CourseMaterialSort sort = CourseMaterialSort.recent,
    CourseMaterialKind kind = CourseMaterialKind.all,
  }) async {
    expect(courseId, 'course-123');
    expect(offset, 0);
    lastFileSearch = (query: query, sort: sort, kind: kind);
    if (kind == CourseMaterialKind.image) return const [];
    return [
      if (folderId == placement && !archived && !removed)
        (
          id: 'note-1',
          title: title,
          mime: 'text/plain',
          byteCount: byteCount,
          readyAt: readyAt,
        ),
      if (copy case final saved? when saved.destinationId == folderId)
        (
          id: saved.copyId,
          title: title,
          mime: 'text/plain',
          byteCount: byteCount,
          readyAt: readyAt,
        ),
    ];
  }
}

class _BatchFileSelector extends FileSelectorPlatform {
  _BatchFileSelector(this.files);

  final List<XFile> files;

  @override
  Future<List<XFile>> openFiles({
    List<XTypeGroup>? acceptedTypeGroups,
    String? initialDirectory,
    String? confirmButtonText,
  }) async => files;
}

class _BatchMaterialRepository extends _FixtureFileRepository {
  _BatchMaterialRepository(super.materials);

  final uploads = <AcademicDraftFileUpload>[];
  Future<void> Function(AcademicDraftFileUpload upload)? onUpload;

  @override
  Future<void> uploadFile(AcademicDraftFileUpload upload) async {
    uploads.add(upload);
    await onUpload?.call(upload);
  }
}

XFile _syntheticFile(String name) => XFile.fromData(
  Uint8List.fromList(utf8.encode('Sample course data')),
  path: name,
  name: name,
);

void _installBatchSelector(List<String> names) {
  final previous = FileSelectorPlatform.instance;
  FileSelectorPlatform.instance = _BatchFileSelector(
    names.map(_syntheticFile).toList(),
  );
  addTearDown(() => FileSelectorPlatform.instance = previous);
}

Future<void> _selectBatch(WidgetTester tester) async {
  await tester.tap(find.byTooltip(t.academic.upload_files));
  await tester.pumpAndSettle();
  await tester.tap(find.text(t.course_workspace.material_batch_upload));
  await tester.pumpAndSettle();
  await tester.tap(find.text(t.course_workspace.material_batch_choose));
  await tester.pumpAndSettle();
}

class _FixtureFileRepository implements AcademicDraftFolderRepository {
  _FixtureFileRepository(this.materials);

  final _FixtureMaterials materials;
  int renameCount = 0;

  @override
  Future<void> renameFolder({
    required String courseId,
    required AcademicDraftFolder folder,
    required String newName,
  }) async {
    expect(courseId, 'course-123');
    expect(folder, (id: 'week-1', name: 'Week one'));
    materials.weekOneName = newName;
  }

  @override
  Future<void> renameFile({
    required String courseId,
    required String folderId,
    required AcademicDraftFile file,
    required String newTitle,
  }) async {
    expect(courseId, 'course-123');
    expect(folderId, 'week-1');
    expect(file.id, 'note-1');
    expect(file.title, 'Reading notes');
    renameCount++;
    materials.title = newTitle;
  }

  @override
  Future<void> setFilesArchived({
    required String courseId,
    required String folderId,
    required List<String> ids,
    required bool archived,
  }) async {
    expect(courseId, 'course-123');
    expect(folderId, 'week-1');
    expect(ids, ['note-1']);
    materials.archived = archived;
  }

  @override
  Future<List<AcademicDraftFile>> listFiles({
    required String courseId,
    required String folderId,
    required int offset,
    bool archived = false,
    String query = '',
    AcademicDraftSort sort = AcademicDraftSort.recent,
  }) async {
    expect(courseId, 'course-123');
    expect(folderId, 'week-1');
    expect(offset, 0);
    expect(archived, isTrue);
    return materials.archived
        ? [(id: 'note-1', title: materials.title, mime: 'text/plain')]
        : [];
  }

  @override
  Future<List<AcademicDraftFolder>> list({
    required String courseId,
    required String? parentId,
    required int offset,
    bool archived = false,
    String query = '',
    AcademicDraftSort sort = AcademicDraftSort.title,
  }) async {
    expect(courseId, 'course-123');
    if (archived) {
      return parentId == null && materials.rootArchived
          ? const [(id: 'handouts', name: 'Handouts')]
          : const [];
    }
    expect(
      parentId,
      isNotNull,
      reason: 'the chooser cannot open the course root',
    );
    return parentId == 'handouts'
        ? const [
            (id: 'week-1', name: 'Week one'),
            (id: 'week-2', name: 'Week two'),
          ]
        : const [];
  }

  @override
  Future<void> moveFile({
    required String courseId,
    required String fileId,
    required String expectedFolderId,
    required String destinationId,
  }) async {
    expect(courseId, 'course-123');
    expect(fileId, 'note-1');
    expect(expectedFolderId, 'week-1');
    materials.placement = destinationId;
  }

  @override
  Future<void> copyFile(AcademicDraftFileCopy copy) async {
    expect(copy.courseId, 'course-123');
    expect(copy.fileId, 'note-1');
    expect(copy.sourceFolderId, 'week-2');
    materials.copy = copy;
  }

  @override
  Future<void> setFoldersArchived({
    required String courseId,
    required String? parentId,
    required List<String> ids,
    required bool archived,
  }) async {
    expect(courseId, 'course-123');
    expect(parentId, isNull);
    expect(ids, ['handouts']);
    materials.rootArchived = archived;
  }

  @override
  Future<void> deleteMaterialFile({
    required String courseId,
    required String folderId,
    required String fileId,
  }) async {
    expect(courseId, 'course-123');
    expect(folderId, 'week-1');
    expect(fileId, 'note-1');
    expect(materials.removed, isFalse);
    materials.removed = true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FixtureAuth extends AuthController {
  _FixtureAuth(this.value);

  final AuthState value;

  void restoreCollege() => state = value;

  void changeCollege() => state = _auth(
    role: UserRole.professor,
    collegeId: 'new-college',
    permissionCodes: {RolePermission.manageAttendance.code},
  );

  @override
  AuthState build() => value;

  void signOutForTest() => state = AuthState();
}

AuthState _auth({
  UserRole role = UserRole.student,
  String? collegeId,
  Set<String>? permissionCodes,
}) {
  final user = User(
    id: 'course-workspace-test-user',
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  );
  return AuthState(
    user: user,
    profile: ProfileModel(
      id: user.id,
      email: 'courses@example.invalid',
      fullName: 'Course Test',
      roles: [role],
      collegeId: collegeId,
      isActive: true,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes:
        permissionCodes ??
        {RolePermission.viewProfile.code, RolePermission.enrollCourses.code},
  );
}

Course _course() => Course(
  id: 'course-123',
  code: 'BIO101',
  name: 'Biology',
  nameAr: 'الأحياء',
  description: 'An introduction to biology.',
  credits: 3,
  departmentId: 'dept-1',
);

Future<void> _pumpWorkspace(
  WidgetTester tester, {
  AppLocale locale = AppLocale.en,
  double textScale = 1,
  CourseWorkspaceSection section = CourseWorkspaceSection.overview,
  bool courseAllowed = true,
  bool hasMaterialFolders = false,
  _FixtureMaterials? directMaterials,
  _FixtureAuth? identity,
  StaffAttendanceRepository? attendanceRepository,
  AcademicDraftFolderRepository? draftFolders,
  Future<bool> Function(String)? canMessage,
  AcademicRepository? studentRepository,
  VoidCallback? onAttendanceLoad,
  UserRole role = UserRole.student,
  Set<String>? permissionCodes,
  List<SharedFileRecord> materials = const [],
  Future<List<SharedFileRecord>> Function()? loadUnfiledMaterials,
  List<StudentScheduleRecord> schedule = const [],
  bool legacyDraftFixture = false,
  String? initialFolderId,
}) async {
  await tester.runAsync(
    () => LocaleSettings.setLocale(locale, listenToDeviceLocale: false),
  );
  final initialPath = initialFolderId != null
      ? '/courses/course-123/materials/folders/$initialFolderId'
      : section == CourseWorkspaceSection.overview
      ? '/courses/course-123'
      : '/courses/course-123/${section.path}';
  final router = GoRouter(
    initialLocation: initialPath,
    routes: [
      GoRoute(
        path: '/courses/:courseId',
        builder: (context, state) =>
            CourseWorkspaceScreen(courseId: state.pathParameters['courseId']!),
        routes: [
          GoRoute(
            path: ':section',
            builder: (context, state) {
              final courseId = state.pathParameters['courseId']!;
              if (legacyDraftFixture) {
                return Scaffold(
                  body: Consumer(
                    builder: (context, ref, _) => TextButton(
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (_) => CourseDraftFoldersDialog(
                          courseId: courseId,
                          scope: ref.read(authenticatedUiScopeProvider),
                        ),
                      ),
                      child: Text(t.course_workspace.draft_folders),
                    ),
                  ),
                );
              }
              return CourseWorkspaceScreen(
                courseId: courseId,
                section: CourseWorkspaceSectionX.parse(
                  state.pathParameters['section'],
                ),
              );
            },
            routes: [
              GoRoute(
                path: 'folders/:folderId',
                builder: (_, state) => CourseMaterialFolderScreen(
                  courseId: state.pathParameters['courseId']!,
                  folderId: state.pathParameters['folderId']!,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    TranslationProvider(
      child: ProviderScope(
        overrides: [
          courseMaterialAudienceRepositoryProvider.overrideWithValue(
            directMaterials ??
                _FixtureMaterials(hasFolders: hasMaterialFolders),
          ),
          authControllerProvider.overrideWith(
            () =>
                identity ??
                _FixtureAuth(
                  _auth(role: role, permissionCodes: permissionCodes),
                ),
          ),
          courseWorkspaceCourseProvider.overrideWith((ref, courseId) async {
            expect(courseId, 'course-123');
            return courseAllowed ? _course() : null;
          }),
          courseWorkspaceScheduleProvider.overrideWith((ref, courseId) async {
            expect(courseId, 'course-123');
            return schedule;
          }),
          courseWorkspaceAnnouncementsProvider.overrideWith((
            ref,
            courseId,
          ) async {
            expect(courseId, 'course-123');
            return const [];
          }),
          courseWorkspaceMaterialsProvider.overrideWith((ref, courseId) async {
            expect(courseId, 'course-123');
            return loadUnfiledMaterials?.call() ?? materials;
          }),
          courseWorkspaceExamsProvider.overrideWith((ref, courseId) async {
            expect(courseId, 'course-123');
            return const [];
          }),
          if (studentRepository != null) ...[
            academicRepositoryProvider.overrideWithValue(studentRepository),
            studentAttendanceProvider.overrideWith(
              (ref, query) async => const [],
            ),
          ],
          if (draftFolders != null)
            academicDraftFolderRepositoryProvider.overrideWithValue(
              draftFolders,
            ),
          if (canMessage != null)
            canMessageCollegeMemberProvider.overrideWith(
              (ref, peerId) => canMessage(peerId),
            ),
          if (attendanceRepository != null)
            staffAttendanceRepositoryProvider.overrideWithValue(
              attendanceRepository,
            ),
          staffCourseAttendanceProvider.overrideWith((ref, query) async {
            expect(query.courseId, 'course-123');
            onAttendanceLoad?.call();
            return const [
              StaffAttendanceStudent(
                studentId: 'student-123',
                name: 'Test Student',
                status: 'present',
              ),
            ];
          }),
        ],
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          locale: locale.flutterLocale,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: AppLocaleUtils.supportedLocales,
          routerConfig: router,
          builder: (context, child) => Directionality(
            textDirection: locale == AppLocale.ar
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'student course timetable retains base type without supervision label',
    (tester) async {
      await _pumpWorkspace(
        tester,
        section: CourseWorkspaceSection.schedule,
        schedule: [
          StudentScheduleRecord.fromJson({
            'id': 'lab',
            'course_id': 'course-123',
            'day': 'monday',
            'start_time': '10:00:00',
            'end_time': '11:00:00',
            'room': 'Room A',
            'schedule_type': 'lab',
            'is_supervision': true,
          }),
        ],
      );

      expect(find.text(t.ui.schedule_builder.lab), findsOneWidget);
      expect(find.text(t.schedule.supervision), findsNothing);
      expect(find.text('Room A'), findsOneWidget);
    },
  );

  testWidgets('material filters use the current folder and background query', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final materials = _FixtureMaterials(hasFolders: true);
    await _pumpWorkspace(
      tester,
      section: CourseWorkspaceSection.materials,
      directMaterials: materials,
      locale: AppLocale.ar,
      textScale: 2,
    );
    await tester.tap(find.text('Handouts'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Week');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byTooltip(t.course_workspace.material_sort).hitTestable(),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.draft_sort_created));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byTooltip(t.course_workspace.material_filter).hitTestable(),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.material_filter_document));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Week one'));
    await tester.pumpAndSettle();
    expect(find.text('Reading notes'), findsOneWidget);
    final screen = find.byType(CourseMaterialFolderScreen);
    final router = GoRouter.of(tester.element(screen));
    expect(
      router.routeInformationProvider.value.uri.path,
      '/courses/course-123/materials/folders/week-1',
    );
    await tester.enterText(find.byType(TextField).last, 'Reading');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byTooltip(t.course_workspace.material_sort).hitTestable(),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.draft_sort_size));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byTooltip(t.course_workspace.material_filter).hitTestable(),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.material_filter_image));
    await tester.pumpAndSettle();
    expect(materials.lastFileSearch, (
      query: 'Reading',
      sort: CourseMaterialSort.size,
      kind: CourseMaterialKind.image,
    ));
    expect(find.text('Reading notes'), findsNothing);
    expect(find.text(t.course_workspace.material_search_empty), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      '/courses/course-123/materials/folders/handouts',
    );
    expect(
      tester.widget<TextField>(find.byType(TextField).last).controller?.text,
      'Week',
    );
    expect(materials.lastFileSearch, (
      query: 'Week',
      sort: CourseMaterialSort.created,
      kind: CourseMaterialKind.document,
    ));
  });

  testWidgets('Back returns to the parent folder scroll position', (
    tester,
  ) async {
    final materials = _FixtureMaterials(
      hasFolders: true,
      additionalHandoutFolders: [
        for (var i = 1; i <= 18; i++) (id: 'extra-$i', name: 'Extra $i'),
      ],
    );
    await _pumpWorkspace(
      tester,
      section: CourseWorkspaceSection.materials,
      directMaterials: materials,
    );
    await tester.tap(find.text('Handouts'));
    await tester.pumpAndSettle();

    final parentList = find.descendant(
      of: find.byType(CourseMaterialFolderScreen),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Scrollable && widget.axisDirection == AxisDirection.down,
      ),
    );
    final targetFolder = find.text('Extra 12');
    await tester.scrollUntilVisible(targetFolder, 160, scrollable: parentList);
    await tester.pumpAndSettle();
    final previousOffset = Scrollable.of(
      tester.element(targetFolder),
    ).position.pixels;
    expect(previousOffset, greaterThan(0));

    await tester.tap(targetFolder);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(targetFolder.hitTestable(), findsOneWidget);
    expect(
      Scrollable.of(tester.element(targetFolder)).position.pixels,
      previousOffset,
    );
  });

  testWidgets('staff must choose a real audience before creating a root', (
    tester,
  ) async {
    final materials = _FixtureMaterials(hasFolders: true, writable: true)
      ..multipleStudentsSupported = false;
    await _pumpWorkspace(
      tester,
      section: CourseWorkspaceSection.materials,
      directMaterials: materials,
      role: UserRole.professor,
      permissionCodes: {
        RolePermission.viewProfile.code,
        RolePermission.uploadMaterials.code,
      },
    );
    await tester.tap(find.text(t.course_workspace.new_folder));
    await tester.pumpAndSettle();
    expect(find.byType(CourseMaterialFolderForm), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    await tester.enterText(find.byType(TextFormField), 'Exam guides');
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, t.course_workspace.new_folder),
          )
          .onPressed,
      isNull,
    );
    await tester.tap(
      find.byType(DropdownButtonFormField<CourseMaterialAudience>),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(t.course_workspace.material_choose_student).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enrolled Student').last);
    await tester.pumpAndSettle();
    expect(materials.lastRecipientSearch, '');
    final selected = find.widgetWithText(InputChip, 'Enrolled Student');
    expect(selected, findsOneWidget);
    expect(
      find.text(t.course_workspace.material_selected_recipients(count: '1')),
      findsNothing,
    );
    await tester.tap(
      find.byTooltip(t.course_workspace.material_clear_recipient),
    );
    await tester.pumpAndSettle();
    expect(selected, findsNothing);
    final save = find.widgetWithText(
      FilledButton,
      t.course_workspace.new_folder,
    );
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enrolled Student').last);
    await tester.pumpAndSettle();
    expect(selected, findsOneWidget);
    final recipientSearch = find
        .widgetWithText(TextField, t.course_workspace.material_recipient_search)
        .last;
    await tester.enterText(recipientSearch, 'Unmatched name');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(materials.lastRecipientSearch, 'Unmatched name');
    expect(
      find.text(t.course_workspace.material_no_matching_recipients),
      findsOneWidget,
    );
    expect(selected, findsOneWidget);
    await tester.tap(
      find.widgetWithText(FilledButton, t.course_workspace.new_folder),
    );
    await tester.pumpAndSettle();
    expect(materials.created.single, (
      parent: null,
      name: 'Exam guides',
      audience: CourseMaterialAudience.student,
      subject: 'student-1',
    ));
    expect(find.text('Exam guides'), findsOneWidget);
  });

  testWidgets('multiple students remain selected across search results', (
    tester,
  ) async {
    final materials = _FixtureMaterials(hasFolders: true, writable: true);
    await _pumpWorkspace(
      tester,
      section: CourseWorkspaceSection.materials,
      directMaterials: materials,
      role: UserRole.teachingAssistant,
      permissionCodes: {
        RolePermission.viewProfile.code,
        RolePermission.uploadMaterials.code,
      },
    );
    await tester.tap(find.text(t.course_workspace.new_folder));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField),
      'Selected section notes',
    );
    await tester.tap(
      find.byType(DropdownButtonFormField<CourseMaterialAudience>),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(t.course_workspace.material_choose_student).last,
    );
    await tester.pumpAndSettle();
    final choices = find.byType(DropdownButtonFormField<String>);
    await tester.tap(choices);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enrolled Student').last);
    await tester.pumpAndSettle();

    final search = find
        .widgetWithText(TextField, t.course_workspace.material_recipient_search)
        .last;
    await tester.enterText(search, 'Second');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await tester.ensureVisible(choices);
    await tester.tap(choices);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Second Student').last);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(InputChip, 'Enrolled Student'), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'Second Student'), findsOneWidget);
    expect(
      find.text(t.course_workspace.material_selected_recipients(count: '2')),
      findsOneWidget,
    );
    final save = find.widgetWithText(
      FilledButton,
      t.course_workspace.new_folder,
    );
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(materials.created, isEmpty);
    expect(materials.createdStudentSet?.name, 'Selected section notes');
    expect(materials.createdStudentSet?.ids, ['student-1', 'student-2']);
    expect(find.text('Selected section notes'), findsOneWidget);
  });

  testWidgets('folder creation fits an Arabic phone at 200 percent text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 620);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final materials = _FixtureMaterials(hasFolders: true, writable: true);
    await _pumpWorkspace(
      tester,
      locale: AppLocale.ar,
      textScale: 2,
      section: CourseWorkspaceSection.materials,
      directMaterials: materials,
      role: UserRole.professor,
      permissionCodes: {
        RolePermission.viewProfile.code,
        RolePermission.uploadMaterials.code,
      },
    );
    final open = find.text(t.course_workspace.new_folder);
    await tester.ensureVisible(open);
    await tester.tap(open);
    await tester.pumpAndSettle();

    final form = find.byType(CourseMaterialFolderForm);
    expect(form, findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    await tester.enterText(find.byType(TextFormField), 'Week two materials');
    final audience = find.byType(
      DropdownButtonFormField<CourseMaterialAudience>,
    );
    await tester.ensureVisible(audience);
    await tester.tap(audience);
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.material_audience_course));
    await tester.pumpAndSettle();
    final submit = find.widgetWithText(
      FilledButton,
      t.course_workspace.new_folder,
    );
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(materials.created.single.audience, CourseMaterialAudience.course);
    expect(form, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'staff create nested folders without overriding the parent audience',
    (tester) async {
      final materials = _FixtureMaterials(hasFolders: true, writable: true);
      await _pumpWorkspace(
        tester,
        section: CourseWorkspaceSection.materials,
        directMaterials: materials,
        role: UserRole.professor,
        permissionCodes: {
          RolePermission.viewProfile.code,
          RolePermission.uploadMaterials.code,
        },
      );
      await tester.tap(find.text('Handouts'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.course_workspace.new_folder).last);
      await tester.pumpAndSettle();
      expect(
        find.text(t.course_workspace.material_inherited_audience),
        findsOneWidget,
      );
      expect(
        find.byType(DropdownButtonFormField<CourseMaterialAudience>),
        findsNothing,
      );
      await tester.enterText(find.byType(TextFormField), 'Submissions');
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilledButton, t.course_workspace.new_folder),
      );
      await tester.pumpAndSettle();
      expect(materials.created.single, (
        parent: 'handouts',
        name: 'Submissions',
        audience: null,
        subject: null,
      ));
      expect(find.text('Submissions'), findsOneWidget);
    },
  );

  testWidgets('a legacy file failure leaves direct folders usable', (
    tester,
  ) async {
    var requests = 0;
    await _pumpWorkspace(
      tester,
      section: CourseWorkspaceSection.materials,
      hasMaterialFolders: true,
      loadUnfiledMaterials: () async {
        if (++requests == 1) throw StateError('Legacy read failed');
        return [];
      },
    );

    expect(find.text(t.academic.error), findsOneWidget);
    await tester.tap(find.text('Handouts'));
    await tester.pumpAndSettle();
    expect(find.text('Week one'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    final retry = find.widgetWithText(OutlinedButton, t.shared.retry);
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(requests, 2);
    expect(find.text(t.academic.error), findsNothing);
    expect(find.text('Handouts'), findsOneWidget);
  });

  testWidgets('deep-linked folder resolves the server path and breadcrumb', (
    tester,
  ) async {
    final materials = _FixtureMaterials(hasFolders: true);
    await _pumpWorkspace(
      tester,
      directMaterials: materials,
      initialFolderId: 'week-1',
    );

    expect(find.byType(CourseMaterialFolderScreen), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(materials.openedFolderPaths, ['week-1']);
    expect(find.text('Reading notes'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Handouts'));
    await tester.pumpAndSettle();
    expect(materials.openedFolderPaths, ['week-1', 'handouts']);
    expect(find.text('Week two'), findsOneWidget);
    expect(find.text('Reading notes'), findsNothing);
  });

  testWidgets('a denied folder link never opens its file listing', (
    tester,
  ) async {
    final materials = _FixtureMaterials(hasFolders: true)
      ..folderPathAllowed = false;
    await _pumpWorkspace(
      tester,
      directMaterials: materials,
      initialFolderId: 'week-1',
    );

    expect(materials.openedFolderPaths, ['week-1']);
    expect(materials.lastFileSearch, isNull);
    expect(find.text('Week one'), findsNothing);
    expect(find.text('Reading notes'), findsNothing);
    expect(find.text(t.resource_errors.forbidden), findsOneWidget);
  });

  testWidgets('direct upload is offered inside the selected writable folder', (
    tester,
  ) async {
    final materials = _FixtureMaterials(hasFolders: true, writable: true);
    await _pumpWorkspace(
      tester,
      section: CourseWorkspaceSection.materials,
      directMaterials: materials,
      role: UserRole.professor,
      permissionCodes: {
        RolePermission.viewProfile.code,
        RolePermission.uploadMaterials.code,
      },
    );
    expect(find.text(t.course_workspace.draft_folders), findsNothing);
    expect(find.text(t.course_workspace.new_folder), findsOneWidget);
    expect(find.text(t.course_workspace.upload_material), findsNothing);
    expect(find.byTooltip(t.academic.upload_files), findsNothing);
    await tester.tap(find.text('Handouts'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(t.academic.upload_files));
    await tester.pumpAndSettle();

    expect(find.text(t.course_workspace.choose_draft_image), findsOneWidget);
    expect(find.text(t.course_workspace.choose_draft_video), findsOneWidget);
    expect(find.text(t.course_workspace.choose_draft_pdf), findsOneWidget);
    await tester.tap(find.text(t.course_workspace.choose_draft_text));
    await tester.pumpAndSettle();

    final dialog = tester.widget<CourseDraftUploadDialog>(
      find.byType(CourseDraftUploadDialog),
    );
    expect(dialog.folderId, 'handouts');
    expect(dialog.courseId, 'course-123');
    expect(dialog.kind, CourseDraftUploadKind.text);
    expect(dialog.audienceScoped, isTrue);
    expect(find.text(t.academic.upload_files), findsOneWidget);
  });

  testWidgets(
    'buffered batch retries only failed items with their original ids',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 760);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      _installBatchSelector(['week.csv', 'slides.pdf', 'unsupported.mp4']);
      final materials = _FixtureMaterials(hasFolders: true, writable: true);
      final files = _BatchMaterialRepository(materials);
      files.onUpload = (item) async {
        if (item.title == 'slides.pdf') throw StateError('Synthetic rejection');
      };
      await _pumpWorkspace(
        tester,
        locale: AppLocale.ar,
        textScale: 2,
        directMaterials: materials,
        draftFolders: files,
        initialFolderId: 'week-1',
        role: UserRole.professor,
        permissionCodes: {
          RolePermission.viewProfile.code,
          RolePermission.uploadMaterials.code,
        },
      );
      await _selectBatch(tester);
      final send = find.widgetWithText(FilledButton, t.academic.upload);
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(files.uploads.map((file) => file.title), [
        'week.csv',
        'slides.pdf',
      ]);
      expect(files.uploads.first.mime, 'text/csv');
      expect(files.uploads.last.mime, 'application/pdf');
      expect(files.uploads.every((file) => file.folderId == 'week-1'), isTrue);
      final rejected = files.uploads.last;
      expect(
        find.text(t.course_workspace.material_batch_uploaded),
        findsOneWidget,
      );

      files.onUpload = null;
      await tester.tap(
        find.widgetWithText(
          FilledButton,
          t.course_workspace.material_batch_continue,
        ),
      );
      await tester.pumpAndSettle();
      expect(files.uploads.map((file) => file.title), [
        'week.csv',
        'slides.pdf',
        'slides.pdf',
      ]);
      expect(files.uploads.last.id, rejected.id);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'buffered batch stops after the active upload and resumes explicitly',
    (tester) async {
      _installBatchSelector(['one.txt', 'two.md']);
      final materials = _FixtureMaterials(hasFolders: true, writable: true);
      final files = _BatchMaterialRepository(materials);
      final first = Completer<void>();
      files.onUpload = (item) =>
          item.title == 'one.txt' ? first.future : Future.value();
      await _pumpWorkspace(
        tester,
        directMaterials: materials,
        draftFolders: files,
        initialFolderId: 'week-1',
        role: UserRole.professor,
        permissionCodes: {
          RolePermission.viewProfile.code,
          RolePermission.uploadMaterials.code,
        },
      );
      await _selectBatch(tester);
      await tester.tap(find.widgetWithText(FilledButton, t.academic.upload));
      await tester.pump();
      expect(files.uploads.single.title, 'one.txt');
      await tester.tap(find.text(t.course_workspace.material_batch_stop));
      first.complete();
      await tester.pumpAndSettle();
      expect(files.uploads.single.title, 'one.txt');
      await tester.tap(
        find.widgetWithText(
          FilledButton,
          t.course_workspace.material_batch_continue,
        ),
      );
      await tester.pumpAndSettle();
      expect(files.uploads.map((file) => file.title), ['one.txt', 'two.md']);
    },
  );

  testWidgets('changing college hides a batch and stops its unsent files', (
    tester,
  ) async {
    _installBatchSelector(['private-one.txt', 'private-two.md']);
    final materials = _FixtureMaterials(hasFolders: true, writable: true);
    final files = _BatchMaterialRepository(materials);
    final first = Completer<void>();
    files.onUpload = (_) => first.future;
    final identity = _FixtureAuth(
      _auth(
        role: UserRole.professor,
        collegeId: 'original-college',
        permissionCodes: {
          RolePermission.viewProfile.code,
          RolePermission.uploadMaterials.code,
        },
      ),
    );
    await _pumpWorkspace(
      tester,
      directMaterials: materials,
      draftFolders: files,
      initialFolderId: 'week-1',
      identity: identity,
      role: UserRole.professor,
    );
    await _selectBatch(tester);
    await tester.tap(find.widgetWithText(FilledButton, t.academic.upload));
    await tester.pump();
    expect(files.uploads.single.title, 'private-one.txt');
    identity.changeCollege();
    first.complete();
    await tester.pumpAndSettle();
    expect(files.uploads.single.title, 'private-one.txt');
    expect(find.text('private-two.md'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('direct file replacement opens a dialog for the selected file', (
    tester,
  ) async {
    final materials = _FixtureMaterials(hasFolders: true, writable: true);
    await _pumpWorkspace(
      tester,
      section: CourseWorkspaceSection.materials,
      directMaterials: materials,
      role: UserRole.professor,
      permissionCodes: {
        RolePermission.viewProfile.code,
        RolePermission.uploadMaterials.code,
      },
      draftFolders: _FixtureFileRepository(materials),
    );
    await tester.tap(find.text('Handouts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Week one'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(t.course_workspace.open_material));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.material_replace_file));
    await tester.pumpAndSettle();

    final dialog = tester.widget<CourseDraftUploadDialog>(
      find.byType(CourseDraftUploadDialog),
    );
    expect(dialog.courseId, 'course-123');
    expect(dialog.folderId, 'week-1');
    expect(dialog.kind, CourseDraftUploadKind.text);
    expect(dialog.replacement, (
      id: 'note-1',
      title: 'Reading notes',
      mime: 'text/plain',
    ));
  });

  testWidgets('authorized owner opens the previous version list at 320px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final materials = _FixtureMaterials(hasFolders: true, writable: true);
    await _pumpWorkspace(
      tester,
      section: CourseWorkspaceSection.materials,
      directMaterials: materials,
      draftFolders: _FixtureFileRepository(materials),
      role: UserRole.professor,
      permissionCodes: {
        RolePermission.viewProfile.code,
        RolePermission.uploadMaterials.code,
      },
      locale: AppLocale.ar,
      textScale: 2,
    );
    await tester.tap(find.text('Handouts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Week one'));
    await tester.pumpAndSettle();
    final fileActions = find.byTooltip(t.course_workspace.open_material);
    final files = find.descendant(
      of: find.byType(ListView).last,
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(fileActions, 80, scrollable: files);
    await tester.pumpAndSettle();
    await tester.tap(fileActions.hitTestable());
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.text(t.course_workspace.material_version_history),
    );
    await tester.tap(find.text(t.course_workspace.material_version_history));
    await tester.pumpAndSettle();
    expect(find.text('Previous handout'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('authorized direct file rename refreshes the current folder', (
    tester,
  ) async {
    final materials = _FixtureMaterials(hasFolders: true, writable: true);
    final repo = _FixtureFileRepository(materials);
    await _pumpWorkspace(
      tester,
      section: CourseWorkspaceSection.materials,
      directMaterials: materials,
      role: UserRole.professor,
      permissionCodes: {
        RolePermission.viewProfile.code,
        RolePermission.uploadMaterials.code,
      },
      draftFolders: repo,
    );
    await tester.tap(find.text('Handouts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Week one'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(t.course_workspace.open_material));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.rename_draft));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Updated guide');
    await tester.tap(
      find.widgetWithText(FilledButton, t.course_workspace.rename_draft),
    );
    await tester.pumpAndSettle();
    expect(find.text('Updated guide'), findsOneWidget);
    expect(find.text('Reading notes'), findsNothing);
    expect(repo.renameCount, 1);
  });

  testWidgets(
    'authorized staff archive and restore with the same file identity',
    (tester) async {
      final materials = _FixtureMaterials(hasFolders: true, writable: true);
      await _pumpWorkspace(
        tester,
        section: CourseWorkspaceSection.materials,
        directMaterials: materials,
        role: UserRole.professor,
        permissionCodes: {
          RolePermission.viewProfile.code,
          RolePermission.uploadMaterials.code,
        },
        draftFolders: _FixtureFileRepository(materials),
      );
      await tester.tap(find.text('Handouts'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Week one'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(t.course_workspace.open_material));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.course_workspace.draft_archive));
      await tester.pumpAndSettle();
      expect(materials.archived, isTrue);
      expect(find.text('Reading notes'), findsNothing);
      await tester.tap(
        find.byTooltip(t.course_workspace.draft_show_archive).hitTestable(),
      );
      await tester.pumpAndSettle();
      expect(find.text('Reading notes'), findsOneWidget);
      expect(
        find.widgetWithText(AppBar, t.course_workspace.draft_show_archive),
        findsOneWidget,
      );
      expect(find.byType(AlertDialog), findsNothing);
      await tester.tap(
        find.byTooltip(t.course_workspace.material_restore_file),
      );
      await tester.pumpAndSettle();
      expect(materials.archived, isFalse);
      expect(find.text(t.course_workspace.draft_archive_empty), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Reading notes'), findsOneWidget);
    },
  );

  testWidgets('staff move and copy within the original audience tree', (
    tester,
  ) async {
    final materials = _FixtureMaterials(hasFolders: true, writable: true);
    await _pumpWorkspace(
      tester,
      section: CourseWorkspaceSection.materials,
      directMaterials: materials,
      role: UserRole.professor,
      permissionCodes: {
        RolePermission.viewProfile.code,
        RolePermission.uploadMaterials.code,
      },
      draftFolders: _FixtureFileRepository(materials),
    );
    await tester.tap(find.text('Handouts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Week one'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(t.course_workspace.open_material));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.draft_move));
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(AppBar, t.course_workspace.draft_move_destination),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(materials.placement, 'week-1');
    expect(find.text('Reading notes'), findsOneWidget);

    await tester.tap(find.byTooltip(t.course_workspace.open_material));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.draft_move));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Week two'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.draft_move_here));
    await tester.pumpAndSettle();
    expect(materials.placement, 'week-2');
    expect(find.text('Reading notes'), findsNothing);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Week two'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(t.course_workspace.open_material));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.draft_copy));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Week one'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.draft_copy_here));
    await tester.pumpAndSettle();
    expect(materials.copy?.destinationId, 'week-1');
    expect(materials.copy?.copyId, isNot('note-1'));
    expect(find.text('Reading notes'), findsOneWidget);
  });

  for (final (width, locale, scale) in [
    (320.0, AppLocale.ar, 2.0),
    (1024.0, AppLocale.en, 1.0),
  ]) {
    testWidgets('folder grid adapts, opens and restores at $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 800);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final materials = _FixtureMaterials(hasFolders: true);
      await _pumpWorkspace(
        tester,
        locale: locale,
        textScale: scale,
        initialFolderId: 'handouts',
        directMaterials: materials,
      );

      final showGrid = t.course_workspace.material_show_folder_grid;
      final showList = t.course_workspace.material_show_folder_list;
      final weekOne = find.widgetWithText(ListTile, 'Week one');
      final weekTwo = find.widgetWithText(ListTile, 'Week two');
      expect(
        tester.getTopLeft(weekOne).dy,
        lessThan(tester.getTopLeft(weekTwo).dy),
      );
      await tester.tap(find.byTooltip(showGrid));
      await tester.pumpAndSettle();
      final first = tester.getTopLeft(weekOne);
      final second = tester.getTopLeft(weekTwo);
      if (width == 320) {
        expect(first.dx, second.dx);
        expect(first.dy, lessThan(second.dy));
      } else {
        expect(first.dy, second.dy);
        expect(first.dx, lessThan(second.dx));
      }

      await tester.tap(weekOne);
      await tester.pumpAndSettle();
      expect(materials.openedFolderPaths.last, 'week-1');
      expect(find.text('Reading notes'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byTooltip(showList), findsOneWidget);
      await tester.tap(find.byTooltip(showList));
      await tester.pumpAndSettle();
      expect(find.byTooltip(showGrid), findsOneWidget);
      expect(
        tester.getTopLeft(weekOne).dy,
        lessThan(tester.getTopLeft(weekTwo).dy),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('direct move picker fits narrow Arabic at 200 percent', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 620);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final materials = _FixtureMaterials(hasFolders: true, writable: true);
    await _pumpWorkspace(
      tester,
      locale: AppLocale.ar,
      textScale: 2,
      initialFolderId: 'week-1',
      directMaterials: materials,
      role: UserRole.professor,
      permissionCodes: {
        RolePermission.viewProfile.code,
        RolePermission.uploadMaterials.code,
      },
      draftFolders: _FixtureFileRepository(materials),
    );

    await tester.tap(find.byTooltip(t.navigation.more).hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.draft_move).hitTestable());
    await tester.pumpAndSettle();

    final confirm = find.widgetWithText(
      FilledButton,
      t.course_workspace.draft_move_here,
    );
    expect(find.text('Week one'), findsNothing);
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await tester.tap(find.text('Week two').hitTestable());
    await tester.pumpAndSettle();
    expect(confirm.hitTestable(), findsOneWidget);
    expect(tester.widget<FilledButton>(confirm).onPressed, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('student reads only the authorized file details at 320px', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 780);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final materials = _FixtureMaterials(hasFolders: true);
    await _pumpWorkspace(
      tester,
      locale: AppLocale.ar,
      textScale: 2,
      initialFolderId: 'week-1',
      directMaterials: materials,
    );
    Future<void> openDetails() async {
      await tester.tap(find.byTooltip(t.course_workspace.open_material));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.course_workspace.material_file_details));
      await tester.pumpAndSettle();
    }

    await openDetails();
    expect(find.text('Verified details fixture'), findsOneWidget);
    expect(find.text('text/plain'), findsOneWidget);
    expect(
      find.text(t.course_workspace.material_file_available),
      findsOneWidget,
    );
    final modified = find.text(t.course_workspace.material_file_modified);
    await tester.scrollUntilVisible(modified, 120);
    await tester.pumpAndSettle();
    expect(modified.hitTestable(), findsOneWidget);
    final audience = find.text(t.course_workspace.material_file_scope_student);
    await tester.scrollUntilVisible(audience, 120);
    await tester.pumpAndSettle();
    expect(audience.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Reading notes'), findsOneWidget);

    materials.fileDetailsAllowed = false;
    await openDetails();
    expect(find.text(t.resource_errors.forbidden), findsOneWidget);
    expect(find.text('Verified details fixture'), findsNothing);
    expect(find.text(t.course_workspace.material_file_modified), findsNothing);
  });

  testWidgets('an old file details response is discarded at sign-out', (
    tester,
  ) async {
    final identity = _FixtureAuth(_auth(role: UserRole.student));
    final response = Completer<CourseMaterialFileDetails?>();
    final materials = _FixtureMaterials(hasFolders: true)
      ..pendingDetails = response.future;
    await _pumpWorkspace(
      tester,
      identity: identity,
      initialFolderId: 'week-1',
      directMaterials: materials,
    );
    await tester.tap(find.byTooltip(t.course_workspace.open_material));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.material_file_details));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.widgetWithText(AppBar, t.course_workspace.material_file_details),
      findsOneWidget,
    );
    expect(materials.fileDetailsRequests, 1);

    identity.signOutForTest();
    response.complete((
      title: 'Previous account metadata',
      mime: 'text/plain',
      byteCount: 1024,
      availableAt: DateTime.utc(2026, 11, 22),
      modifiedAt: DateTime.utc(2026, 11, 23),
      audience: CourseMaterialAudience.student,
    ));
    await tester.pumpAndSettle();
    expect(find.text('Previous account metadata'), findsNothing);
    expect(find.text(t.course_workspace.material_file_modified), findsNothing);
  });

  testWidgets('direct folder rename keeps the same folder open', (
    tester,
  ) async {
    final materials = _FixtureMaterials(hasFolders: true, writable: true);
    await _pumpWorkspace(
      tester,
      section: CourseWorkspaceSection.materials,
      directMaterials: materials,
      role: UserRole.professor,
      permissionCodes: {
        RolePermission.viewProfile.code,
        RolePermission.uploadMaterials.code,
      },
      draftFolders: _FixtureFileRepository(materials),
    );
    await tester.tap(find.text('Handouts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Week one'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(t.navigation.more));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.rename_draft));
    await tester.pumpAndSettle();
    expect(find.byType(CourseMaterialFolderForm), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(
      tester.widget<TextFormField>(find.byType(TextFormField)).initialValue,
      'Week one',
    );
    expect(
      find.byType(DropdownButtonFormField<CourseMaterialAudience>),
      findsNothing,
    );
    await tester.enterText(find.byType(TextFormField), 'Reviewed week');
    await tester.pump();
    await tester.tap(
      find.widgetWithText(FilledButton, t.course_workspace.rename_draft),
    );
    await tester.pumpAndSettle();
    expect(materials.weekOneName, 'Reviewed week');
    expect(find.text('Reviewed week'), findsOneWidget);
    expect(find.text('Reading notes'), findsOneWidget);
  });

  testWidgets(
    'legacy folders require explicit audience selection before assignment',
    (tester) async {
      final materials = _FixtureMaterials(hasFolders: true, writable: true)
        ..legacyAwaitingAudience = true;
      await _pumpWorkspace(
        tester,
        section: CourseWorkspaceSection.materials,
        directMaterials: materials,
        role: UserRole.professor,
        permissionCodes: {
          RolePermission.viewProfile.code,
          RolePermission.uploadMaterials.code,
        },
      );
      await tester.tap(find.text('Handouts'));
      await tester.pumpAndSettle();
      final assign = t.course_workspace.material_assign_audience;
      await tester.tap(find.text(assign));
      await tester.pumpAndSettle();
      expect(
        find.text(t.course_workspace.material_legacy_audience_note),
        findsOneWidget,
      );
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, assign))
            .onPressed,
        isNull,
      );
      await tester.tap(
        find.byType(DropdownButtonFormField<CourseMaterialAudience>),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.text(t.course_workspace.material_choose_student).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enrolled Student').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, assign));
      await tester.pumpAndSettle();
      expect(materials.legacyAudience, CourseMaterialAudience.student);
      expect(find.text(assign), findsNothing);
      expect(find.text('Week one'), findsOneWidget);
    },
  );

  testWidgets(
    'archived course roots can be restored from the unified browser',
    (tester) async {
      final materials = _FixtureMaterials(hasFolders: true, writable: true);
      await _pumpWorkspace(
        tester,
        section: CourseWorkspaceSection.materials,
        directMaterials: materials,
        role: UserRole.professor,
        permissionCodes: {
          RolePermission.viewProfile.code,
          RolePermission.uploadMaterials.code,
        },
        draftFolders: _FixtureFileRepository(materials),
      );
      await tester.tap(find.text('Handouts'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(t.navigation.more));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.course_workspace.draft_archive));
      await tester.pumpAndSettle();
      expect(materials.rootArchived, isTrue);
      expect(find.text('Handouts'), findsNothing);
      await tester.tap(
        find.byTooltip(t.course_workspace.draft_show_archive).hitTestable(),
      );
      await tester.pumpAndSettle();
      expect(find.text('Handouts'), findsOneWidget);
      await tester.tap(
        find.byTooltip(t.course_workspace.material_restore_folder),
      );
      await tester.pumpAndSettle();
      expect(materials.rootArchived, isFalse);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Handouts'), findsOneWidget);
    },
  );

  testWidgets('direct removal requires explicit confirmation', (tester) async {
    final materials = _FixtureMaterials(hasFolders: true, writable: true);
    await _pumpWorkspace(
      tester,
      section: CourseWorkspaceSection.materials,
      directMaterials: materials,
      role: UserRole.professor,
      permissionCodes: {
        RolePermission.viewProfile.code,
        RolePermission.uploadMaterials.code,
      },
      draftFolders: _FixtureFileRepository(materials),
    );
    await tester.tap(find.text('Handouts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Week one'));
    await tester.pumpAndSettle();
    Future<void> removalPrompt() async {
      await tester.tap(find.byTooltip(t.course_workspace.open_material));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.shared.delete));
      await tester.pumpAndSettle();
    }

    await removalPrompt();
    await tester.tap(find.text(t.shared.cancel));
    await tester.pumpAndSettle();
    expect(materials.removed, isFalse);
    await removalPrompt();
    expect(
      find.text(t.course_workspace.material_delete_notice),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(FilledButton, t.shared.delete));
    await tester.pumpAndSettle();
    expect(materials.removed, isTrue);
    expect(find.text('Reading notes'), findsNothing);
  });

  test('course material listing retains authorized file metadata', () async {
    final client = SupabaseClient(
      'http://localhost:56321',
      'test-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((request) async {
        expect(request.url.path, '/rest/v1/rpc/list_course_material_files');
        return http.Response(
          jsonEncode([
            {
              'id': 'note-1',
              'title': 'Ready',
              'mime_type': 'text/plain',
              'byte_count': 1536,
              'ready_at': '2026-11-30T12:00:00Z',
            },
            {'id': 'note-2', 'title': 'Older', 'mime_type': 'text/plain'},
          ]),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      }),
    );
    addTearDown(client.dispose);
    final rows = await CourseMaterialAudienceRepository(
      client,
    ).listFiles(courseId: 'course-123', folderId: 'week-1', offset: 0);
    expect(rows.first.byteCount, 1536);
    expect(rows.first.readyAt, DateTime.utc(2026, 11, 30, 12));
    expect(rows.last.byteCount, isNull);
    expect(rows.last.readyAt, isNull);
  });

  testWidgets(
    'course owner sees the authorized enrollment total until logout',
    (tester) async {
      var requests = 0;
      final client = (await tester.runAsync(
        () async => SupabaseClient(
          'http://localhost:56321',
          'test-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
          httpClient: MockClient((request) async {
            expect(
              request.url.path,
              '/rest/v1/rpc/get_course_workspace_enrollment_count',
            );
            expect(jsonDecode(request.body), {'p_course_id': 'course-123'});
            requests++;
            return http.Response(
              '3',
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }),
        ),
      ))!;
      addTearDown(() => tester.runAsync(client.dispose));
      final identity = _FixtureAuth(
        _auth(
          role: UserRole.professor,
          permissionCodes: {RolePermission.manageGrades.code},
        ),
      );
      await _pumpWorkspace(
        tester,
        studentRepository: AcademicRepository(client),
        identity: identity,
      );
      final total = find.text(
        t.course_workspace.course_enrollment_count(count: '3'),
      );
      expect(requests, 1);
      expect(total, findsOneWidget);

      identity.signOutForTest();
      await tester.pumpAndSettle();
      expect(total, findsNothing);
      expect(requests, 1);
    },
  );

  testWidgets('a scoped handout displays real size and availability date', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final materials = _FixtureMaterials(hasFolders: true)
      ..byteCount = 1536
      ..readyAt = DateTime(2026, 11, 30, 12);
    await _pumpWorkspace(
      tester,
      section: CourseWorkspaceSection.materials,
      directMaterials: materials,
      textScale: 2,
    );

    await tester.tap(find.text('Handouts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Week one'));
    await tester.pumpAndSettle();
    expect(
      find.text(t.ui.formats.file_size_kibibytes(value: '1.5')),
      findsOneWidget,
    );
    expect(find.text('Nov 30, 2026'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a student browses the assigned folder and nested handout', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 760);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await _pumpWorkspace(
      tester,
      locale: AppLocale.ar,
      section: CourseWorkspaceSection.materials,
      hasMaterialFolders: true,
    );

    expect(find.text('Handouts'), findsOneWidget);
    expect(find.text(t.course_workspace.draft_folders), findsNothing);
    await tester.tap(find.text('Handouts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Week one'));
    await tester.pumpAndSettle();
    expect(find.text('Reading notes'), findsOneWidget);
    expect(find.byTooltip(t.academic.upload_files), findsNothing);
    await tester.tap(find.byTooltip(t.course_workspace.open_material));
    await tester.pumpAndSettle();
    expect(find.text(t.course_workspace.download_material), findsOneWidget);
    await tester.tapAt(const Offset(5, 10));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Reading notes'), findsNothing);
    expect(find.text('Week one'), findsOneWidget);
    await tester.tap(find.text('Week one'));
    await tester.pumpAndSettle();
    expect(find.text('Reading notes'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(CourseMaterialFolderScreen)),
    );
    (container.read(authControllerProvider.notifier) as _FixtureAuth)
        .signOutForTest();
    await tester.pumpAndSettle();
    expect(find.text('Handouts'), findsNothing);
    expect(find.text('Reading notes'), findsNothing);
    expect(find.byTooltip(t.course_workspace.open_material), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('draft organization fits Arabic at 320px and 200%', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final creates = <Map<String, dynamic>>[];
    final fileRequests = <Map<String, dynamic>>[];
    final renames = <Map<String, dynamic>>[];
    final moves = <Map<String, dynamic>>[];
    final copies = <Map<String, dynamic>>[];
    final folderCopies = <Map<String, dynamic>>[];
    String? copiedId;
    var fileTitle = 'Fixture diagram';
    var childName = 'Week 01';
    var childParent = 'root';
    var fileFolder = 'child';
    final client = (await tester.runAsync(
      () async => SupabaseClient(
        'http://localhost:56321',
        'test-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['p_course_id'], 'course-123');
          final endpoint = request.url.pathSegments.last;
          final Object response;
          if (endpoint == 'create_academic_draft_folder') {
            creates.add(body);
            response = 'child';
          } else if (endpoint == 'rename_academic_draft_file') {
            renames.add(body);
            fileTitle = body['p_title'] as String;
            return http.Response(
              'null',
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          } else if (endpoint == 'rename_academic_draft_folder') {
            renames.add(body);
            childName = body['p_name'] as String;
            return http.Response(
              'null',
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          } else if (endpoint.startsWith('move_academic_draft_')) {
            moves.add(body);
            if (endpoint == 'move_academic_draft_file') {
              fileFolder = body['p_destination_id'] as String;
            } else {
              expect(endpoint, 'move_academic_draft_folder');
              childParent = body['p_destination_id'] as String;
            }
            return http.Response(
              'null',
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          } else if (endpoint == 'copy_academic_draft_file') {
            copies.add(body);
            if (copies.length == 1) {
              return http.Response(
                jsonEncode({'code': '503', 'message': 'Response uncertain'}),
                503,
                request: request,
                headers: {'content-type': 'application/json'},
              );
            }
            copiedId = body['p_copy_id'] as String;
            response = copiedId!;
          } else if (endpoint == 'copy_academic_draft_folder') {
            folderCopies.add(body);
            response = body['p_copy_id'] as String;
          } else if (endpoint == 'list_academic_draft_files') {
            fileRequests.add(body);
            response = [
              if (body['p_folder_id'] == fileFolder)
                {'id': 'diagram', 'title': fileTitle},
              if (body['p_folder_id'] == 'root' && copiedId != null)
                {'id': copiedId!, 'title': fileTitle},
            ];
          } else {
            expect(endpoint, 'list_academic_draft_folders');
            response = body['p_parent_id'] == null
                ? [
                    {'id': 'root', 'name': 'Fixture lectures'},
                    {'id': 'other', 'name': 'Other draft folder'},
                  ]
                : [
                    if (creates.isNotEmpty &&
                        body['p_parent_id'] == childParent)
                      {'id': 'child', 'name': childName},
                  ];
          }
          return http.Response(
            jsonEncode(response),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      ),
    ))!;
    addTearDown(() => tester.runAsync(client.dispose));
    await _pumpWorkspace(
      tester,
      locale: AppLocale.ar,
      textScale: 2,
      section: CourseWorkspaceSection.materials,
      role: UserRole.teachingAssistant,
      permissionCodes: {RolePermission.uploadMaterials.code},
      draftFolders: AcademicDraftFolderRepository(client),
      legacyDraftFixture: true,
    );
    await tester.tap(find.text(t.course_workspace.draft_folders));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fixture lectures'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.new_folder));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).hitTestable(), 'Week 01');
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(FilledButton, t.course_workspace.new_folder).last,
    );
    await tester.pumpAndSettle();
    expect(creates.single, {
      'p_course_id': 'course-123',
      'p_parent_id': 'root',
      'p_name': 'Week 01',
    });
    expect(find.text('Week 01'), findsOneWidget);
    expect(fileRequests, isEmpty);

    await tester.tap(find.text('Week 01'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.draft_files));
    await tester.pumpAndSettle();
    expect(fileRequests.single, {
      'p_course_id': 'course-123',
      'p_folder_id': 'child',
      'p_offset': 0,
      'p_limit': AcademicDraftFolderRepository.pageSize,
    });
    expect(find.text('Fixture diagram'), findsOneWidget);
    expect(find.text(t.course_workspace.upload_draft_image), findsOneWidget);

    await tester.tap(find.text(t.course_workspace.upload_draft_image));
    await tester.pumpAndSettle();
    expect(find.text(t.course_workspace.choose_draft_image), findsOneWidget);
    final upload = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, t.academic.upload),
    );
    expect(upload.onPressed, isNull);
    await tester.tap(find.text(t.shared.cancel));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(t.navigation.more).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.rename_draft).last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).hitTestable(),
      'New diagram title',
    );
    await tester.tap(
      find.widgetWithText(FilledButton, t.course_workspace.rename_draft),
    );
    await tester.pumpAndSettle();
    expect(renames.single['p_folder_id'], 'child');
    expect(renames.single['p_expected_title'], 'Fixture diagram');
    expect(find.text('New diagram title'), findsOneWidget);

    await tester.tap(find.byTooltip(t.navigation.more).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.draft_move).last);
    await tester.pumpAndSettle();
    final moveHere = find.widgetWithText(
      FilledButton,
      t.course_workspace.draft_move_here,
    );
    expect(tester.widget<FilledButton>(moveHere).onPressed, isNull);
    final picker = find.ancestor(
      of: find.text(t.course_workspace.draft_move_destination),
      matching: find.byType(AlertDialog),
    );
    Finder inPicker(Finder child) =>
        find.descendant(of: picker, matching: child);
    final destinationList = find.descendant(
      of: inPicker(find.byType(ListView)),
      matching: find.byType(Scrollable),
    );
    final otherFolder = inPicker(find.text('Other draft folder'));
    await tester.scrollUntilVisible(
      otherFolder,
      100,
      scrollable: destinationList,
    );
    await tester.pumpAndSettle();
    await tester.tap(otherFolder.hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(moveHere);
    await tester.pumpAndSettle();
    expect(moves.single, {
      'p_course_id': 'course-123',
      'p_file_id': 'diagram',
      'p_expected_folder_id': 'child',
      'p_destination_id': 'other',
    });
    expect(find.text('New diagram title'), findsNothing);

    await tester.tap(find.text(t.shared.close).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(t.navigation.more).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.rename_draft).last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).hitTestable(),
      'New folder name',
    );
    await tester.tap(
      find.widgetWithText(FilledButton, t.course_workspace.rename_draft),
    );
    await tester.pumpAndSettle();
    expect(renames.last['p_folder_id'], 'child');
    expect(renames.last['p_expected_name'], 'Week 01');
    expect(find.text('New folder name'), findsOneWidget);

    await tester.tap(find.byTooltip(t.navigation.more).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.draft_move).last);
    await tester.pumpAndSettle();
    await tester.tap(inPicker(find.text('Fixture lectures')));
    await tester.pumpAndSettle();
    expect(inPicker(find.text('New folder name')), findsNothing);
    expect(tester.widget<FilledButton>(moveHere).onPressed, isNull);
    await tester.tap(inPicker(find.byTooltip(t.extracted.previous)));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      otherFolder,
      100,
      scrollable: destinationList,
    );
    await tester.pumpAndSettle();
    await tester.tap(otherFolder.hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(moveHere);
    await tester.pumpAndSettle();
    expect(moves.last, {
      'p_course_id': 'course-123',
      'p_folder_id': 'child',
      'p_expected_parent_id': 'root',
      'p_destination_id': 'other',
    });
    expect(find.text('New folder name'), findsOneWidget);

    await tester.tap(find.text(t.course_workspace.draft_files));
    await tester.pumpAndSettle();
    expect(find.text('New diagram title'), findsOneWidget);

    Future<void> copyToFixtureLectures() async {
      final menu = find.byTooltip(t.navigation.more).last;
      final fileList = find.descendant(
        of: find.byType(ListView).last,
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(menu, 100, scrollable: fileList);
      await tester.pumpAndSettle();
      await tester.tap(menu.hitTestable());
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.course_workspace.draft_copy).last);
      await tester.pumpAndSettle();
      await tester.tap(inPicker(find.text('Fixture lectures')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilledButton, t.course_workspace.draft_copy_here),
      );
      await tester.pumpAndSettle();
    }

    await copyToFixtureLectures();
    expect(find.text(t.resource_errors.server), findsOneWidget);
    await copyToFixtureLectures();
    expect(copies.length, 2);
    expect(copies.first, copies.last);
    expect(copies.last['p_source_folder_id'], 'other');
    expect(copies.last['p_destination_id'], 'root');
    expect(find.text('New diagram title'), findsOneWidget);

    await tester.tap(find.text(t.shared.close).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(t.navigation.more).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.draft_copy_folder).last);
    await tester.pumpAndSettle();
    expect(inPicker(find.text('Other draft folder')), findsNothing);
    await tester.tap(
      find.widgetWithText(FilledButton, t.course_workspace.draft_copy_here),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).hitTestable(),
      'Organization copy',
    );
    await tester.tap(
      find.widgetWithText(FilledButton, t.course_workspace.draft_copy_folder),
    );
    await tester.pumpAndSettle();
    final folderRequest = folderCopies.single;
    expect(folderRequest['p_source_id'], 'other');
    expect(folderRequest['p_destination_id'], isNull);
    expect(folderRequest['p_name'], 'Organization copy');
    expect(find.text('Organization copy'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bulk private archive and restore are reachable on narrow RTL', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final folders = <String, String>{'a': 'Folder A', 'b': 'Folder B'};
    final files = <String, String>{'x': 'Drawing A', 'y': 'Drawing B'};
    final archivedFolders = <String>{};
    final archivedFiles = <String>{};
    final writes = <Map<String, dynamic>>[];

    final client = (await tester.runAsync(
      () async => SupabaseClient(
        'http://localhost:56321',
        'test-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['p_course_id'], 'course-123');
          final endpoint = request.url.pathSegments.last;
          final isFile = endpoint.contains('_files');
          final entries = isFile ? files : folders;
          final archive = isFile ? archivedFiles : archivedFolders;
          final folderScope = body[isFile ? 'p_folder_id' : 'p_parent_id'];
          final Object response;
          if (endpoint.startsWith('set_academic_draft_')) {
            expect(folderScope, isFile ? 'a' : null);
            writes.add(body);
            final ids = (body['p_ids'] as List).cast<String>();
            if (body['p_archived'] == true) {
              archive.addAll(ids);
            } else {
              archive.removeAll(ids);
            }
            response = ids.length;
          } else {
            expect(endpoint, startsWith('list_'));
            final showArchived = endpoint.startsWith('list_archived');
            response = [
              for (final entry in entries.entries)
                if ((isFile || folderScope == null) &&
                    archive.contains(entry.key) == showArchived)
                  {'id': entry.key, isFile ? 'title' : 'name': entry.value},
            ];
          }
          return http.Response(
            jsonEncode(response),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      ),
    ))!;
    addTearDown(() => tester.runAsync(client.dispose));
    await _pumpWorkspace(
      tester,
      locale: AppLocale.ar,
      textScale: 2,
      section: CourseWorkspaceSection.materials,
      role: UserRole.teachingAssistant,
      permissionCodes: {RolePermission.uploadMaterials.code},
      draftFolders: AcademicDraftFolderRepository(client),
      legacyDraftFixture: true,
    );
    await tester.tap(find.text(t.course_workspace.draft_folders));
    await tester.pumpAndSettle();

    Finder inDialog(Finder target) =>
        find.descendant(of: find.byType(AlertDialog).last, matching: target);
    Future<void> tapTop(Finder target) async {
      final scoped = inDialog(target);
      await tester.ensureVisible(scoped);
      await tester.pumpAndSettle();
      await tester.tap(scoped.hitTestable());
      await tester.pumpAndSettle();
    }

    Future<void> archiveAndRestore(String first, String second) async {
      await tapTop(find.byTooltip(t.course_workspace.draft_select_items));
      final archiveButton = find.widgetWithText(
        FilledButton,
        t.course_workspace.draft_archive_selected,
      );
      expect(
        tester.widget<FilledButton>(inDialog(archiveButton)).onPressed,
        isNull,
      );
      await tapTop(find.widgetWithText(CheckboxListTile, first));
      await tapTop(find.widgetWithText(CheckboxListTile, second));
      await tapTop(archiveButton);
      expect(inDialog(find.text(first)), findsNothing);
      expect(inDialog(find.text(second)), findsNothing);
      await tapTop(find.byTooltip(t.course_workspace.draft_show_archive));
      await tapTop(find.widgetWithText(CheckboxListTile, first));
      await tapTop(find.widgetWithText(CheckboxListTile, second));
      await tapTop(
        find.widgetWithText(
          FilledButton,
          t.course_workspace.draft_restore_selected,
        ),
      );
      expect(
        inDialog(find.text(t.course_workspace.draft_archive_empty)),
        findsOneWidget,
      );
      await tapTop(find.byTooltip(t.course_workspace.draft_show_active));
      expect(inDialog(find.text(first)), findsOneWidget);
      expect(inDialog(find.text(second)), findsOneWidget);
    }

    await archiveAndRestore('Folder A', 'Folder B');
    await tapTop(find.text('Folder A'));
    await tapTop(find.text(t.course_workspace.draft_files));
    await archiveAndRestore('Drawing A', 'Drawing B');
    expect(writes.map((write) => write['p_ids']), [
      ['a', 'b'],
      ['a', 'b'],
      ['x', 'y'],
      ['x', 'y'],
    ]);
    expect(writes.map((write) => write['p_archived']), [
      true,
      false,
      true,
      false,
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('material sizes distinguish bytes from missing metadata', (
    tester,
  ) async {
    SharedFileRecord material(String id, int? bytes) => SharedFileRecord(
      id: id,
      uploaderId: 'staff',
      title: id,
      path: 'course-123/staff/$id.pdf',
      fileType: SharedFileType.pdf,
      fileSizeBytes: bytes,
      downloadCount: 0,
      isPublic: true,
      createdAt: DateTime.utc(2026),
      courseId: 'course-123',
    );

    await _pumpWorkspace(
      tester,
      section: CourseWorkspaceSection.materials,
      materials: [
        material('Small handout', 94),
        material('Larger handout', 1536),
        material('Imported handout', null),
      ],
    );
    expect(find.text('Small handout'), findsOneWidget);
    expect(find.textContaining('94 B'), findsOneWidget);
    expect(find.textContaining('1.5 KiB'), findsOneWidget);
    expect(find.text('Imported handout'), findsOneWidget);
    expect(find.textContaining('0 KB'), findsNothing);
  });

  testWidgets(
    'student course attendance shows separate same-day session times',
    (tester) async {
      final requestParams = <Map<String, dynamic>>[];
      final client = (await tester.runAsync(
        () async => SupabaseClient(
          'http://localhost:56321',
          'test-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
          httpClient: MockClient((request) async {
            expect(
              request.url.pathSegments.last,
              'list_my_attendance_session_marks',
            );
            requestParams.add(jsonDecode(request.body) as Map<String, dynamic>);
            return http.Response(
              jsonEncode([
                {
                  'id': 'first',
                  'occurrence_date': '2026-11-16',
                  'status': 'present',
                  'start_time': '10:00:00',
                  'end_time': '11:00:00',
                },
                {
                  'id': 'second',
                  'occurrence_date': '2026-11-16',
                  'status': 'late',
                  'start_time': '13:00:00',
                  'end_time': '14:00:00',
                },
              ]),
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }),
        ),
      ))!;
      addTearDown(() => tester.runAsync(client.dispose));
      await _pumpWorkspace(
        tester,
        section: CourseWorkspaceSection.attendance,
        permissionCodes: {
          RolePermission.enrollCourses.code,
          RolePermission.viewAttendance.code,
        },
        studentRepository: AcademicRepository(client),
      );
      expect(requestParams, isEmpty);
      await tester.tap(find.text(t.course_workspace.scheduled_session));
      await tester.pumpAndSettle();
      expect(requestParams.single, {
        'p_course_id': 'course-123',
        'p_offset': 0,
        'p_limit': 50,
      });
      expect(find.textContaining('10:00 AM'), findsOneWidget);
      expect(find.textContaining('1:00 PM'), findsOneWidget);
      expect(find.text(t.attendance.present), findsOneWidget);
      expect(find.text(t.attendance.late), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final (width, locale, scale) in [
    (320.0, AppLocale.ar, 2.0),
    (1024.0, AppLocale.en, 1.0),
  ]) {
    testWidgets('scheduled attendance targets the selected occurrence at $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 900);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final payloads = <Map<String, dynamic>>[];
      final locationRequests = <String>[];
      final recipients = <String>[];
      final delayedLocation = Completer<void>();
      final mock = MockClient((request) async {
        if (request.method == 'GET') {
          expect(request.url.path, '/rest/v1/schedules');
          final query = request.url.queryParameters;
          expect(query['select'], 'room,building,professor_id');
          expect(query['course_id'], 'eq.course-123');
          final sessionId = query['id'];
          expect(sessionId, anyOf('eq.lab-a', 'eq.lab-b'));
          locationRequests.add(sessionId!);
          final firstLab = sessionId == 'eq.lab-a';
          final shouldDelay = !firstLab && locale == AppLocale.en;
          if (shouldDelay) await delayedLocation.future;
          return http.Response(
            firstLab
                ? '[{"room":"Lab 03","building":"Science Building","professor_id":"assigned-professor"}]'
                : shouldDelay
                ? '[{"room":"Lab 04","building":"Science Building","professor_id":"other-professor"}]'
                : '{"code":"42501","message":"forbidden"}',
            firstLab || shouldDelay ? 200 : 403,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }
        final parameters = jsonDecode(request.body) as Map<String, dynamic>;
        final endpoint = request.url.pathSegments.last;
        final rows = switch (endpoint) {
          'list_staff_attendance_sessions' => [
            {
              'schedule_id': 'lab-a',
              'schedule_type': 'lab',
              'section_name': 'Academic Group',
              'sub_section_name': 'B1',
              'start_time': '10:00:00',
              'end_time': '11:00:00',
              'can_mark': true,
            },
            {
              'schedule_id': 'lab-b',
              'schedule_type': 'lab',
              'section_name': 'Academic Group',
              'sub_section_name': 'B2',
              'start_time': '12:00:00',
              'end_time': '13:00:00',
              'can_mark': false,
            },
          ],
          'list_staff_attendance_session_marks' => [
            {
              'student_id': 'synthetic-student',
              'full_name': 'Synthetic Learner',
              'full_name_ar': 'طالب تجريبي',
              'status': payloads.isEmpty ? 'present' : 'late',
              'revision': payloads.isEmpty ? 4 : 5,
            },
          ],
          'save_staff_attendance_session_mark' => [
            {'status': 'late', 'revision': 5},
          ],
          _ => throw StateError('Unexpected attendance endpoint: $endpoint'),
        };
        if (endpoint == 'save_staff_attendance_session_mark') {
          payloads.add(parameters);
        }
        return http.Response(
          jsonEncode(rows),
          200,
          request: request,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });
      final client = (await tester.runAsync(
        () async => SupabaseClient(
          'http://localhost:56321',
          'test-key',
          httpClient: mock,
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        ),
      ))!;
      addTearDown(() => tester.runAsync(client.dispose));
      await _pumpWorkspace(
        tester,
        locale: locale,
        textScale: scale,
        section: CourseWorkspaceSection.attendance,
        role: UserRole.teachingAssistant,
        permissionCodes: {
          RolePermission.manageAttendance.code,
          if (locale == AppLocale.en) RolePermission.accessMessaging.code,
        },
        canMessage: (peerId) async {
          recipients.add(peerId);
          return peerId == 'assigned-professor';
        },
        attendanceRepository: StaffAttendanceRepository(client),
      );
      await tester.tap(find.text(t.course_workspace.scheduled_session));
      await tester.pumpAndSettle();
      final picker = find.byKey(const ValueKey('attendance-session-picker'));
      expect(picker, findsOneWidget);
      expect(locationRequests, isEmpty);
      final status = find.byType(DropdownButton<String>).last;
      await tester.tap(picker);
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('B2').last);
      await tester.pumpAndSettle();
      expect(tester.widget<DropdownButton<String>>(status).onChanged, isNull);
      expect(find.text('Lab 03 · Science Building'), findsNothing);
      expect(find.text(t.course_workspace.session_not_started), findsOneWidget);
      await tester.tap(picker);
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('B1').last);
      await tester.pumpAndSettle();
      expect(
        find.text(locale == AppLocale.ar ? 'طالب تجريبي' : 'Synthetic Learner'),
        findsOneWidget,
      );
      expect(find.text('Lab 03 · Science Building'), findsOneWidget);
      expect(locationRequests, ['eq.lab-b', 'eq.lab-a']);
      delayedLocation.complete();
      await tester.pumpAndSettle();
      expect(find.text('Lab 03 · Science Building'), findsOneWidget);
      expect(find.text('Lab 04 · Science Building'), findsNothing);
      expect(
        recipients,
        locale == AppLocale.en ? ['assigned-professor'] : isEmpty,
      );
      expect(
        find.text(t.course_workspace.message_session_professor),
        locale == AppLocale.en ? findsOneWidget : findsNothing,
      );
      await tester.ensureVisible(status);
      await tester.pumpAndSettle();
      await tester.tap(status.hitTestable());
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.attendance.late).last);
      await tester.pumpAndSettle();
      expect(payloads.single, {
        'p_schedule_id': 'lab-a',
        'p_occurrence_date': matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')),
        'p_student_id': 'synthetic-student',
        'p_expected_revision': 4,
        'p_status': 'late',
      });
      expect(tester.widget<DropdownButton<String>>(status).value, 'late');
      expect(tester.takeException(), isNull);
    });
  }

  for (final transition in ['none', 'college', 'roundtrip']) {
    testWidgets('attendance menu belongs to $transition context', (
      tester,
    ) async {
      var writes = 0;
      final client = (await tester.runAsync(() async {
        final client = SupabaseClient(
          'http://localhost:56321',
          'test-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
          httpClient: MockClient((request) async {
            expect(request.method, 'PATCH');
            expect(request.url.path, endsWith('/attendance'));
            expect(jsonDecode(request.body), {'status': 'absent'});
            expect(request.url.queryParameters['status'], 'eq.present');
            expect(request.url.queryParameters['select'], 'id');
            writes++;
            return http.Response(
              '[{"id":"recorded-attendance"}]',
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }),
        );
        await client.auth.setInitialSession(
          jsonEncode({
            'access_token': 'test-token',
            'token_type': 'bearer',
            'user': {
              'id': 'course-workspace-test-user',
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
      final identity = _FixtureAuth(
        _auth(
          role: UserRole.professor,
          permissionCodes: {RolePermission.manageAttendance.code},
        ),
      );
      await _pumpWorkspace(
        tester,
        section: CourseWorkspaceSection.attendance,
        identity: identity,
        attendanceRepository: StaffAttendanceRepository(client),
      );
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      if (transition != 'none') {
        identity.changeCollege();
        if (transition == 'roundtrip') identity.restoreCollege();
        await tester.pumpAndSettle();
      }
      final oldOption = find.text(t.attendance.absent);
      if (oldOption.evaluate().isNotEmpty) {
        await tester.tap(oldOption.last);
        await tester.runAsync(() async {
          await Future<void>.delayed(Duration.zero);
        });
        await tester.pumpAndSettle();
      }
      expect(writes, transition == 'none' ? 1 : 0);
      if (transition != 'none') {
        expect(find.text(t.attendance.absent), findsNothing);
        // A fresh, authorized menu must still submit through the real repository.
        await tester.tap(find.byType(DropdownButton<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.attendance.absent).last);
        await tester.runAsync(() async {
          await Future<void>.delayed(Duration.zero);
        });
        await tester.pumpAndSettle();
        expect(writes, 1);
      }
      expect(tester.takeException(), isNull);
    });
  }
  for (final (transition, statusCode) in [
    for (final transition in ['none', 'college', 'roundtrip'])
      for (final statusCode in [200, 403]) (transition, statusCode),
  ]) {
    final changeScope = transition != 'none';
    testWidgets(
      'attendance completion owns $transition context with HTTP $statusCode',
      (tester) async {
        final response = Completer<http.Response>();
        final requestStarted = Completer<http.Request>();
        final client = (await tester.runAsync(() async {
          final client = SupabaseClient(
            'http://localhost:56321',
            'test-key',
            authOptions: const AuthClientOptions(autoRefreshToken: false),
            httpClient: MockClient((request) async {
              expect(request.method, 'PATCH');
              expect(request.url.path, endsWith('/attendance'));
              expect(jsonDecode(request.body), {'status': 'absent'});
              expect(request.url.queryParameters['status'], 'eq.present');
              expect(request.url.queryParameters['select'], 'id');
              requestStarted.complete(request);
              return response.future;
            }),
          );
          await client.auth.setInitialSession(
            jsonEncode({
              'access_token': 'test-token',
              'token_type': 'bearer',
              'user': {
                'id': 'course-workspace-test-user',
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
        final identity = _FixtureAuth(
          _auth(
            role: UserRole.professor,
            permissionCodes: {RolePermission.manageAttendance.code},
          ),
        );
        var rosterLoads = 0;
        await _pumpWorkspace(
          tester,
          section: CourseWorkspaceSection.attendance,
          onAttendanceLoad: () => rosterLoads++,
          identity: identity,
          attendanceRepository: StaffAttendanceRepository(client),
        );
        await tester.tap(find.byType(DropdownButton<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.attendance.absent).last);
        await tester.pump();
        final request = await tester.runAsync(() => requestStarted.future);
        if (changeScope) {
          identity.changeCollege();
          if (transition == 'roundtrip') identity.restoreCollege();
          await tester.pump();
        }
        response.complete(
          http.Response(
            statusCode == 200
                ? '[{"id":"recorded-attendance"}]'
                : jsonEncode({'code': '42501', 'message': 'Fixture denial'}),
            statusCode,
            request: request,
            headers: {'content-type': 'application/json'},
          ),
        );
        await tester.runAsync(() async {
          await Future<void>.delayed(Duration.zero);
        });
        await tester.pumpAndSettle();
        expect(
          find.text(t.academic.error),
          !changeScope && statusCode == 403 ? findsOneWidget : findsNothing,
        );
        expect(rosterLoads, !changeScope && statusCode == 200 ? 2 : 1);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final width in [390.0, 1200.0]) {
    testWidgets('course sections navigate and retain context at $width px', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await _pumpWorkspace(tester);
      expect(find.widgetWithText(ChoiceChip, 'Assignments'), findsNothing);
      expect(find.widgetWithText(ChoiceChip, 'Groups'), findsNothing);
      final materials = find.widgetWithText(
        ChoiceChip,
        t.course_workspace.materials,
      );
      await tester.ensureVisible(materials);
      await tester.tap(materials);
      await tester.pumpAndSettle();
      expect(find.text('BIO101 · Biology'), findsOneWidget);
      expect(find.text('An introduction to biology.'), findsNothing);
      final overview = find.text('Overview').first;
      await tester.ensureVisible(overview);
      await tester.tap(overview);
      await tester.pumpAndSettle();
      expect(find.text('An introduction to biology.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('workspace overview renders source-backed course identity', (
    tester,
  ) async {
    await _pumpWorkspace(tester);
    expect(find.text('BIO101'), findsWidgets);
    expect(find.text('Biology'), findsOneWidget);
    expect(find.text('3 Credits'), findsOneWidget);
    expect(find.text('An introduction to biology.'), findsOneWidget);
  });

  testWidgets('course announcements show a truthful empty state', (
    tester,
  ) async {
    await _pumpWorkspace(tester, section: CourseWorkspaceSection.posts);
    expect(find.text('There are no course announcements yet.'), findsOneWidget);
  });

  testWidgets('unsupported assignments remain visibly unavailable', (
    tester,
  ) async {
    await _pumpWorkspace(tester, section: CourseWorkspaceSection.assignments);
    expect(find.widgetWithText(ChoiceChip, 'Assignments'), findsNothing);
    expect(
      find.text('This course area is not available in the current release.'),
      findsOneWidget,
    );
  });

  testWidgets('teaching staff only see implemented and authorized tools', (
    tester,
  ) async {
    await _pumpWorkspace(
      tester,
      role: UserRole.professor,
      permissionCodes: {
        RolePermission.viewProfile.code,
        RolePermission.manageGrades.code,
        RolePermission.manageAttendance.code,
        RolePermission.uploadMaterials.code,
        RolePermission.manageGroups.code,
        RolePermission.manageTAs.code,
      },
    );
    expect(find.widgetWithText(ChoiceChip, 'Grades'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'People'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Groups'), findsNothing);
    expect(find.widgetWithText(ChoiceChip, 'Assignments'), findsNothing);
    expect(find.widgetWithText(ChoiceChip, 'Attendance'), findsOneWidget);
  });

  testWidgets('staff attendance shows the scoped enrolled roster', (
    tester,
  ) async {
    await _pumpWorkspace(
      tester,
      role: UserRole.professor,
      section: CourseWorkspaceSection.attendance,
      permissionCodes: {
        RolePermission.viewProfile.code,
        RolePermission.manageAttendance.code,
      },
    );
    expect(find.text('Test Student'), findsOneWidget);
    expect(find.text(t.attendance.present), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TA does not get group management or automatic grade rights', (
    tester,
  ) async {
    await _pumpWorkspace(
      tester,
      role: UserRole.teachingAssistant,
      permissionCodes: {
        RolePermission.viewProfile.code,
        RolePermission.manageAttendance.code,
        RolePermission.uploadMaterials.code,
      },
    );
    expect(find.widgetWithText(ChoiceChip, 'People'), findsNothing);
    expect(find.widgetWithText(ChoiceChip, 'Groups'), findsNothing);
    // This entry may resolve delegated marks; the server decides per course.
    expect(find.widgetWithText(ChoiceChip, 'Grades'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Assignments'), findsNothing);
  });

  testWidgets('student grade deep-link cannot fetch the staff workspace', (
    tester,
  ) async {
    await _pumpWorkspace(tester, section: CourseWorkspaceSection.grades);
    expect(find.widgetWithText(ChoiceChip, 'Grades'), findsNothing);
    expect(
      find.text('This course area is not available in the current release.'),
      findsOneWidget,
    );
  });

  for (final locale in [AppLocale.en, AppLocale.ar]) {
    testWidgets(
      'course workspace remains usable at 320 pixels and 200 percent text $locale',
      (tester) async {
        tester.view.physicalSize = const Size(320, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await _pumpWorkspace(tester, locale: locale, textScale: 2);
        expect(find.text('An introduction to biology.'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Arabic course name is selected when Arabic is active', (
    tester,
  ) async {
    await _pumpWorkspace(tester, locale: AppLocale.ar);
    expect(find.text('الأحياء'), findsOneWidget);
  });

  testWidgets(
    'Arabic workspace keeps English course descriptions left-to-right',
    (tester) async {
      await _pumpWorkspace(tester, locale: AppLocale.ar);
      final description = tester.widget<Text>(
        find.text('An introduction to biology.'),
      );
      expect(description.textDirection, TextDirection.ltr);
    },
  );

  testWidgets('inaccessible course shows a safe unavailable state', (
    tester,
  ) async {
    await _pumpWorkspace(tester, courseAllowed: false);
    expect(
      find.text('This course is unavailable or you do not have access.'),
      findsOneWidget,
    );
    expect(find.text('An introduction to biology.'), findsNothing);
  });

  test('Files is merged into the Materials workspace destination', () {
    expect(CourseWorkspaceSectionX.contains('files'), isFalse);
    expect(CourseWorkspaceSectionX.contains('materials'), isTrue);
  });

  testWidgets('Courses root renders enrolled course data', (tester) async {
    LocaleSettings.setLocale(AppLocale.en);
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(() => _FixtureAuth(_auth())),
            courseCatalogProvider.overrideWith((ref, profileId) async {
              expect(profileId, 'course-workspace-test-user');
              return CourseCatalogState(
                courses: [_course()],
                enrolledCourseIds: {'course-123'},
                workspaceCourseIds: {'course-123'},
                showCatalog: true,
              );
            }),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const CoursesScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('My Courses'), findsOneWidget);
    expect(find.text('Biology'), findsOneWidget);
    expect(find.text('3 Credits'), findsOneWidget);
  });
}
