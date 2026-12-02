import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/academic/data/repositories/course_file_repository.dart';
import 'package:horus/features/academic/presentation/widgets/course_file_actions.dart';
import 'package:horus/features/academic/presentation/widgets/course_video_preview.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, AuthClientOptions, User;

import 'package:video_player/video_player.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

class _Identity extends AuthController {
  @override
  AuthState build() => AuthState(
    user: User(
      id: 'file-actions-user',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-10-04T00:00:00Z',
    ),
    profile: ProfileModel(
      id: 'file-actions-user',
      email: 'fixture@example.invalid',
      fullName: 'File reader',
      roles: const [UserRole.student],
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: {RolePermission.enrollCourses.code},
  );

  void clear() => state = AuthState();
}

class _Files extends CourseFileRepository {
  _Files(super.client);

  Completer<Uri> pending = Completer<Uri>();
  int calls = 0;

  @override
  Future<Uri> accessUrl({
    required String courseId,
    required String fileId,
    bool download = false,
  }) {
    calls++;
    return pending.future;
  }

  @override
  Future<Uri> imagePreviewUrl({
    required String courseId,
    required String fileId,
  }) {
    expect((courseId, fileId), ('course', 'file'));
    calls++;
    return pending.future;
  }

  @override
  Future<Uri> videoPreviewUrl({
    required String courseId,
    required String fileId,
  }) {
    expect((courseId, fileId), ('course', 'file'));
    calls++;
    return pending.future;
  }
}

class _VideoDevice extends VideoPlayerPlatform {
  late final StreamController<VideoEvent> events;
  bool subscriptionCancelled = false;
  int created = 0;
  int released = 0;
  bool playing = false;
  Duration position = Duration.zero;

  @override
  Future<void> init() async {}

  @override
  Future<int?> create(DataSource source) async {
    expect(source.sourceType, DataSourceType.network);
    created++;
    events = StreamController<VideoEvent>(
      onListen: () => scheduleMicrotask(
        () => events.add(
          VideoEvent(
            eventType: VideoEventType.initialized,
            duration: const Duration(seconds: 10),
            size: const Size(640, 360),
          ),
        ),
      ),
      onCancel: () async {
        subscriptionCancelled = true;
      },
    );
    return 1;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int id) => events.stream;

  @override
  Future<void> dispose(int id) async {
    released++;
    playing = false;
    await events.close();
  }

  @override
  Future<void> setLooping(int id, bool looping) async {}

  @override
  Future<void> setVolume(int id, double volume) async {}

  @override
  Future<void> setPlaybackSpeed(int id, double speed) async {}

  @override
  Future<void> setMixWithOthers(bool value) async {}

  @override
  Future<void> play(int id) async => playing = true;

  @override
  Future<void> pause(int id) async => playing = false;

  @override
  Future<void> seekTo(int id, Duration value) async => position = value;

  @override
  Future<Duration> getPosition(int id) async => position;

