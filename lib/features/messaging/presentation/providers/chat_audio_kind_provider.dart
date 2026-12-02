import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/chat_voice_audio.dart';
import 'chat_media_provider.dart';

/// The protected byte provider owns authentication, membership and disposal.
final chatAudioKindProvider = FutureProvider.autoDispose
    .family<ChatAudioKind, String>((ref, id) async {
      final bytes = await ref.watch(chatAttachmentBytesProvider(id).future);
      return ChatVoiceAudio.kind(bytes);
    }, retry: (_, _) => null);
