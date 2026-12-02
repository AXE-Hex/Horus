import 'dart:typed_data';

enum ChatAudioKind { voiceNote, audioFile }

/// Explicit content metadata, never an authorization or identity assertion.
/// RIFF permits unknown chunks; older WAV readers and existing media validation
/// continue to read the unchanged PCM data. Captions/filenames do not determine type.
class ChatVoiceAudio {
  static const _marker = 'HORUS-VOICE-1';
  static Uint8List encode(Uint8List pcm) {
    final aligned = pcm.length - pcm.length % 2;
    if (aligned == 0) throw const FormatException('Empty PCM capture');
    final bytes = Uint8List(
      44 + aligned + 8 + _marker.length + _marker.length % 2,
    );
    final h = ByteData.sublistView(bytes);
    void word(int n, String s) => bytes.setRange(n, n + s.length, s.codeUnits);
    word(0, 'RIFF');
    h.setUint32(4, bytes.length - 8, Endian.little);
    word(8, 'WAVE');
    word(12, 'fmt ');
    h.setUint32(16, 16, Endian.little);
    h.setUint16(20, 1, Endian.little);
    h.setUint16(22, 1, Endian.little);
    h.setUint32(24, 16000, Endian.little);
    h.setUint32(28, 32000, Endian.little);
    h.setUint16(32, 2, Endian.little);
    h.setUint16(34, 16, Endian.little);
    word(36, 'data');
    h.setUint32(40, aligned, Endian.little);
    bytes.setRange(44, 44 + aligned, pcm);
    word(44 + aligned, 'hrus');
    h.setUint32(48 + aligned, _marker.length, Endian.little);
    word(52 + aligned, _marker);
    return bytes;
  }

  static ChatAudioKind kind(List<int> source) {
    if (source.length < 44) return ChatAudioKind.audioFile;
    final bytes = source is Uint8List ? source : Uint8List.fromList(source);
    final h = ByteData.sublistView(bytes);
    String word(int n, int count) =>
        String.fromCharCodes(bytes.sublist(n, n + count));
    if (word(0, 4) != 'RIFF' ||
        word(8, 4) != 'WAVE' ||
        h.getUint32(4, Endian.little) + 8 != bytes.length) {
      return ChatAudioKind.audioFile;
    }
    var offset = 12;
    var pcm = false;
    var samples = false;
    var marked = false;
    while (offset + 8 <= bytes.length) {
      final length = h.getUint32(offset + 4, Endian.little);
      final end = offset + 8 + length;
      if (end > bytes.length) return ChatAudioKind.audioFile;
      final name = word(offset, 4);
      if (name == 'fmt ' && length >= 16) {
        pcm =
            h.getUint16(offset + 8, Endian.little) == 1 &&
            h.getUint16(offset + 22, Endian.little) == 16;
      }
      if (name == 'data' && length > 0) samples = true;
      if (name == 'hrus' && length == _marker.length) {
        marked = word(offset + 8, length) == _marker;
      }
      offset = end + length % 2;
    }
    return pcm && samples && marked
        ? ChatAudioKind.voiceNote
        : ChatAudioKind.audioFile;
  }
}
