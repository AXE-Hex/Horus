import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_video_checkpoints.dart'
    show AcademicDraftVideoCheckpoints;
import 'package:horus/features/academic/data/repositories/academic_draft_video_repository.dart';
import 'package:horus/features/academic/presentation/widgets/course_draft_upload_dialog.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthClientOptions, SupabaseClient, User;
// ignore: depend_on_referenced_packages
import 'package:yet_another_json_isolate/yet_another_json_isolate.dart';

import '../../support/supabase_session.dart';
import 'academic_draft_video_repository_test.dart'
    show chunkBytes, owner, uploadPath;
import 'course_file_repository_test.dart' show response;

const _title = 'Private lecture draft';

class _Identity extends AuthController {
  @override
  AuthState build() => _actor(owner);

  void changeUser(String id) => state = _actor(id);

  AuthState _actor(String id) => AuthState(
    user: User(
      id: id,
      aud: 'authenticated',
      appMetadata: const {},
      userMetadata: const {},
      createdAt: '2026-01-01T00:00:00Z',
    ),
    profile: ProfileModel(
      id: id,
      email: 'uploader@example.invalid',
      fullName: 'Fixture uploader',
      roles: const [UserRole.professor],
      collegeId: 'fixture-college',
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: {RolePermission.uploadMaterials.code},
  );
}

class _TestJsonCodec extends YAJsonIsolate {
  @override
  Future<Object?> decode(String json) async => jsonDecode(json);

  @override
  Future<String> encode(Object? value) async => jsonEncode(value);

  @override
  Future<void> dispose() async {}
}

class _VideoPicker extends FileSelectorPlatform {
  final _video = XFile.fromData(
    Uint8List(chunkBytes + 9),
    name: 'lecture.mp4',
    path: 'lecture.mp4',
    mimeType: 'video/mp4',
  );

  @override
  Future<XFile?> openFile({
    List<XTypeGroup>? acceptedTypeGroups,
    String? initialDirectory,
    String? confirmButtonText,
  }) async => _video;
}

class _Server {
  final releaseChunk = Completer<void>();
  final reservations = <String>[];
  final finalized = <String>[];
  final discarded = <String>[];
  final committedOffsets = <int>[];
  int begins = 0;
  int terminations = 0;
  int offset = 0;
  bool waitingForPause = false;

  Future<http.Response> api(http.Request request) async {
    if (request.url.path.endsWith('/reserve_academic_draft_upload')) {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      reservations.add(body['p_file_id'] as String);
      expect(body['p_title'], _title);
      return response(request, false);
    }
    expect(request.url.path, '/functions/v1/academic-draft-upload');
    final payload =
        jsonDecode(Uri.decodeComponent(request.headers['x-horus-upload']!))
            as Map<String, dynamic>;
    final id = payload['fileId'] as String;
    switch (request.headers['x-horus-upload-action']) {
      case 'finish-video':
        expect(offset, chunkBytes + 9);
        finalized.add(id);
      case 'discard-video':
        expect(terminations, 1);
        discarded.add(id);
      default:
        fail('Unexpected upload action');
    }
    return response(request, {'id': id});
  }

