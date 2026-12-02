import 'package:horus/core/theme/app_spacing.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/features/feed/domain/feed_media.dart';
import 'package:horus/features/feed/presentation/widgets/full_screen_gallery.dart';
import 'package:horus/features/feed/presentation/widgets/video_feed_item.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

class MediaGrid extends StatefulWidget {
  final List<String> mediaUrls;
  final double borderRadius;
  final double? aspectRatio;
  final bool mosaic;
  final BoxFit imageFit;

  const MediaGrid({
    super.key,
    required this.mediaUrls,
    this.borderRadius = 0,
    this.aspectRatio,
    this.mosaic = false,
    this.imageFit = BoxFit.contain,
  });

  @override
  State<MediaGrid> createState() => _MediaGridState();
}

class _MediaGridState extends State<MediaGrid> {
  final _controller = PageController();
  int _index = 0;
  bool _galleryOpen = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _preloadAdjacent(_index);
  }

  @override
  void didUpdateWidget(covariant MediaGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.mediaUrls, widget.mediaUrls)) {
      _index = 0;
      if (_controller.hasClients) _controller.jumpToPage(0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _navigate(int offset) {
    final target = _index + offset;
    if (target < 0 || target >= widget.mediaUrls.length) return;
    _controller.animateToPage(
      target,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  Future<void> _openGallery([int? selectedIndex]) async {
    if (selectedIndex != null) _index = selectedIndex;
    setState(() => _galleryOpen = true);
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => FullScreenGallery(
          mediaUrls: List.of(widget.mediaUrls),
          initialIndex: _index,
        ),
      ),
    );
    if (mounted) setState(() => _galleryOpen = false);
  }

  void _preloadAdjacent(int index) {
    final width =
        (MediaQuery.sizeOf(context).width *
                MediaQuery.devicePixelRatioOf(context))
            .round()
            .clamp(480, 1600);
    for (final adjacent in [index - 1, index + 1]) {
      if (adjacent < 0 || adjacent >= widget.mediaUrls.length) continue;
      final url = widget.mediaUrls[adjacent];
      if (!isVideoMediaUrl(url)) {
        precacheImage(
          CachedNetworkImageProvider(url, maxWidth: width),
          context,
          onError: (_, _) {},
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.mediaUrls.isEmpty) return const SizedBox.shrink();
    if (widget.mosaic &&
        widget.mediaUrls.length > 1 &&
        widget.mediaUrls.every((url) => !isVideoMediaUrl(url))) {
      return _imageMosaic(context);
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Focus(
      onKeyEvent: (_, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;
        if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
          _navigate(rtl ? -1 : 1);
          return KeyEventResult.handled;
        }
        if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
          _navigate(rtl ? 1 : -1);
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: AspectRatio(
          aspectRatio: widget.aspectRatio ?? 16 / 10,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  dragDevices: {
                    PointerDeviceKind.touch,
                    PointerDeviceKind.mouse,
                    PointerDeviceKind.trackpad,
                    PointerDeviceKind.stylus,
                  },
                ),
                child: PageView.builder(
                  controller: _controller,
                  itemCount: widget.mediaUrls.length,
                  onPageChanged: (index) {
                    setState(() => _index = index);
                    _preloadAdjacent(index);
                  },
                  itemBuilder: (context, index) => _media(context, index),
                ),
              ),
              if (widget.mediaUrls.length > 1) ...[
                PositionedDirectional(
                  top: 8,
                  end: 8,
                  child: Semantics(
                    liveRegion: true,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.neutral900.withValues(alpha: .8),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_index + 1} / ${widget.mediaUrls.length}',
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(color: AppColors.white),
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _arrow(context, previous: true, enabled: _index > 0),
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: _arrow(
                    context,
                    previous: false,
                    enabled: _index < widget.mediaUrls.length - 1,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _imageMosaic(BuildContext context) {
    final count = widget.mediaUrls.length.clamp(2, 4);
    Widget tile(int index) => _mosaicTile(context, index, count);
    final Widget layout;
    if (count == 3) {
      layout = Row(
        children: [
          Expanded(child: tile(0)),
          const SizedBox(width: 2),
          Expanded(
            child: Column(
              children: [
                Expanded(child: tile(1)),
                const SizedBox(height: 2),
                Expanded(child: tile(2)),
              ],
            ),
          ),
        ],
      );
    } else {
      layout = GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: count,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 2,
          crossAxisSpacing: 2,
          childAspectRatio:
              (widget.aspectRatio ?? 16 / 10) * (count == 2 ? 0.5 : 1),
        ),
        itemBuilder: (context, index) => tile(index),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: AspectRatio(
        aspectRatio: widget.aspectRatio ?? 16 / 10,
        child: layout,
      ),
    );
  }

  Widget _mosaicTile(BuildContext context, int index, int count) {
    final remaining = widget.mediaUrls.length - count;
    return Semantics(
      button: true,
      label: t.feed.openMedia,
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        child: InkWell(
          onTap: () => _openGallery(index),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: widget.mediaUrls[index],
                fit: BoxFit.cover,
                placeholder: (_, _) => const HorusLoadingState(inline: true),
                errorWidget: (_, _, _) => Center(
                  child: Icon(
                    Icons.broken_image_outlined,
                    semanticLabel: t.feed.mediaUnavailable,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (index == count - 1 && remaining > 0)
                ColoredBox(
                  color: AppColors.neutral900.withValues(alpha: .65),
                  child: Center(
                    child: Text(
                      '+$remaining',
                      textDirection: TextDirection.ltr,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _arrow(
    BuildContext context, {
    required bool previous,
    required bool enabled,
  }) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xs),
      child: IconButton.filledTonal(
        tooltip: previous ? t.extracted.previous : t.extracted.next,
        onPressed: enabled ? () => _navigate(previous ? -1 : 1) : null,
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          backgroundColor: Theme.of(
            context,
          ).colorScheme.surface.withValues(alpha: .94),
        ),
        icon: Icon(previous != rtl ? Icons.chevron_left : Icons.chevron_right),
      ),
    );
  }

  Widget _media(BuildContext context, int index) {
    final url = widget.mediaUrls[index];
    if (isVideoMediaUrl(url)) {
      return Stack(
        fit: StackFit.expand,
        children: [
          if (index == _index)
            VideoFeedItem(
              key: ValueKey(url),
              videoUrl: url,
              active: !_galleryOpen,
            )
          else
            Center(
              child: Icon(
                Icons.play_circle_outline,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          PositionedDirectional(
            top: 4,
            start: 4,
            child: IconButton.filledTonal(
              tooltip: t.feed.openMedia,
              onPressed: _openGallery,
              icon: const Icon(Icons.fullscreen),
            ),
          ),
        ],
      );
    }
    return Semantics(
      button: true,
      label: t.feed.openMedia,
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        child: InkWell(
          onTap: _openGallery,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final decodeWidth =
                  (constraints.maxWidth *
                          MediaQuery.devicePixelRatioOf(context))
                      .round()
                      .clamp(480, 1600);
              return CachedNetworkImage(
                imageUrl: url,
                memCacheWidth: decodeWidth,
                fit: widget.imageFit,
                width: double.infinity,
                height: double.infinity,
                placeholder: (_, _) => const HorusLoadingState(inline: true),
                errorWidget: (_, _, _) => Center(
                  child: Icon(
                    Icons.broken_image_outlined,
                    semanticLabel: t.feed.mediaUnavailable,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
