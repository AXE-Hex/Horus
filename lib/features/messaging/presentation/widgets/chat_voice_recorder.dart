import '../providers/chat_privacy_provider.dart';
import 'package:horus/core/platform/app_lifecycle_subscription.dart';
import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:record/record.dart';
import '../../data/services/chat_local_media_file.dart';
import 'chat_binary_player.dart';

class ChatVoiceRecorder extends ConsumerStatefulWidget {
  const ChatVoiceRecorder({super.key, required this.actor});
  final AuthState actor;
  @override
  ConsumerState<ChatVoiceRecorder> createState() => _ChatVoiceRecorderState();
}

class _ChatVoiceRecorderState extends ConsumerState<ChatVoiceRecorder> {
  final _recorder = AudioRecorder();
  AppLifecycleSubscription? _lifecycle;
  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleSubscription((state) {
      if (state != AppLifecycleState.resumed && _active && !_busy) {
        unawaited(_stop());
      }
    });
  }

  final _pcm = BytesBuilder(copy: false);
  StreamSubscription<Uint8List>? _subscription;
  ChatLocalMediaHandle? _recording;
  Uint8List? _wav;
  bool _active = false;
  bool _paused = false;
  bool _busy = false;
  bool _failed = false;
  bool _adopted = false;
  int _length = 0;
  int _displayedSeconds = -1;
  bool get _current =>
      mounted &&
      chatAuthorizationMatches(ref.read(authControllerProvider), widget.actor);
  Future<void> _start() async {
    setState(() => _busy = true);
    try {
      if (!await _recorder.isEncoderSupported(AudioEncoder.pcm16bits) ||
          !await _recorder.hasPermission()) {
        throw StateError('Microphone unavailable');
      }
      if (!mounted || !await awaitChatAuthorization(ref, widget.actor)) return;
      final stream = await _recorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: 16000,
          numChannels: 1,
        ),
      );
      if (!_current) {
        await _recorder.cancel();
        return;
      }
      _subscription = stream.listen(
        (chunk) {
          if (!_current) return;
          const maximum = 16000 * 2 * 600;
          final remaining = maximum - _length;
          if (remaining <= 0) return;
          final accepted = chunk.length <= remaining
              ? chunk
              : Uint8List.sublistView(chunk, 0, remaining);
          _pcm.add(accepted);
          _length += accepted.length;
          if (_length >= maximum) {
            unawaited(_stop());
          } else if (_length ~/ 32000 != _displayedSeconds) {
            _displayedSeconds = _length ~/ 32000;
            setState(() {});
          }
        },
        onError: (Object error) {
          if (mounted) setState(() => _failed = true);
        },
      );
      setState(() {
        _active = true;
        _busy = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failed = true;
        });
      }
    } finally {
      if (mounted && !_active) setState(() => _busy = false);
    }
  }

  Future<void> _pause() async {
    if (!_current || _busy) return;
    setState(() => _busy = true);
    try {
      if (_paused) {
        await _recorder.resume();
      } else {
        await _recorder.pause();
      }
      if (_current) setState(() => _paused = !_paused);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _stop() async {
    if (_busy || !_active) return;
    setState(() => _busy = true);
    try {
      await _recorder.stop();
      await _subscription?.cancel();
      final samples = _pcm.takeBytes();
      if (samples.isEmpty) throw StateError('Recording empty');
      final wav = Uint8List(44 + samples.length);
      final header = ByteData.sublistView(wav);
      void word(int offset, String text) =>
          wav.setRange(offset, offset + text.length, text.codeUnits);
      word(0, 'RIFF');
      header.setUint32(4, wav.length - 8, Endian.little);
      word(8, 'WAVE');
      word(12, 'fmt ');
      header.setUint32(16, 16, Endian.little);
      header.setUint16(20, 1, Endian.little);
      header.setUint16(22, 1, Endian.little);
      header.setUint32(24, 16000, Endian.little);
      header.setUint32(28, 32000, Endian.little);
      header.setUint16(32, 2, Endian.little);
      header.setUint16(34, 16, Endian.little);
      word(36, 'data');
      header.setUint32(40, samples.length, Endian.little);
      wav.setRange(44, wav.length, samples);
      final handle = await createChatLocalMedia(
        wav,
        'audio/wav',
        widget.actor.user!.id,
      );
      if (!_current) {
        await handle.release();
        return;
      }
      setState(() {
        _wav = wav;
        _recording = handle;
        _active = false;
        _busy = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failed = true;
        });
      }
    }
  }

  Future<void> _discard() async {
    await _subscription?.cancel();
    await _recorder.cancel();
    await _recorder.dispose();
    if (!_adopted) await _recording?.release();
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    unawaited(_discard());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = t.messaging.media;
    if (!chatAuthorizationMatches(
      ref.watch(authControllerProvider),
      widget.actor,
    )) {
      if (_active) unawaited(_recorder.cancel());
      return AlertDialog(
        content: Text(t.shared.loading),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.shared.close),
          ),
        ],
      );
    }
    return AlertDialog(
      title: Text(labels.record_voice),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(labels.duration(time: '${_length ~/ 32000}')),
              if (_failed) Text(labels.microphone_error),
              if (_wav != null)
                ChatBinaryPlayer(
                  bytes: _wav!,
                  mimeType: 'audio/wav',
                  owner: widget.actor.user!.id,
                ),
              if (_active)
                Wrap(
                  children: [
                    TextButton.icon(
                      onPressed: _busy ? null : _pause,
                      icon: Icon(_paused ? Icons.play_arrow : Icons.pause),
                      label: Text(_paused ? labels.resume : labels.pause),
                    ),
                    TextButton.icon(
                      onPressed: _busy ? null : _stop,
                      icon: const Icon(Icons.stop),
                      label: Text(labels.stop),
                    ),
                  ],
                ),
              if (!_active && _wav == null)
                FilledButton.icon(
                  onPressed: _busy ? null : _start,
                  icon: const Icon(Icons.mic),
                  label: Text(labels.start_recording),
                ),
              if (_busy) const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(labels.discard),
        ),
        if (_recording != null)
          FilledButton(
            onPressed: () {
              if (!_current) return;
              _adopted = true;
              Navigator.pop(context, _recording);
            },
            child: Text(t.shared.save),
          ),
      ],
    );
  }
}
