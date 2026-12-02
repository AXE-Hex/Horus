import 'package:horus/features/messaging/domain/chat_message_limits.dart';
import 'chat_attachment_menu.dart';
import 'chat_image_editor.dart';
import 'chat_participant_picker.dart';
import 'chat_poll_composer.dart';
import 'chat_event_preview.dart';
import 'chat_emoji_picker.dart';
import 'package:horus/shared/widgets/horus_coming_soon.dart';
import 'package:horus/core/theme/app_spacing.dart';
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
import 'chat_binary_player.dart';

Future<List<XFile>> _pickChatMedia(int kind) async {
  if (kind == 0) {
    return ImagePicker().pickMultipleMedia(
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );
  }
  if (kind == 3) {
    final photo = await ImagePicker().pickImage(
      source: ImageSource.camera,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );
    return photo == null ? [] : [photo];
  }
  return openFiles(
    acceptedTypeGroups: [
      XTypeGroup(
        label: kind == 1
            ? t.messaging.media.documents
            : t.messaging.media.audio,
        extensions: kind == 1
            ? ['pdf', 'txt', 'docx', 'pptx', 'xlsx']
            : ['mp3', 'ogg', 'wav'],
      ),
    ],
  );
}

/// External picker seam; native integration tests replace only the OS dialog.
final chatAttachmentPickerProvider =
    Provider<Future<List<XFile>> Function(int)>((ref) => _pickChatMedia);

class ChatMediaComposerButton extends ConsumerWidget {
  const ChatMediaComposerButton({super.key, required this.conversationId});
  final String conversationId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actor = ref.watch(authControllerProvider);
    if (!actor.isReady ||
        !actor.hasPermission(RolePermission.accessMessaging)) {
      return const SizedBox.shrink();
    }
    final support = ref.watch(chatMediaSupportedProvider);
    if (support.asData?.value != true) {
      return IconButton(
        tooltip: support.isLoading ? t.shared.loading : t.shared.retry,
        icon: const Icon(Icons.add_circle_outline),
        onPressed: support.isLoading
            ? null
            : () => ref.invalidate(chatMediaSupportedProvider),
      );
    }
    return ChatAttachmentMenu(
      onSelected: (action) async {
        if (!chatAuthorizationMatches(
          ref.read(authControllerProvider),
          actor,
        )) {
          return;
        }
        final kind = switch (action) {
          ChatAttachmentAction.media => 0,
          ChatAttachmentAction.document => 1,
          ChatAttachmentAction.audio => 2,
          ChatAttachmentAction.camera => 3,
          _ => null,
        };
        if (kind != null) {
          try {
            final files = await ref.read(chatAttachmentPickerProvider)(kind);
            if (files.isEmpty ||
                !context.mounted ||
                !await awaitChatAuthorization(ref, actor)) {
              return;
            }
            if (!context.mounted) return;
            await showDialog<void>(
              context: context,
              useRootNavigator: true,
              useSafeArea: false,
              builder: (_) => Dialog.fullscreen(
                child: _MediaComposer(
                  actor: actor,
                  conversationId: conversationId,
                  initialFiles: files,
                ),
              ),
            );
          } catch (_) {
            if (context.mounted &&
                chatAuthorizationMatches(
                  ref.read(authControllerProvider),
                  actor,
                )) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    kind == 3
                        ? t.messaging.media.camera_unavailable
                        : t.messaging.media.selection_error,
                  ),
                ),
              );
            }
          }
          return;
        }
        if (action == ChatAttachmentAction.contact) {
          final selected = await Navigator.of(context).push<Set<String>>(
            MaterialPageRoute(
              builder: (_) =>
                  ChatParticipantPicker(title: t.messaging.media.contact),
            ),
          );
          if (context.mounted &&
              selected != null &&
              chatAuthorizationMatches(
                ref.read(authControllerProvider),
                actor,
              )) {
            await showHorusComingSoon(
              context,
              feature: t.messaging.media.contact,
            );
          }
        } else if (action == ChatAttachmentAction.poll) {
          await Navigator.of(context).push<void>(
            MaterialPageRoute(builder: (_) => const ChatPollComposer()),
          );
        } else if (action == ChatAttachmentAction.event) {
          await Navigator.of(context).push<void>(
            MaterialPageRoute(builder: (_) => const ChatEventPreview()),
          );
        } else {
          await showChatEmojiPanel(context, initialTab: 2);
        }
      },
    );
  }
}

