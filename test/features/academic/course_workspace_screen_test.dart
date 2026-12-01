import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';
import 'package:horus/features/academic/data/repositories/course_material_audience_repository.dart';
import 'package:horus/features/academic/domain/course_material_audience.dart';
import 'package:horus/features/academic/presentation/providers/course_workspace_provider.dart';
import 'package:horus/features/academic/presentation/screens/course_workspace_screen.dart';
import 'package:horus/features/academic/presentation/widgets/course_draft_upload_dialog.dart';
import 'package:horus/features/academic/presentation/providers/course_catalog_provider.dart';
import 'package:horus/features/academic/presentation/screens/courses_screen.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

class _FixtureMaterials implements CourseMaterialAudienceRepository {
  _FixtureMaterials({required this.hasFolders, this.writable = false});

  final bool writable;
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
    expect(search, '');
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

  final bool hasFolders;
  String title = 'Reading notes';
  ({String query, CourseMaterialSort sort, CourseMaterialKind kind})?
  lastFileSearch;
  bool archived = false;
  bool rootArchived = false;
  bool removed = false;
  String placement = 'week-1';
  String weekOneName = 'Week one';
  AcademicDraftFileCopy? copy;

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
      ],
      _ => const <CourseMaterialFolder>[],
    };
    return [
      ...baseline,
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
        (id: 'note-1', title: title, mime: 'text/plain'),
      if (copy case final saved? when saved.destinationId == folderId)
        (id: saved.copyId, title: title, mime: 'text/plain'),
    ];
  }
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

  @override
  AuthState build() => value;

  void signOutForTest() => state = const AuthState();
}