  Future<http.Response> storage(http.Request request) async {
    if (request.method == 'POST') {
      begins++;
      return http.Response('', 201, headers: {'location': '$uploadPath/id'});
    }
    expect(request.url.path, '$uploadPath/id');
    if (request.method == 'HEAD') {
      return http.Response('', 200, headers: {'upload-offset': '$offset'});
    }
    if (request.method == 'DELETE') {
      expect(request.bodyBytes, isEmpty);
      expect(request.headers['tus-resumable'], '1.0.0');
      terminations++;
      return http.Response('', 204);
    }
    expect(request.method, 'PATCH');
    expect(request.headers['upload-offset'], '$offset');
    if (offset == chunkBytes && !waitingForPause) {
      waitingForPause = true;
      await releaseChunk.future;
    } else {
      committedOffsets.add(offset);
      offset += request.bodyBytes.length;
    }
    return http.Response('', 204, headers: {'upload-offset': '$offset'});
  }
}

Future<void> _waitFor(
  WidgetTester tester,
  String transition,
  bool Function() condition,
) async {
  // All file selection and transfer boundaries are controlled in this test.
  // Advancing widget time keeps async work independent of runner scheduling.
  for (var frame = 0; frame < 1000 && !condition(); frame++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
  expect(condition(), isTrue, reason: transition);
}

Future<(_Identity, _Server)> _parkUpload(
  WidgetTester tester, {
  bool restart = false,
}) async {
  final server = _Server();
  final transport = MockClient(server.storage);
  addTearDown(transport.close);
  addTearDown(() {
    if (!server.releaseChunk.isCompleted) server.releaseChunk.complete();
  });
  final codec = _TestJsonCodec();
  addTearDown(codec.dispose);
  final client = (await tester.runAsync(() async {
    final client = SupabaseClient(
      'http://localhost:54321',
      'test-public-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient(server.api),
      isolate: codec,
    );
    await restoreTestSession(client, owner);
    return client;
  }))!;
  addTearDown(() => tester.runAsync(client.dispose));
  final picker = FileSelectorPlatform.instance;
  FileSelectorPlatform.instance = _VideoPicker();
  addTearDown(() => FileSelectorPlatform.instance = picker);

  FlutterSecureStorage.setMockInitialValues({});
  final origin = Uri.parse('http://localhost:54321');
  Widget application(_Identity identity) => ProviderScope(
    key: ObjectKey(identity),
    overrides: [
      authControllerProvider.overrideWith(() => identity),
      academicDraftVideoRepositoryProvider.overrideWithValue(
        AcademicDraftVideoRepository(
          client,
          transport,
          origin: origin,
          publicKey: 'test-public-key',
          checkpoints: restart ? AcademicDraftVideoCheckpoints(origin) : null,
        ),
      ),
    ],
    child: MaterialApp(
      home: Scaffold(
        body: Consumer(
          builder: (context, ref, _) => Row(
            children: [
              for (final (label, course, folder) in [
                ('Folder A', 'course', 'folder-a'),
                ('Folder B', 'course', 'folder-b'),
                ('Other course', 'other-course', 'folder-a'),
              ])
                TextButton(
                  onPressed: () {
                    final scope = ref.read(authenticatedUiScopeProvider);
                    showDialog<void>(
                      context: context,
                      builder: (_) => CourseDraftUploadDialog(
                        courseId: course,
                        folderId: folder,
                        scope: scope,
                        kind: CourseDraftUploadKind.video,
                      ),
                    );
                  },
                  child: Text(label),
                ),
            ],
          ),
        ),
      ),
    ),
  );
  var identity = _Identity();
  await tester.pumpWidget(application(identity));
  await _tap(tester, 'Folder A');
  await tester.enterText(find.byType(TextField), _title);
  await tester.tap(find.text(t.course_workspace.choose_draft_video));
  await _waitFor(
    tester,
    'the file picker completes',
    () => find.text('lecture.mp4').evaluate().isNotEmpty,
  );
  await tester.tap(find.text(t.academic.upload));
  await _waitFor(
    tester,
    'the first chunk is acknowledged, and the second request is in flight',
    () => server.waitingForPause,
  );
  await tester.tap(find.text(t.course_workspace.draft_video_pause));
  server.releaseChunk.complete();
  await _waitFor(
    tester,
    'the paused upload can be closed',
    () =>
        find.text(t.shared.close).evaluate().isNotEmpty &&
        tester
                .widget<TextButton>(
                  find.widgetWithText(TextButton, t.shared.close),
                )
                .onPressed !=
            null,
  );
  await _tap(tester, t.shared.close);
  expect(server.offset, chunkBytes);
  expect(server.finalized, isEmpty);
  if (restart) {
    await tester.pumpWidget(const SizedBox.shrink());
    identity = _Identity();
    await tester.pumpWidget(application(identity));
  }
  return (identity, server);
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('recreated app asks for the original file before resuming', (
    tester,
  ) async {
    final (_, server) = await _parkUpload(tester, restart: true);
    await _tap(tester, 'Folder B');
    expect(find.text(_title), findsNothing);
    await _tap(tester, t.shared.cancel);
    await _tap(tester, 'Folder A');
    expect(find.text(_title), findsOneWidget);
    final resume = find.widgetWithText(
      FilledButton,
      t.course_workspace.draft_video_resume,
    );
    expect(tester.widget<FilledButton>(resume).onPressed, isNull);
    await tester.tap(find.text(t.course_workspace.draft_video_reselect));
    await _waitFor(
      tester,
      'the original filename is displayed after it is selected again',
      () => find.text('lecture.mp4').evaluate().isNotEmpty,
    );
    await tester.tap(resume);
    await _waitFor(
      tester,
      'the resumed upload finalizes and closes',
      () => find.byType(CourseDraftUploadDialog).evaluate().isEmpty,
    );
    expect(server.begins, 1);
    expect(server.committedOffsets, [0, chunkBytes]);
    expect(server.finalized.single, server.reservations.first);
  });

  testWidgets('reopened folder resumes the same upload and clears on success', (
    tester,
  ) async {
    final (_, server) = await _parkUpload(tester);
    for (final other in ['Folder B', 'Other course']) {
      await _tap(tester, other);
      expect(find.text(_title), findsNothing);
      expect(find.text(t.course_workspace.draft_video_resume), findsNothing);
      await _tap(tester, t.shared.cancel);
    }
    await _tap(tester, 'Folder A');
    expect(find.text(_title), findsOneWidget);
    expect(find.text('lecture.mp4'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      chunkBytes / (chunkBytes + 9),
    );
    expect(
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'lecture.mp4'),
          )
          .onPressed,
      isNull,
    );
    await tester.tap(find.text(t.course_workspace.draft_video_resume));
    await _waitFor(
      tester,
      'the resumed upload finalizes and closes',
      () => find.byType(CourseDraftUploadDialog).evaluate().isEmpty,
    );
    await tester.pumpAndSettle();
    expect(server.begins, 1);
    expect(server.committedOffsets, [0, chunkBytes]);
    expect(server.reservations, [
      server.finalized.single,
      server.finalized.single,
    ]);
    await _tap(tester, 'Folder A');
    expect(find.text(_title), findsNothing);
  });

  testWidgets('account round trip while closed forgets the parked upload', (
    tester,
  ) async {
    final (identity, server) = await _parkUpload(tester);
    identity.changeUser('other-uploader');
    await tester.pump();
    identity.changeUser(owner);
    await tester.pump();
    await _tap(tester, 'Folder A');
    expect(find.text(_title), findsNothing);
    expect(find.text(t.course_workspace.draft_video_resume), findsNothing);
    expect(server.finalized, isEmpty);
    expect(server.discarded, isEmpty);
  });

  testWidgets('confirmed discard after reopen releases the parked upload', (
    tester,
  ) async {
    final (_, server) = await _parkUpload(tester);
    await _tap(tester, 'Folder A');
    final discard = t.course_workspace.draft_video_discard;
    await _tap(tester, discard);
    await tester.tap(find.widgetWithText(FilledButton, discard));
    await _waitFor(
      tester,
      'the discarded upload closes',
      () => find.byType(CourseDraftUploadDialog).evaluate().isEmpty,
    );
    await tester.pumpAndSettle();
    expect(server.discarded, server.reservations);
    expect(server.finalized, isEmpty);
    await _tap(tester, 'Folder A');
    expect(find.text(t.course_workspace.draft_video_resume), findsNothing);
  });
}
