import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_binary_player.dart';
import 'package:horus/features/messaging/presentation/widgets/platform/chat_video_controller.dart';
import 'package:video_player/video_player.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

const _user = '00000000-0000-4000-8000-000000000004';

class _Identity extends AuthController {
  @override
  AuthState build() => AuthState(
    user: User(
      id: _user,
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-11-01T00:00:00Z',
    ),
    profile: ProfileModel(
      id: _user,
      email: 'fixture@horus.local',
      fullName: 'Fixture',
      collegeId: 'college',
      roles: const [UserRole.regularStudent],
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: const {'messaging.access'},
  );
}

// Only the external video SDK/device is replaced. The resource/widget state,
// timeout, controls, ownership, retry and disposal under test are production code.
class _Device extends VideoPlayerPlatform {
  int next = 0;
  bool hang = false;
  final playing = <int, bool>{};
  final positions = <int, Duration>{};
  final streams = <int, StreamController<VideoEvent>>{};
  @override
  Future<void> init() async {}
  @override
  Future<int?> create(DataSource source) async {
    final id = ++next;
    playing[id] = false;
    positions[id] = Duration.zero;
    late StreamController<VideoEvent> stream;
    stream = StreamController<VideoEvent>(
      onListen: () {
        if (!hang) {
          scheduleMicrotask(
            () => stream.add(
              VideoEvent(
                eventType: VideoEventType.initialized,
                duration: const Duration(seconds: 10),
                size: const Size(640, 360),
              ),
            ),
          );
        }
      },
    );
    streams[id] = stream;
    return id;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int id) => streams[id]!.stream;
  @override
  Future<void> dispose(int id) async {
    playing.remove(id);
    await streams.remove(id)?.close();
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
  Future<void> play(int id) async {
    playing[id] = true;
  }

  @override
  Future<void> pause(int id) async {
    if (playing.containsKey(id)) playing[id] = false;
  }

  @override
  Future<void> seekTo(int id, Duration value) async {
    positions[id] = value;
  }

  @override
  Future<Duration> getPosition(int id) async => positions[id] ?? Duration.zero;
  @override
  Widget buildView(int id) => const SizedBox.expand();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final scenario in ['exclusive-playback', 'initialization-timeout']) {
    testWidgets('real widget $scenario has bounded recoverable resources', (
      tester,
    ) async {
      final device = _Device()..hang = scenario == 'initialization-timeout';
      final old = VideoPlayerPlatform.instance;
      VideoPlayerPlatform.instance = device;
      final temp = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('horus-player-test-'),
      ))!;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => temp.path,
          );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_Identity.new),
            chatVideoControllerFactoryProvider.overrideWithValue(
              (_) => VideoPlayerController.networkUrl(
                Uri.parse('https://fixture.invalid/private'),
              ),
            ),
          ],
          child: TranslationProvider(
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: Scaffold(
                body: Column(
                  children: [
                    for (var i = 0; i < (device.hang ? 1 : 2); i++)
                      ChatBinaryPlayer(
                        key: ValueKey(i),
                        bytes: Uint8List.fromList([1, 2]),
                        mimeType: 'audio/wav',
                        owner: _user,
                        autoPlay: false,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      Future<void> driveUntil(bool Function() ready) async {
        for (var i = 0; i < 100 && !ready(); i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump();
        }
        expect(
          ready(),
          isTrue,
          reason: 'External file/SDK boundary did not complete',
        );
      }

      try {
        await tester.tap(
          find.widgetWithText(TextButton, t.messaging.media.play).first,
        );
        await driveUntil(() => device.next == 1);
        if (device.hang) {
          await tester.pump(const Duration(seconds: 13));
          await driveUntil(
            () => find.text(t.shared.retry).evaluate().isNotEmpty,
          );
        } else {
          await driveUntil(() => device.playing.values.any((v) => v));
        }
        if (device.hang) {
          expect(find.text(t.messaging.media.playback_timeout), findsOneWidget);
          expect(find.text(t.shared.retry), findsOneWidget);
          expect(find.byType(CircularProgressIndicator), findsNothing);
          device.hang = false;
          await tester.tap(find.text(t.shared.retry));
          await driveUntil(() => device.playing.values.any((v) => v));
          expect(device.playing.values.where((v) => v).length, 1);
        } else {
          expect(device.playing.values.where((v) => v).length, 1);
          await tester.tap(
            find.widgetWithText(TextButton, t.messaging.media.play).first,
          );
          await driveUntil(() => device.playing[2] == true);
          expect(
            device.playing.values.where((v) => v).length,
            1,
            reason: 'Second playback pauses the previous decoder',
          );
          expect(device.playing[1], isFalse);
          expect(device.playing[2], isTrue);
          // Legacy unmarked WAV remains seekable and speed-adjustable without
          // misclassifying an ordinary attachment as a voice note.
          for (final (from, to) in [
            ('1×', '1.5×'),
            ('1.5×', '2×'),
            ('2×', '1×'),
          ]) {
            await tester.tap(find.widgetWithText(TextButton, from).first);
            await tester.pump();
            expect(find.widgetWithText(TextButton, to), findsWidgets);
          }
        }
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        await driveUntil(() => device.playing.isEmpty);
        for (var i = 0; i < 30; i++) {
          final files = await tester.runAsync(
            () => temp.list(recursive: true).where((f) => f is File).length,
          );
          if (files == 0) break;
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump();
        }
        expect(
          device.playing,
          isEmpty,
          reason: 'Leaving the widget releases every decoder',
        );
        VideoPlayerPlatform.instance = old;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              const MethodChannel('plugins.flutter.io/path_provider'),
              null,
            );
        await tester.runAsync(() => temp.delete(recursive: true));
      }
    });
  }
}
