import 'dart:async';
import 'package:video_player/video_player.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:horus/features/messaging/presentation/widgets/platform/chat_video_controller.dart';
import 'package:horus/features/messaging/data/services/chat_voice_capture.dart';

// Real platform plugins, no generated microphone or mocked decoder.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('actual local video decoder and USB microphone diagnostic', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SizedBox())),
    );
    final result = <String, Object?>{};
    final player = chatVideoController(
      '/home/axe/Downloads/horus_logo_motion_light_pro.mp4',
    );
    try {
      Object? failure;
      var ready = false;
      final initialized = player.initialize().then(
        (_) => ready = true,
        onError: (Object e) {
          failure = e;
          ready = true;
        },
      );
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: VideoPlayer(player))),
      );
      final deadline = DateTime.now().add(const Duration(seconds: 12));
      while (!ready && DateTime.now().isBefore(deadline)) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      if (!ready) throw TimeoutException('Native decoder initialization');
      await initialized;
      if (failure != null) throw failure!;
      await player.play();
      await tester.pump(const Duration(milliseconds: 700));
      result['video'] = {
        'initialized': player.value.isInitialized,
        'position_ms': player.value.position.inMilliseconds,
      };
    } catch (e) {
      result['video_error_type'] = e.runtimeType.toString();
    } finally {
      try {
        await player.dispose().timeout(const Duration(seconds: 2));
      } catch (_) {}
    }
    await tester.runAsync(() async {
      final capture = DeviceChatVoiceCapture(
        '00000000-0000-4000-8000-000000000004',
      );
      var samples = 0;
      double peak = 0;
      Duration duration = Duration.zero;
      final subscription = capture.levels.listen((v) {
        samples++;
        if (v > peak) peak = v;
      });
      try {
        await capture
            .start((d) => duration = d, () {})
            .timeout(const Duration(seconds: 12));
        await Future<void>.delayed(const Duration(seconds: 2));
        await capture.pause();
        await Future<void>.delayed(const Duration(milliseconds: 300));
        await capture.resume();
        await Future<void>.delayed(const Duration(seconds: 1));
        final handle = await capture.stop().timeout(
          const Duration(seconds: 12),
        );
        result['microphone'] = {
          'bytes': await handle.file.length(),
          'duration_ms': duration.inMilliseconds,
          'level_events': samples,
          'peak': peak,
        };
        await handle.release();
      } catch (e) {
        result['microphone_error_type'] = e.runtimeType.toString();
        result['microphone_failure'] = e is ChatVoiceCaptureException
            ? e.failure.name
            : 'unknown';
        result['microphone_peak'] = peak;
        result['microphone_duration_ms'] = duration.inMilliseconds;
      } finally {
        await subscription.cancel();
        await capture.dispose();
      }
      final output = File(
        '/home/axe/Documents/Codex/2026-10-24/home-axe-documents-app-horus-env/outputs/horus-chat-v4-2026-11-02/native-probe.json',
      );
      await output.writeAsString(jsonEncode(result));
    });
    expect(
      result['video_error_type'],
      isNull,
      reason:
          'A native unsupported plugin is a real failure, not a successful build.',
    );
    expect(result['microphone_error_type'], isNull);
  });
}
