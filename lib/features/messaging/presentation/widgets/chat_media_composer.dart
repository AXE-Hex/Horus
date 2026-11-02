import '../providers/chat_privacy_provider.dart';
import 'dart:typed_data';
import 'dart:async';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/models/chat_attachment.dart';
import '../../data/repositories/chat_media_repository.dart';
import '../../data/services/chat_local_media_file.dart';
import '../providers/chat_media_provider.dart';
import '../providers/chat_outbox_provider.dart';
import 'chat_voice_recorder.dart';
import 'chat_binary_player.dart';

class ChatMediaComposerButton extends ConsumerWidget {
  const ChatMediaComposerButton({super.key, required this.conversationId});
  final String conversationId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actor = ref.watch(authControllerProvider);
    if (ref.watch(chatMediaSupportedProvider).asData?.value != true) {
      return const SizedBox.shrink();
    }
    return IconButton(
      tooltip: t.messaging.media.attach,
      icon: const Icon(Icons.add_circle_outline),
      onPressed: () {
        if (!actor.isReady ||
            !identical(ref.read(authControllerProvider), actor)) {
          return;
        }
        showModalBottomSheet<void>(
          context: context,
          useSafeArea: true,
          isScrollControlled: true,
          constraints: const BoxConstraints(maxWidth: 720),
          builder: (_) =>
              _MediaComposer(actor: actor, conversationId: conversationId),
        );
      },
    );
  }
}

class _MediaComposer extends ConsumerStatefulWidget {
  const _MediaComposer({required this.actor, required this.conversationId});
  final AuthState actor;
  final String conversationId;
  @override
  ConsumerState<_MediaComposer> createState() => _MediaComposerState();
}

class _MediaComposerState extends ConsumerState<_MediaComposer> {
  final _caption = TextEditingController();
  final _selected = <ChatPendingAttachment>[];
  final _previews = <String, Uint8List>{};
  bool _busy = false;
  bool _failed = false;
  bool _queued = false;
  String? _activePreview;
  bool get _current =>
      mounted &&
      chatAuthorizationMatches(ref.read(authControllerProvider), widget.actor);
  @override
  void dispose() {
    _caption.dispose();
    if (!_queued) {
      for (final attachment in _selected) {
        if (attachment.ownedSource) {
          unawaited(
            deleteOwnedChatMedia(
              attachment.sourcePath,
              widget.actor.user!.id,
            ).catchError((Object _) {
              /* OS cache eviction can remove this first. */
            }),
          );
        }
      }
    }
    super.dispose();
  }

