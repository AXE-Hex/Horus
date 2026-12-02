import '../providers/chat_privacy_provider.dart';
import 'chat_message_status.dart';
import '../../domain/chat_voice_audio.dart';
import '../providers/chat_audio_kind_provider.dart';
import 'chat_media_presentation.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/shared/utils/directional_icons.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import '../../data/models/chat_attachment.dart';
import '../../data/repositories/chat_media_repository.dart';
import '../../data/services/export/chat_media_export.dart';
import '../providers/chat_media_provider.dart';
import 'chat_binary_player.dart';

class ChatMessageAttachments extends ConsumerWidget {
  const ChatMessageAttachments({
    super.key,
    required this.message,
    this.compactBubble = false,
    this.footer,
    this.header,
    this.avatar,
    this.showExports = false,
    this.foreground,
  });
  final MessageRecord message;
  final bool compactBubble, showExports;
  final Color? foreground;
  final Widget? footer, header, avatar;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(chatMediaSupportedProvider).asData?.value != true ||
        message.deletedAt != null ||
        message.status == MessageStatus.deleted) {
      return const SizedBox.shrink();
    }
    final index = ref
        .watch(chatAttachmentIndexProvider(message.conversationId))
        .asData
        ?.value;
    if (index == null) return const SizedBox.shrink();
    final assets =
        index[message.id] ??
        ref
            .watch(
              chatMessageAttachmentsProvider((message.id, message.createdAt)),
            )
            .asData
            ?.value;
    if (assets == null || assets.isEmpty) return const SizedBox.shrink();
    final visual = assets
        .where(
          (a) =>
              a.mimeType.startsWith('image/') ||
              a.mimeType.startsWith('video/'),
        )
        .toList();
    final documents = assets.where((a) => !visual.contains(a)).toList();
    final voice =
        assets.length == 1 &&
        assets.single.mimeType == 'audio/wav' &&
        ref.watch(chatAudioKindProvider(assets.single.id)).asData?.value ==
            ChatAudioKind.voiceNote;
    Widget? tail;
    if (compactBubble) {
      tail = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!voice &&
                message.content.trim().isNotEmpty &&
                message.content != t.messaging.attachment)
              Text(
                message.content,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: foreground),
              ),
            ?footer,
          ],
        ),
      );
    }
    Widget tile(ChatAttachment asset, {double? height, Widget? foot}) =>
        _AttachmentTile(
          key: ValueKey(asset.id),
          attachment: asset,
          images: visual,
          tileHeight: height,
          footer: foot,
          header: visual.length <= 1 ? header : null,
          voice: voice,
          avatar: avatar,
          showExports: showExports,
          foreground: foreground,
          timestamp: ChatMessageStatus(
            message: message,
            currentUserId: null,
            foreground: AppColors.neutral100,
          ),
        );
    if (visual.length == 1 && documents.isEmpty) {
      return tile(visual.single, foot: tail);
    }
    if (voice) return tile(assets.single, foot: tail);
    return LayoutBuilder(
      builder: (context, c) {
        final width = c.maxWidth.clamp(0, 320).toDouble();
        final half = (width - 2) / 2;
        return SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?header,
              if (visual.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Wrap(
                    spacing: 2,
                    runSpacing: 2,
                    children: [
                      for (final (index, asset) in visual.take(4).indexed)
                        SizedBox(
                          width: visual.length == 3 && index == 0
                              ? width
                              : half,
                          child: Stack(
                            children: [
                              tile(asset, height: half),
                              if (index == 3 && visual.length > 4)
                                Positioned.fill(
                                  child: Material(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.scrim.withValues(alpha: .65),
                                    child: InkWell(
                                      onTap: () => Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => _ImageViewer(
                                            actor: ref.read(
                                              authControllerProvider,
                                            ),
                                            images: visual,
                                            initial: 3,
                                          ),
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          '+${visual.length - 4}',
                                          semanticsLabel: t.messaging.workspace
                                              .more_media(
                                                count: visual.length - 4,
                                              ),
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineMedium
                                              ?.copyWith(
                                                color: AppColors.white,
                                              ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              for (final asset in documents) tile(asset),
              ?tail,
            ],
          ),
        );
      },
    );
  }
}

class ChatMediaLoadState extends ConsumerWidget {
  const ChatMediaLoadState({super.key, required this.conversationId});
  final String conversationId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(chatMediaSupportedProvider).asData?.value != true) {
      return const SizedBox.shrink();
    }
    final index = ref.watch(chatAttachmentIndexProvider(conversationId));
    if (!index.hasError) return const SizedBox.shrink();
    return TextButton.icon(
      onPressed: () =>
          ref.invalidate(chatAttachmentIndexProvider(conversationId)),
      icon: const Icon(Icons.refresh),
      label: Text(t.shared.retry),
    );
  }
}

class _AttachmentTile extends ConsumerStatefulWidget {
  const _AttachmentTile({
    super.key,
    required this.attachment,
    required this.images,
    this.tileHeight,
    this.footer,
    this.header,
    this.voice = false,
    this.avatar,
    this.showExports = false,
    this.foreground,
    this.timestamp,
  });
  final ChatAttachment attachment;
  final List<ChatAttachment> images;
  final double? tileHeight;
  final Widget? footer, header, avatar;
  final bool voice, showExports;
  final Color? foreground;
  final Widget? timestamp;
  @override
  ConsumerState<_AttachmentTile> createState() => _AttachmentTileState();
}

class _AttachmentTileState extends ConsumerState<_AttachmentTile> {
  bool _preview = false;
  bool _exporting = false;
  final _cancel = Completer<void>();
  @override
  void dispose() {
    if (!_cancel.isCompleted) _cancel.complete();
    super.dispose();
  }

  Future<void> _export(bool share) async {
    final actor = ref.read(authControllerProvider);
    final approved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(t.messaging.media.export_notice),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.shared.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              share ? t.messaging.media.share : t.messaging.media.download,
            ),
          ),
        ],
      ),
    );
    if (!mounted ||
        approved != true ||
        !identical(ref.read(authControllerProvider), actor)) {
      return;
    }
    setState(() => _exporting = true);
    try {
      // Reauthorize every export; an earlier thumbnail cache is not permission.
      final bytes = await ref
          .read(chatMediaRepositoryProvider)
          .download(actor.user!.id, widget.attachment.id);
      if (!mounted || !identical(ref.read(authControllerProvider), actor)) {
        return;
      }
      await exportChatMedia(
        bytes,
        widget.attachment.filename,
        widget.attachment.mimeType,
        share: share,
        cancellation: _cancel.future,
      );
    } catch (_) {
      if (mounted && identical(ref.read(authControllerProvider), actor)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.messaging.media.export_failed)),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final actor = ref.watch(authControllerProvider);
    ref.listen(authControllerProvider, (previous, next) {
      if (previous?.user?.id != next.user?.id && !_cancel.isCompleted) {
        _cancel.complete();
      }
    });
    final asset = widget.attachment;
    final image = asset.mimeType.startsWith('image/');
    final playable =
        asset.mimeType.startsWith('audio/') ||
        asset.mimeType.startsWith('video/');
    final video = asset.mimeType.startsWith('video/');
    final bytes = image || video || _preview
        ? ref.watch(chatAttachmentBytesProvider(asset.id))
        : null;
    if (image || video || widget.voice) {
      final visual =
          (bytes ?? ref.watch(chatAttachmentBytesProvider(asset.id)))!.when(
            loading: () => const SizedBox(
              width: 160,
              height: 80,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => SizedBox(
              width: 160,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    error is TimeoutException
                        ? t.messaging.media.playback_timeout
                        : t.messaging.unavailable,
                  ),
                  TextButton(
                    onPressed: () =>
                        ref.invalidate(chatAttachmentBytesProvider(asset.id)),
                    child: Text(t.shared.retry),
                  ),
                ],
              ),
            ),
            data: (raw) {
              final data = Uint8List.fromList(raw);
              void open() => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => _ImageViewer(
                    actor: actor,
                    images: widget.images,
                    initial: widget.images.indexWhere((a) => a.id == asset.id),
                  ),
                ),
              );
              final foot = Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.footer != null) widget.footer!,
                  if (widget.showExports)
                    Wrap(
                      children: [
                        IconButton(
                          tooltip: t.messaging.media.download,
                          onPressed: _exporting ? null : () => _export(false),
                          icon: const Icon(Icons.download_outlined),
                        ),
                        if (canShareChatMedia)
                          IconButton(
                            tooltip: t.messaging.media.share,
                            onPressed: _exporting ? null : () => _export(true),
                            icon: const Icon(Icons.share_outlined),
                          ),
                      ],
                    ),
                ],
              );
              if (image) {
                return ChatContentImage(
                  bytes: data,
                  label: asset.filename,
                  tileHeight: widget.tileHeight,
                  onTap: open,
                  footer: foot,
                );
              }
              return ChatBinaryPlayer(
                bytes: data,
                onReload: () =>
                    ref.invalidate(chatAttachmentBytesProvider(asset.id)),
                mimeType: asset.mimeType,
                owner: actor.user!.id,
                autoInitialize: video,
                autoPlay: false,
                poster: video,
                posterHeight: widget.tileHeight,
                compactAudio: widget.voice,
                trailingActionSpace: widget.voice ? 48 : 0,
                foreground: widget.foreground,
                avatar: widget.avatar,
                knownDuration: Duration(milliseconds: asset.durationMs ?? 0),
                footer: foot,
                timestamp: widget.timestamp,
                onOpen: video ? open : null,
              );
            },
          );
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [if (widget.header != null) widget.header!, visual],
        ),
      );
    }
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.all(image || video ? 2 : 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!image && !video)
              Row(
                children: [
                  Icon(
                    playable
                        ? Icons.graphic_eq
                        : asset.mimeType == 'application/pdf'
                        ? Icons.picture_as_pdf_outlined
                        : Icons.description_outlined,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      asset.filename,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                ],
              ),
            if (playable && asset.durationMs != null && !_preview)
              Text(
                t.messaging.media.duration(
                  time: '${asset.durationMs! ~/ 1000}',
                ),
              ),
            if (bytes != null)
              bytes.when(
                loading: () => const SizedBox(
                  height: 100,
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, _) => TextButton(
                  onPressed: () =>
                      ref.invalidate(chatAttachmentBytesProvider(asset.id)),
                  child: Text(t.shared.retry),
                ),
                data: (raw) {
                  final data = Uint8List.fromList(raw);
                  return ChatBinaryPlayer(
                    autoInitialize: true,
                    autoPlay: true,
                    bytes: data,
                    mimeType: asset.mimeType,
                    owner: actor.user!.id,
                  );
                },
              ),
            if (playable && !video && !_preview)
              TextButton.icon(
                onPressed: () => setState(() => _preview = true),
                icon: const Icon(Icons.play_arrow),
                label: Text(t.messaging.media.play),
              ),
            if (!image && !playable)
              Text(
                t.messaging.media.not_scanned,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            Wrap(
              children: [
                IconButton(
                  tooltip: t.messaging.media.download,
                  onPressed: _exporting ? null : () => _export(false),
                  icon: const Icon(Icons.download_outlined),
                ),
                if (canShareChatMedia)
                  IconButton(
                    tooltip: t.messaging.media.share,
                    onPressed: _exporting ? null : () => _export(true),
                    icon: const Icon(Icons.share_outlined),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ImageViewer extends ConsumerStatefulWidget {
  const _ImageViewer({
    required this.actor,
    required this.images,
    required this.initial,
  });
  final AuthState actor;
  final List<ChatAttachment> images;
  final int initial;
  @override
  ConsumerState<_ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends ConsumerState<_ImageViewer> {
  late final _pages = PageController(initialPage: widget.initial);
  late int _index = widget.initial;
  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!chatAuthorizationMatches(
      ref.watch(authControllerProvider),
      widget.actor,
    )) {
      return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    }
    return Scaffold(
      appBar: AppBar(title: Text(widget.images[_index].filename)),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pages,
              itemCount: widget.images.length,
              onPageChanged: (v) => setState(() => _index = v),
              itemBuilder: (context, index) {
                final asset = widget.images[index];
                return ref
                    .watch(chatAttachmentBytesProvider(asset.id))
                    .when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (_, _) => Center(
                        child: TextButton(
                          onPressed: () => ref.invalidate(
                            chatAttachmentBytesProvider(asset.id),
                          ),
                          child: Text(t.shared.retry),
                        ),
                      ),
                      data: (bytes) => asset.mimeType.startsWith('video/')
                          ? Center(
                              child: ChatBinaryPlayer(
                                bytes: Uint8List.fromList(bytes),
                                onReload: () => ref.invalidate(
                                  chatAttachmentBytesProvider(asset.id),
                                ),
                                mimeType: asset.mimeType,
                                owner: widget.actor.user!.id,
                                autoInitialize: index == _index,
                                active: index == _index,
                                autoPlay: false,
                              ),
                            )
                          : InteractiveViewer(
                              minScale: 1,
                              maxScale: 4,
                              child: Center(
                                child: Image.memory(
                                  Uint8List.fromList(bytes),
                                  cacheWidth: 2048,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                    );
              },
            ),
          ),
          if (widget.images.length > 1)
            SafeArea(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: t.extracted.previous,
                    onPressed: _index == 0
                        ? null
                        : () => _pages.previousPage(
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOut,
                          ),
                    icon: Icon(directionalChevron(context, forward: false)),
                  ),
                  Text('${_index + 1} / ${widget.images.length}'),
                  IconButton(
                    tooltip: t.extracted.next,
                    onPressed: _index + 1 == widget.images.length
                        ? null
                        : () => _pages.nextPage(
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOut,
                          ),
                    icon: Icon(directionalChevron(context, forward: true)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