class _MediaComposer extends ConsumerStatefulWidget {
  const _MediaComposer({
    required this.actor,
    required this.conversationId,
    this.initialFiles = const [],
  });
  final List<XFile> initialFiles;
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
  int _previewIndex = 0;
  bool get _current =>
      mounted &&
      chatAuthorizationMatches(ref.read(authControllerProvider), widget.actor);
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_prepareFiles(widget.initialFiles));
    });
  }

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
    if (_busy || !_current) return;
    try {
      final files = await ref.read(chatAttachmentPickerProvider)(kind);
      if (_current) await _prepareFiles(files);
    } catch (_) {
      if (_current) setState(() => _failed = true);
    }
  }

  Future<void> _prepareFiles(List<XFile> files) async {
    if (!_current || files.isEmpty) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      if (!await awaitChatAuthorization(ref, widget.actor) || !mounted) return;
      if (_selected.length + files.length >
          ChatMessageLimits.attachmentsPerMessage) {
        throw StateError('Attachment count exceeds limit');
      }
      for (final file in files) {
        final attachment = await ref
            .read(chatMediaRepositoryProvider)
            .prepare(widget.actor.user!.id, file, ownedSource: false);
        if (!_current) {
          return;
        }
        if (attachment.mimeType.startsWith('image/')) {
          _previews[attachment.id] = await file.readAsBytes();
        }
        if (!_current) return;
        setState(() => _selected.add(attachment));
      }
    } catch (_) {
      if (_current) setState(() => _failed = true);
    } finally {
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
    if (_busy || !_current || _selected.isEmpty) return;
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

  Future<void> _editImage(ChatPendingAttachment attachment) async {
    final original = _previews[attachment.id];
    if (_busy || !_current || original == null) return;
    final edited = await showDialog<Uint8List>(
      context: context,
      useSafeArea: false,
      builder: (_) => Consumer(
        builder: (context, ref, _) {
          if (!chatAuthorizationMatches(
            ref.watch(authControllerProvider),
            widget.actor,
          )) {
            return const SizedBox.shrink();
          }
          return Dialog.fullscreen(
            child: ChatImageEditor(bytes: original, authorized: () => _current),
          );
        },
      ),
    );
    if (!_current || edited == null || identical(edited, original)) return;
    setState(() => _busy = true);
    ChatLocalMediaHandle? handle;
    var adopted = false;
    try {
      handle = await createChatLocalMedia(
        edited,
        'image/png',
        widget.actor.user!.id,
      );
      if (!_current) return;
      final replacement = await ref
          .read(chatMediaRepositoryProvider)
          .prepare(widget.actor.user!.id, handle.file, ownedSource: true);
      if (!_current) return;
      final index = _selected.indexOf(attachment);
      if (index < 0) return;
      setState(() {
        _selected[index] = replacement;
        _previews.remove(attachment.id);
        _previews[replacement.id] = edited;
        adopted = true;
      });
      if (attachment.ownedSource) {
        await deleteOwnedChatMedia(
          attachment.sourcePath,
          widget.actor.user!.id,
        );
      }
    } catch (_) {
      if (_current) setState(() => _failed = true);
    } finally {
      if (!adopted) await handle?.release();
      if (mounted) setState(() => _busy = false);
    }
  }

  void _remove(ChatPendingAttachment attachment) {
    setState(() {
      _selected.remove(attachment);
      _previewIndex = _previewIndex.clamp(
        0,
        _selected.isEmpty ? 0 : _selected.length - 1,
      );
      _previews.remove(attachment.id);
      if (_activePreview == attachment.id) _activePreview = null;
    });
    if (attachment.ownedSource) {
      unawaited(
        deleteOwnedChatMedia(attachment.sourcePath, widget.actor.user!.id),
      );
    }
  }

  Widget _thumbnail(int index) {
    final attachment = _selected[index];
    final bytes = _previews[attachment.id];
    final selected = index == _previewIndex;
    return Semantics(
      selected: selected,
      button: true,
      label: attachment.filename,
      child: Tooltip(
        message: attachment.filename,
        child: InkWell(
          key: ValueKey('chat-preview-thumbnail-$index'),
          onTap: _busy ? null : () => setState(() => _previewIndex = index),
          borderRadius: BorderRadius.circular(AppRadius.xs),
          child: Container(
            width: 60,
            padding: const EdgeInsets.all(AppSpacing.micro),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.xs),
              border: Border.all(
                width: selected ? 2 : 1,
                color: selected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.xs),
              child: bytes != null && attachment.mimeType.startsWith('image/')
                  ? Image.memory(
                      bytes,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    )
                  : Icon(
                      attachment.mimeType.startsWith('video/')
                          ? Icons.videocam_outlined
                          : attachment.mimeType.startsWith('audio/')
                          ? Icons.audio_file_outlined
                          : Icons.description_outlined,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _previewContent(ChatPendingAttachment attachment) {
    final bytes = _previews[attachment.id];
    if (attachment.mimeType.startsWith('image/') && bytes != null) {
      return Image.memory(
        bytes,
        key: ValueKey('chat-selected-image-${attachment.id}'),
        fit: BoxFit.contain,
        semanticLabel: attachment.filename,
        errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined),
      );
    }
    if (attachment.mimeType.startsWith('audio/') ||
        attachment.mimeType.startsWith('video/')) {
      if (_activePreview == attachment.id && bytes != null) {
        return Center(
          child: ChatBinaryPlayer(
            key: ValueKey(attachment.id),
            autoInitialize: true,
            bytes: bytes,
            mimeType: attachment.mimeType,
            owner: widget.actor.user!.id,
          ),
        );
      }
      return Center(
        child: TextButton.icon(
          onPressed: _busy ? null : () => _preview(attachment),
          icon: const Icon(Icons.play_arrow),
          label: Text(t.messaging.media.play),
        ),
      );
    }
    return Center(
      child: Icon(Icons.description_outlined, size: AppSpacing.huge),
    );
  }

  @override
  Widget build(BuildContext context) {
    final labels = t.messaging.media;
    if (!chatAuthorizationMatches(
      ref.watch(authControllerProvider),
      widget.actor,
    )) {
      return Scaffold(body: Center(child: Text(t.shared.loading)));
    }
    final selected = _selected.isEmpty
        ? null
        : _selected[_previewIndex.clamp(0, _selected.length - 1)];
    return Scaffold(
      key: const ValueKey('chat-media-preview-screen'),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: t.shared.close,
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close),
        ),
        title: Text(
          selected?.filename ?? labels.preview,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (selected != null && selected.mimeType.startsWith('image/'))
            IconButton(
              key: const ValueKey('chat-preview-edit-image'),
              tooltip: labels.edit_image,
              onPressed: _busy ? null : () => _editImage(selected),
              icon: const Icon(Icons.edit_outlined),
            ),
          IconButton(
            tooltip: labels.limits,
            icon: const Icon(Icons.info_outline),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => Consumer(
                builder: (context, ref, _) {
                  if (!chatAuthorizationMatches(
                    ref.watch(authControllerProvider),
                    widget.actor,
                  )) {
                    return const SizedBox.shrink();
                  }
                  return AlertDialog(
                    scrollable: true,
                    title: Text(labels.preview),
                    content: Text(
                      [
                        if (selected != null)
                          labels.size_label(
                            size: (selected.byteCount / 1048576)
                                .toStringAsFixed(1),
                          ),
                        labels.limits,
                      ].join('\n'),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(t.shared.close),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          if (selected != null)
            IconButton(
              key: const ValueKey('chat-preview-discard'),
              tooltip: labels.discard,
              onPressed: _busy ? null : () => _remove(selected),
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            if (_busy) const LinearProgressIndicator(),
            Expanded(
              key: const ValueKey('chat-preview-canvas'),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: SizedBox.expand(
                  child: selected == null
                      ? Center(
                          child: Text(
                            _busy ? labels.preparing : labels.preview,
                          ),
                        )
                      : _previewContent(selected),
                ),
              ),
            ),
            if (_failed)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Text(
                  labels.selection_error,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: TextField(
                    key: const ValueKey('chat-preview-caption'),
                    controller: _caption,
                    minLines: 1,
                    maxLines: 3,
                    maxLength: ChatMessageLimits.textCharacters,
                    decoration: InputDecoration(
                      hintText: labels.caption,
                      counterText: '',
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      key: const ValueKey('chat-preview-filmstrip'),
                      height: 64,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _selected.length + 1,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpacing.xs),
                        itemBuilder: (_, index) => index < _selected.length
                            ? _thumbnail(index)
                            : SizedBox(
                                width: 60,
                                child: PopupMenuButton<int>(
                                  key: const ValueKey('chat-preview-add'),
                                  tooltip: labels.attach,
                                  enabled: !_busy,
                                  onSelected: _select,
                                  icon: const Icon(Icons.add),
                                  itemBuilder: (_) => [
                                    for (final (kind, label) in [
                                      labels.photos_videos,
                                      labels.documents,
                                      labels.audio,
                                    ].indexed)
                                      PopupMenuItem(
                                        value: kind,
                                        child: Text(label),
                                      ),
                                  ],
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Badge(
                    label: Text('${_selected.length}'),
                    isLabelVisible: _selected.isNotEmpty,
                    child: IconButton.filled(
                      key: const ValueKey('chat-preview-send'),
                      tooltip: _busy
                          ? labels.preparing
                          : t.academic.send_message,
                      onPressed: _busy || _selected.isEmpty ? null : _send,
                      icon: const Icon(Icons.send),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