  Future<void> _select(int kind) async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    ChatLocalMediaHandle? recording;
    var recordingAdopted = false;
    try {
      List<XFile> files;
      if (kind == 0) {
        files = await ImagePicker().pickMultiImage(
          maxWidth: 1920,
          maxHeight: 1920,
          imageQuality: 85,
        );
      } else if (kind == 1) {
        final file = await ImagePicker().pickVideo(source: ImageSource.gallery);
        files = file == null ? [] : [file];
      } else if (kind == 2) {
        files = await openFiles(
          acceptedTypeGroups: [
            XTypeGroup(
              label: t.messaging.media.files,
              extensions: [
                'jpg',
                'jpeg',
                'png',
                'webp',
                'mp4',
                'webm',
                'mp3',
                'ogg',
                'wav',
                'pdf',
                'txt',
                'docx',
                'pptx',
                'xlsx',
              ],
            ),
          ],
        );
      } else {
        recording = await showDialog<ChatLocalMediaHandle>(
          context: context,
          builder: (_) => ChatVoiceRecorder(actor: widget.actor),
        );
        files = recording == null ? [] : [recording.file];
      }
      if (!mounted || !await awaitChatAuthorization(ref, widget.actor)) {
        await recording?.release();
        return;
      }
      if (_selected.length + files.length > 10) {
        throw StateError('Attachment count exceeds limit');
      }
      for (final file in files) {
        final attachment = await ref
            .read(chatMediaRepositoryProvider)
            .prepare(
              widget.actor.user!.id,
              file,
              ownedSource: recording != null,
            );
        if (!_current) {
          await recording?.release();
          return;
        }
        if (attachment.mimeType.startsWith('image/')) {
          _previews[attachment.id] = await file.readAsBytes();
        }
        if (!_current) return;
        setState(() => _selected.add(attachment));
        recordingAdopted = recording != null;
      }
    } catch (_) {
      if (_current) setState(() => _failed = true);
    } finally {
      if (!recordingAdopted) await recording?.release();
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _preview(ChatPendingAttachment attachment) async {
    if (!_current || _busy) return;
    setState(() => _busy = true);
    try {
      final bytes = await ref
          .read(chatMediaRepositoryProvider)
          .selectedBytes(widget.actor.user!.id, attachment);
      if (!_current) return;
      setState(() {
        // Keep only one audio/video buffer/player active in the selection sheet.
        if (_activePreview != null) _previews.remove(_activePreview);
        _activePreview = attachment.id;
        _previews[attachment.id] = bytes;
      });
    } catch (_) {
      if (_current) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _send() async {
    if (!_current || _selected.isEmpty) return;
    setState(() => _busy = true);
    try {
      await ref.read(chatOutboxProvider.future);
      if (!_current) return;
      await ref
          .read(chatOutboxProvider.notifier)
          .enqueue(
            conversationId: widget.conversationId,
            content: _caption.text.trim().isEmpty
                ? t.messaging.attachment
                : _caption.text.trim(),
            attachments: List.of(_selected),
          );
      if (mounted && _current) {
        _queued = true;
        Navigator.pop(context);
      }
    } catch (_) {
      if (_current) {
        setState(() {
          _failed = true;
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = t.messaging.media;
    if (!chatAuthorizationMatches(
      ref.watch(authControllerProvider),
      widget.actor,
    )) {
      return SizedBox(
        height: 160,
        child: Center(child: Text(t.shared.loading)),
      );
    }
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: .85,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      labels.preview,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: t.shared.close,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final (index, title) in [
                        labels.images,
                        labels.videos,
                        labels.files,
                        labels.record_voice,
                      ].indexed)
                        TextButton(
                          onPressed: _busy ? null : () => _select(index),
                          child: Text(title),
                        ),
                    ],
                  ),
                  Text(labels.limits),
                  for (final attachment in _selected)
                    Card(
                      child: Column(
                        children: [
                          if (_previews[attachment.id] != null &&
                              attachment.mimeType.startsWith('image/'))
                            SizedBox(
                              height: 160,
                              width: double.infinity,
                              child: Image.memory(
                                _previews[attachment.id]!,
                                fit: BoxFit.contain,
                                cacheWidth: 640,
                                errorBuilder: (_, _, _) =>
                                    const Icon(Icons.broken_image_outlined),
                              ),
                            ),
                          if (attachment.mimeType.startsWith('audio/') ||
                              attachment.mimeType.startsWith('video/'))
                            if (_activePreview == attachment.id &&
                                _previews[attachment.id] != null)
                              ChatBinaryPlayer(
                                key: ValueKey(attachment.id),
                                autoInitialize: true,
                                bytes: _previews[attachment.id]!,
                                mimeType: attachment.mimeType,
                                owner: widget.actor.user!.id,
                              )
                            else
                              TextButton.icon(
                                onPressed: _busy
                                    ? null
                                    : () => _preview(attachment),
                                icon: const Icon(Icons.play_arrow),
                                label: Text(labels.play),
                              ),
                          ListTile(
                            title: Text(
                              attachment.filename,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              labels.size_label(
                                size: (attachment.byteCount / 1048576)
                                    .toStringAsFixed(1),
                              ),
                            ),
                            trailing: IconButton(
                              tooltip: labels.discard,
                              onPressed: _busy
                                  ? null
                                  : () => setState(() {
                                      _selected.remove(attachment);
                                      _previews.remove(attachment.id);
                                      if (attachment.ownedSource) {
                                        deleteOwnedChatMedia(
                                          attachment.sourcePath,
                                          widget.actor.user!.id,
                                        );
                                      }
                                    }),
                              icon: const Icon(Icons.close),
                            ),
                          ),
                        ],
                      ),
                    ),
                  TextField(
                    controller: _caption,
                    maxLines: 3,
                    maxLength: 10000,
                    decoration: InputDecoration(labelText: labels.caption),
                  ),
                  if (_failed)
                    Text(
                      labels.selection_error,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.icon(
                onPressed: _busy || _selected.isEmpty ? null : _send,
                icon: const Icon(Icons.send),
                label: Text(_busy ? labels.preparing : t.academic.send_message),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