AuthState _auth({bool managesMaterials = false}) {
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
      roles: [managesMaterials ? UserRole.professor : UserRole.student],
      isActive: true,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: {
      RolePermission.viewProfile.code,
      RolePermission.enrollCourses.code,
      if (managesMaterials) RolePermission.uploadMaterials.code,
    },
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
  CourseWorkspaceSection section = CourseWorkspaceSection.overview,
  bool courseAllowed = true,
  bool hasMaterialFolders = false,
  _FixtureMaterials? materials,
  AcademicDraftFolderRepository? renameRepository,
}) async {
  await tester.runAsync(
    () => LocaleSettings.setLocale(locale, listenToDeviceLocale: false),
  );
  final initialPath = section == CourseWorkspaceSection.overview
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
            builder: (context, state) => CourseWorkspaceScreen(
              courseId: state.pathParameters['courseId']!,
              section: CourseWorkspaceSectionX.parse(
                state.pathParameters['section'],
              ),
            ),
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
          if (renameRepository != null)
            academicDraftFolderRepositoryProvider.overrideWithValue(
              renameRepository,
            ),
          courseMaterialAudienceRepositoryProvider.overrideWithValue(
            materials ?? _FixtureMaterials(hasFolders: hasMaterialFolders),
          ),
          authControllerProvider.overrideWith(
            () => _FixtureAuth(
              _auth(managesMaterials: materials?.writable == true),
            ),
          ),
          courseWorkspaceCourseProvider.overrideWith((ref, courseId) async {
            expect(courseId, 'course-123');
            return courseAllowed ? _course() : null;
          }),
          courseWorkspaceScheduleProvider.overrideWith((ref, courseId) async {
            expect(courseId, 'course-123');
            return const [];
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
            return const [];
          }),
          courseWorkspaceExamsProvider.overrideWith((ref, courseId) async {
            expect(courseId, 'course-123');
            return const [];
          }),
        ],
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          locale: locale.flutterLocale,
          routerConfig: router,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('material filters use the current folder and background query', (
    tester,
  ) async {
    final materials = _FixtureMaterials(hasFolders: true);
    await _pumpWorkspace(
      tester,
      section: CourseWorkspaceSection.materials,
      materials: materials,
    );
    await tester.tap(find.text('Handouts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Week one'));
    await tester.pumpAndSettle();
    expect(find.text('Reading notes'), findsOneWidget);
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
    await tester.tap(find.text(t.shared.back));
    await tester.pumpAndSettle();
    expect(materials.lastFileSearch, (
      query: '',
      sort: CourseMaterialSort.recent,
      kind: CourseMaterialKind.all,
    ));
  });

  testWidgets('staff must choose a real audience before creating a root', (
    tester,
  ) async {
    final materials = _FixtureMaterials(hasFolders: true, writable: true);
    await _pumpWorkspace(
      tester,
      section: CourseWorkspaceSection.materials,
      materials: materials,
    );
    await tester.tap(find.text(t.course_workspace.new_folder));
    await tester.pumpAndSettle();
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

  testWidgets(
    'staff create nested folders without overriding the parent audience',
    (tester) async {
      final materials = _FixtureMaterials(hasFolders: true, writable: true);
      await _pumpWorkspace(
        tester,
        section: CourseWorkspaceSection.materials,
        materials: materials,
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

  testWidgets('direct upload is offered inside the selected writable folder', (
    tester,
  ) async {
    final materials = _FixtureMaterials(hasFolders: true, writable: true);
    await _pumpWorkspace(
      tester,
      section: CourseWorkspaceSection.materials,
      materials: materials,
    );
    expect(find.text(t.course_workspace.draft_folders), findsNothing);
    expect(find.text(t.course_workspace.new_folder), findsOneWidget);
    await tester.tap(find.text('Handouts'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(t.course_workspace.upload_material));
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
  });

  testWidgets('direct file replacement opens a dialog for the selected file', (
    tester,
  ) async {
    final materials = _FixtureMaterials(hasFolders: true, writable: true);
    await _pumpWorkspace(
      tester,
      section: CourseWorkspaceSection.materials,
      materials: materials,
      renameRepository: _FixtureFileRepository(materials),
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
      materials: materials,
      renameRepository: _FixtureFileRepository(materials),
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
      materials: materials,
      renameRepository: repo,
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
        materials: materials,
        renameRepository: _FixtureFileRepository(materials),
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
      await tester.tap(
        find.byTooltip(t.course_workspace.material_restore_file),
      );
      await tester.pumpAndSettle();
      expect(materials.archived, isFalse);
      expect(find.text(t.course_workspace.draft_archive_empty), findsOneWidget);
      await tester.tap(find.text(t.shared.close).last);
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
      materials: materials,
      renameRepository: _FixtureFileRepository(materials),
    );
    await tester.tap(find.text('Handouts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Week one'));
    await tester.pumpAndSettle();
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

    await tester.tap(find.text(t.shared.back));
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

  testWidgets('direct folder rename keeps the same folder open', (
    tester,
  ) async {
    final materials = _FixtureMaterials(hasFolders: true, writable: true);
    await _pumpWorkspace(
      tester,
      section: CourseWorkspaceSection.materials,
      materials: materials,
      renameRepository: _FixtureFileRepository(materials),
    );
    await tester.tap(find.text('Handouts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Week one'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(t.navigation.more));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.rename_draft));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Reviewed week');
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
        materials: materials,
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
        materials: materials,
        renameRepository: _FixtureFileRepository(materials),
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
      await tester.tap(find.text(t.shared.close));
      await tester.pumpAndSettle();
      expect(find.text('Handouts'), findsOneWidget);
    },
  );

  testWidgets('direct removal requires explicit confirmation', (tester) async {
    final materials = _FixtureMaterials(hasFolders: true, writable: true);
    await _pumpWorkspace(
      tester,
      section: CourseWorkspaceSection.materials,
      materials: materials,
      renameRepository: _FixtureFileRepository(materials),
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
    expect(find.byTooltip(t.course_workspace.upload_material), findsNothing);
    await tester.tap(find.byTooltip(t.course_workspace.open_material));
    await tester.pumpAndSettle();
    expect(find.text(t.course_workspace.download_material), findsOneWidget);
    await tester.tapAt(const Offset(5, 10));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.shared.back));
    await tester.pumpAndSettle();
    expect(find.text('Reading notes'), findsNothing);
    expect(find.text('Week one'), findsOneWidget);
    await tester.tap(find.text('Week one'));
    await tester.pumpAndSettle();
    expect(find.text('Reading notes'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(CourseWorkspaceScreen)),
    );
    (container.read(authControllerProvider.notifier) as _FixtureAuth)
        .signOutForTest();
    await tester.pumpAndSettle();
    expect(find.text('Handouts'), findsNothing);
    expect(find.text('Reading notes'), findsNothing);
    expect(find.byTooltip(t.course_workspace.open_material), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final width in [390.0, 1200.0]) {
    testWidgets('course sections navigate and retain context at $width px', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await _pumpWorkspace(tester);
      final assignments = find.text('Assignments').first;
      await tester.ensureVisible(assignments);
      await tester.tap(assignments);
      await tester.pumpAndSettle();
      expect(
        find.text('This course area is not available in the current release.'),
        findsOneWidget,
      );
      expect(find.text('BIO101 · Biology'), findsOneWidget);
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
    expect(find.text('Assignments'), findsWidgets);
    expect(
      find.text('This course area is not available in the current release.'),
      findsOneWidget,
    );
  });

  testWidgets('Arabic course name is selected when Arabic is active', (
    tester,
  ) async {
    await _pumpWorkspace(tester, locale: AppLocale.ar);
    expect(find.text('الأحياء'), findsOneWidget);
  });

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
