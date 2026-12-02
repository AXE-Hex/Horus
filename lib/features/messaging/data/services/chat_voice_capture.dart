import '../../domain/chat_voice_audio.dart';
import 'dart:async';
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';
import 'package:flutter/services.dart';
import 'chat_local_media_file.dart';

/// Device boundary shared by inline recording and its hardware-independent tests.
abstract interface class ChatVoiceCapture {
  Future<void> start(
    void Function(Duration) onDuration,
    void Function() onLimit,
  );
  Future<void> pause();
  Future<void> resume();
  Stream<double> get levels;
  Future<ChatLocalMediaHandle> stop();
  Future<void> dispose();
}

final chatVoiceCaptureFactoryProvider =
    Provider<ChatVoiceCapture Function(String)>(
      (ref) => DeviceChatVoiceCapture.new,
    );

enum ChatVoiceFailure {
  permissionDenied,
  deviceUnavailable,
  unsupported,
  noSignal,
  recordingFailed,
}

class ChatVoiceCaptureException implements Exception {
  const ChatVoiceCaptureException(this.failure);
  final ChatVoiceFailure failure;
}

class DeviceChatVoiceCapture implements ChatVoiceCapture {
  DeviceChatVoiceCapture(this.owner);
  final String owner;
  final _recorder = AudioRecorder();
  final _pcm = BytesBuilder(copy: false);
  StreamSubscription<Uint8List>? _subscription;
  final _levels = StreamController<double>.broadcast();
  bool _paused = false;
  bool _hasSignal = false;
  Object? _streamFailure;
  bool _stopping = false;
  @override
  Stream<double> get levels => _levels.stream;

  @override
  Future<void> pause() async {
    await _recorder.pause();
    _paused = true;
  }

  @override
  Future<void> resume() async {
    await _recorder.resume();
    _paused = false;
  }

  int _length = 0;
  bool _disposed = false;

  @override
  Future<void> start(
    void Function(Duration) onDuration,
    void Function() onLimit,
  ) async {
    if (!await _recorder.hasPermission()) {
      throw const ChatVoiceCaptureException(ChatVoiceFailure.permissionDenied);
    }
    if (!await _recorder.isEncoderSupported(AudioEncoder.pcm16bits)) {
      throw const ChatVoiceCaptureException(ChatVoiceFailure.unsupported);
    }
    if ((await _recorder.listInputDevices()).isEmpty) {
      throw const ChatVoiceCaptureException(ChatVoiceFailure.deviceUnavailable);
    }
    if (_disposed) throw StateError('Recording cancelled');
    final stream = await _recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: 16000,
        numChannels: 1,
      ),
    );
    if (_disposed) {
      await _recorder.cancel();
      throw StateError('Recording cancelled');
    }
    _subscription = stream.listen(
      (chunk) {
        if (_disposed || _paused) return;
        final samples = ByteData.sublistView(chunk);
        double energy = 0;
        for (var offset = 0; offset + 1 < chunk.length; offset += 2) {
          final sample = samples.getInt16(offset, Endian.little) / 32768;
          energy += sample * sample;
          if (sample != 0) _hasSignal = true;
        }
        if (chunk.length >= 2) {
          _levels.add(math.sqrt(energy / (chunk.length ~/ 2)).clamp(0, 1));
        }
        const maximum = 16000 * 2 * 600;
        final remaining = maximum - _length;
        if (remaining <= 0) return;
        final accepted = chunk.length <= remaining
            ? chunk
            : Uint8List.sublistView(chunk, 0, remaining);
        _pcm.add(accepted);
        _length += accepted.length;
        onDuration(Duration(milliseconds: _length * 1000 ~/ 32000));
        if (_length >= maximum) onLimit();
      },
      onError: (Object error, StackTrace stack) {
        _streamFailure = error;
        onLimit();
      },
      onDone: () {
        if (!_disposed && !_stopping) {
          _streamFailure = const ChatVoiceCaptureException(
            ChatVoiceFailure.recordingFailed,
          );
          onLimit();
        }
      },
    );
  }

  @override
  Future<ChatLocalMediaHandle> stop() async {
    _stopping = true;
    await _recorder.stop();
    await _subscription?.cancel();
    if (_disposed) throw StateError('Recording cancelled');
    final samples = _pcm.takeBytes();
    if (samples.isEmpty) throw StateError('Recording empty');
    if (_streamFailure != null) {
      throw const ChatVoiceCaptureException(ChatVoiceFailure.recordingFailed);
    }
    if (!_hasSignal) {
      throw const ChatVoiceCaptureException(ChatVoiceFailure.noSignal);
    }
    final wav = ChatVoiceAudio.encode(samples);
    return createChatLocalMedia(wav, 'audio/wav', owner);
  }

  Future<void> _cleanup(Future<void> Function() action) async {
    try {
      await action();
    } on MissingPluginException {
      /* Unsupported hardware was already surfaced by start. */
    } on PlatformException {
      /* The device may already have released the recorder. */
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _subscription?.cancel();
    try {
      await _cleanup(_recorder.cancel);
    } finally {
      await _cleanup(_recorder.dispose);
      _pcm.clear();
      await _levels.close();
    }
  }
}
