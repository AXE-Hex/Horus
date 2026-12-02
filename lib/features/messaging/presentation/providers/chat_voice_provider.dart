import 'chat_playback_provider.dart';
import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import '../../data/services/chat_voice_capture.dart';
import '../../data/services/chat_local_media_file.dart';
import '../../data/repositories/chat_media_repository.dart';
import 'chat_outbox_provider.dart';
import 'chat_privacy_provider.dart';

enum ChatVoicePhase {
  idle,
  starting,
  recording,
  paused,
  stopping,
  preview,
  sending,
  error,
}

class ChatVoiceState {
  const ChatVoiceState({
    this.phase = ChatVoicePhase.idle,
    this.locked = false,
    this.duration = Duration.zero,
    this.bytes,
    this.failed = false,
    this.failure,
    this.levels = const [],
  });
  final ChatVoicePhase phase;
  final bool locked;
  final Duration duration;
  final Uint8List? bytes;
  final bool failed;
  final ChatVoiceFailure? failure;
  final List<double> levels;
  bool get capturing =>
      phase == ChatVoicePhase.starting || phase == ChatVoicePhase.recording;
}

/// Authorization namespace plus conversation; private buffers cannot cross accounts.
final chatVoiceProvider = NotifierProvider.autoDispose
    .family<ChatVoiceController, ChatVoiceState, (String, String)>(
      ChatVoiceController.new,
    );

class ChatVoiceController extends Notifier<ChatVoiceState> {
  ChatVoiceController(this.scope);
  final (String, String) scope;
  ChatVoiceCapture? _capture;
  ChatLocalMediaHandle? _handle;
  AuthState? _actor;
  int _epoch = 0;
  bool _finishAfterStart = false;
  StreamSubscription<double>? _levels;
  bool _adopted = false;
  Future<void>? _delivery;

  @override
  ChatVoiceState build() {
    ref.listen(authControllerProvider, (_, next) {
      if (_actor != null && !chatAuthorizationMatches(next, _actor!)) {
        unawaited(cancel());
      }
    });
    ref.onDispose(() {
      _epoch++;
      unawaited(_levels?.cancel());
      final capture = _capture;
      final handle = _handle;
      final delivery = _delivery;
      unawaited(_disposeResources(capture, handle, delivery));
    });
    return const ChatVoiceState();
  }

  Future<void> _disposeResources(
    ChatVoiceCapture? capture,
    ChatLocalMediaHandle? handle,
    Future<void>? delivery,
  ) async {
    try {
      await capture?.dispose();
    } finally {
      if (delivery != null) await delivery;
      if (!_adopted) await handle?.release();
    }
  }

  bool _current(int epoch) =>
      ref.mounted &&
      epoch == _epoch &&
      _actor != null &&
      chatAuthorizationMatches(ref.read(authControllerProvider), _actor!);

  Future<void> start({bool locked = false}) async {
    if (state.phase != ChatVoicePhase.idle) return;
    final actor = ref.read(authControllerProvider);
    if (!actor.isReady ||
        !actor.hasPermission(RolePermission.accessMessaging) ||
        chatAuthorizationStorageOwner(actor) != scope.$1) {
      return;
    }
    _actor = actor;
    final epoch = ++_epoch;
    _finishAfterStart = false;

    _adopted = false;
    final capture = ref.read(chatVoiceCaptureFactoryProvider)(actor.user!.id);
    _capture = capture;
    _levels = capture.levels.listen((level) {
      if (!_current(epoch) || !state.capturing) return;
      state = ChatVoiceState(
        phase: state.phase,
        locked: state.locked,
        duration: state.duration,
        levels: [
          ...state.levels.skip(state.levels.length >= 32 ? 1 : 0),
          level,
        ],
      );
    });
    state = ChatVoiceState(phase: ChatVoicePhase.starting, locked: locked);
    try {
      await ref.read(chatPlaybackSessionProvider).pauseAll();
      if (!_current(epoch)) {
        await capture.dispose();
        return;
      }
      await capture
          .start(
            (duration) {
              if (_current(epoch) &&
                  state.capturing &&
                  duration.inSeconds != state.duration.inSeconds) {
                state = ChatVoiceState(
                  phase: state.phase,
                  locked: state.locked,
                  duration: duration,
                  levels: state.levels,
                );
              }
            },
            () {
              if (_current(epoch)) unawaited(finish());
            },
          )
          .timeout(const Duration(seconds: 20));
      if (!_current(epoch)) {
        await capture.dispose();
        return;
      }
      state = ChatVoiceState(
        phase: ChatVoicePhase.recording,
        locked: state.locked,
        duration: state.duration,
        levels: state.levels,
      );
      if (_finishAfterStart) await finish();
    } catch (error) {
      await capture.dispose();
      if (_current(epoch)) {
        state = ChatVoiceState(
          phase: ChatVoicePhase.error,
          failure: error is ChatVoiceCaptureException
              ? error.failure
              : ChatVoiceFailure.recordingFailed,
        );
      }
    }
  }