  @override
  Widget buildView(int id) => const SizedBox.expand();
}

void main() {
  testWidgets('pending private image clears the title and image on logout', (
    tester,
  ) async {
    LocaleSettings.setLocale(AppLocale.en);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 700);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final client = (await tester.runAsync(
      () async => SupabaseClient(
        'http://localhost:54321',
        'test-public-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      ),
    ))!;
    final files = _Files(client);
    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(_Identity.new),
        courseFileRepositoryProvider.overrideWithValue(files),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await tester.runAsync(client.dispose);
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TranslationProvider(
          child: const MaterialApp(
            home: Scaffold(
              body: CourseFileActions(
                courseId: 'course',
                fileId: 'file',
                fileType: SharedFileType.image,
                title: 'Private diagram',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip(t.course_workspace.open_material));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.course_workspace.preview_image));
    await tester.pump(const Duration(milliseconds: 350));
    expect(files.calls, 1);
    expect(find.text('Private diagram'), findsOneWidget);
    (container.read(authControllerProvider.notifier) as _Identity).clear();
    files.pending.complete(Uri.parse('https://example.invalid/private-image'));
    await tester.pumpAndSettle();
    expect(find.text('Private diagram'), findsNothing);
    expect(find.byType(Image), findsNothing);
    expect(
      find.text(t.resource_errors.course_file_unavailable),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'private video retains one player in fullscreen and releases it on logout',
    (tester) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.ar));
      addTearDown(() => LocaleSettings.setLocaleSync(AppLocale.en));
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 700);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final device = _VideoDevice();
      final previousDevice = VideoPlayerPlatform.instance;
      VideoPlayerPlatform.instance = device;
      addTearDown(() => VideoPlayerPlatform.instance = previousDevice);

      final client = (await tester.runAsync(
        () async => SupabaseClient(
          'http://localhost:54321',
          'test-public-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        ),
      ))!;
      final files = _Files(client);
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(_Identity.new),
          courseFileRepositoryProvider.overrideWithValue(files),
          courseVideoControllerFactoryProvider.overrideWithValue(
            VideoPlayerController.networkUrl,
          ),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await tester.runAsync(client.dispose);
      });
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TranslationProvider(
            child: MaterialApp(
              locale: const Locale('ar'),
              supportedLocales: AppLocaleUtils.supportedLocales,
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(2)),
                child: child!,
              ),
              home: const Scaffold(
                body: CourseFileActions(
                  courseId: 'course',
                  fileId: 'file',
                  fileType: SharedFileType.video,
                  title: 'Private video fixture',
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.course_workspace.preview_video));
      await tester.pump(const Duration(milliseconds: 350));
      expect(files.calls, 1);
      expect(device.created, 0);
      files.pending.complete(
        Uri.parse('https://example.invalid/protected-video'),
      );
      await tester.pumpAndSettle();
      expect(device.created, 1);
      expect(find.byType(VideoPlayer), findsOneWidget);
      final play = find.byTooltip(t.messaging.media.play);
      await tester.ensureVisible(play);
      await tester.pumpAndSettle();
      await tester.tap(play);
      await tester.pumpAndSettle();
      expect(device.playing, isTrue);
      final slider = find.byType(Slider);
      await tester.ensureVisible(slider);
      await tester.pumpAndSettle();
      await tester.tap(slider);
      await tester.pumpAndSettle();
      expect(device.position, greaterThan(Duration.zero));
      final fullscreen = find.byTooltip(t.messaging.media.fullscreen);
      await tester.ensureVisible(fullscreen);
      await tester.pumpAndSettle();
      await tester.tap(fullscreen);
      await tester.pumpAndSettle();
      expect(
        find.byTooltip(t.course_workspace.video_exit_fullscreen),
        findsOneWidget,
      );
      expect(device.created, 1);

      (container.read(authControllerProvider.notifier) as _Identity).clear();
      await tester.pumpAndSettle();
      expect(find.byType(VideoPlayer), findsNothing);
      expect(find.text('Private video fixture'), findsNothing);
      await tester.pump();
      expect(device.subscriptionCancelled, isTrue);
      expect(device.released, 1);
      expect(device.playing, isFalse);
      expect(
        find.text(t.resource_errors.course_file_unavailable),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  for (final switchIdentity in [false, true]) {
    testWidgets(
      'pending access recovers safely; identity switch=$switchIdentity',
      (tester) async {
        LocaleSettings.setLocale(AppLocale.en);
        final client = await tester.runAsync(
          () async => SupabaseClient(
            'http://localhost:54321',
            'test-public-key',
            authOptions: const AuthClientOptions(autoRefreshToken: false),
          ),
        );
        final files = _Files(client!);
        final container = ProviderContainer(
          overrides: [
            authControllerProvider.overrideWith(_Identity.new),
            courseFileRepositoryProvider.overrideWithValue(files),
          ],
        );
        addTearDown(() async {
          container.dispose();
          await tester.runAsync(client.dispose);
        });
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TranslationProvider(
              child: const MaterialApp(
                home: Scaffold(
                  body: CourseFileActions(courseId: 'course', fileId: 'file'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.byTooltip(t.course_workspace.open_material));
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.course_workspace.open_material).last);
        await tester.pump();
        expect(files.calls, 1);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        if (switchIdentity) {
          (container.read(authControllerProvider.notifier) as _Identity)
              .clear();
          files.pending.complete(
            Uri.parse('https://example.invalid/private-file'),
          );
        } else {
          files.pending.completeError(StateError('private policy diagnostic'));
        }
        await tester.pumpAndSettle();
        expect(
          find.byTooltip(t.course_workspace.open_material),
          findsOneWidget,
        );
        expect(find.text('private policy diagnostic'), findsNothing);
        expect(
          find.text(t.course_workspace.file_action_failed),
          switchIdentity ? findsNothing : findsOneWidget,
        );
      },
    );
  }
}