  void lock() {
    if (!state.capturing) return;
    state = ChatVoiceState(
      phase: state.phase,
      locked: true,
      duration: state.duration,
      levels: state.levels,
    );
  }

  Future<void> pauseOrResume() async {
    final phase = state.phase;
    if (phase != ChatVoicePhase.recording && phase != ChatVoicePhase.paused) {
      return;
    }
    final epoch = _epoch;
    try {
      if (phase == ChatVoicePhase.recording) {
        await _capture!.pause();
      } else {
        await _capture!.resume();
      }
      if (!_current(epoch) || state.phase != phase) return;
      state = ChatVoiceState(
        phase: phase == ChatVoicePhase.recording
            ? ChatVoicePhase.paused
            : ChatVoicePhase.recording,
        locked: true,
        duration: state.duration,
        levels: state.levels,
      );
    } catch (_) {
      if (_current(epoch)) await finish();
    }
  }

  Future<void> finish() async {
    if (state.phase == ChatVoicePhase.starting) {
      _finishAfterStart = true;

      return;
    }
    if (state.phase != ChatVoicePhase.recording &&
        state.phase != ChatVoicePhase.paused) {
      return;
    }
    final epoch = _epoch;
    final duration = state.duration;
    state = ChatVoiceState(
      phase: ChatVoicePhase.stopping,
      locked: true,
      duration: duration,
    );
    try {
      final handle = await _capture!.stop();
      if (!_current(epoch)) {
        await handle.release();
        return;
      }
      _handle = handle;
      final bytes = await handle.file.readAsBytes();
      if (!_current(epoch)) return;
      await _capture?.dispose();
      _capture = null;
      state = ChatVoiceState(
        phase: ChatVoicePhase.preview,
        locked: true,
        duration: duration,
        bytes: bytes,
      );
    } catch (error) {
      await _capture?.dispose();
      _capture = null;
      if (_current(epoch)) {
        state = ChatVoiceState(
          phase: ChatVoicePhase.error,
          duration: duration,
          failure: error is ChatVoiceCaptureException
              ? error.failure
              : ChatVoiceFailure.recordingFailed,
        );
      }
    }
  }

  Future<void> send() async {
    if (state.phase != ChatVoicePhase.preview ||
        _handle == null ||
        _actor == null) {
      return;
    }
    final epoch = _epoch;
    state = ChatVoiceState(
      phase: ChatVoicePhase.sending,
      locked: true,
      duration: state.duration,
      bytes: state.bytes,
    );
    _delivery = _deliver(epoch);
    await _delivery;
  }

  Future<void> _deliver(int epoch) async {
    try {
      final attachment = await ref
          .read(chatMediaRepositoryProvider)
          .prepare(_actor!.user!.id, _handle!.file, ownedSource: true);
      if (!_current(epoch)) return;
      await ref.read(chatOutboxProvider.future);
      if (!_current(epoch)) return;
      await ref
          .read(chatOutboxProvider.notifier)
          .enqueue(
            conversationId: scope.$2,
            content: t.messaging.media.record_voice,
            attachments: [attachment],
          );
      _adopted = true;
      _handle = null;
      if (_current(epoch)) state = const ChatVoiceState();
    } catch (_) {
      if (_current(epoch)) {
        state = ChatVoiceState(
          phase: ChatVoicePhase.preview,
          locked: true,
          duration: state.duration,
          bytes: state.bytes,
          failed: true,
        );
      }
    }
  }

  Future<void> cancel() async {
    if (!ref.mounted || state.phase == ChatVoicePhase.sending) return;
    final epoch = ++_epoch;
    final levels = _levels;
    _levels = null;
    final capture = _capture;
    final handle = _handle;
    _capture = null;
    _handle = null;
    state = const ChatVoiceState(phase: ChatVoicePhase.stopping);
    try {
      await levels?.cancel();
      await capture?.dispose();
    } finally {
      if (!_adopted) await handle?.release();
      if (ref.mounted && epoch == _epoch) state = const ChatVoiceState();
    }
  }
}
