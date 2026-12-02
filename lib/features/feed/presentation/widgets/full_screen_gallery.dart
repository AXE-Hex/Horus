import 'package:horus/core/theme/app_spacing.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/features/feed/domain/feed_media.dart';
import 'package:horus/features/feed/presentation/widgets/video_feed_item.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

class FullScreenGallery extends StatefulWidget {
  final List<String> mediaUrls;
  final int initialIndex;

  const FullScreenGallery({
    super.key,
    required this.mediaUrls,
    this.initialIndex = 0,
  });

  @override
  State<FullScreenGallery> createState() => _FullScreenGalleryState();
}

class _FullScreenGalleryState extends State<FullScreenGallery> {
  late int _index;
  late final PageController _controller;
  final ScrollController _thumbnailsController = ScrollController();

  @override
  void initState() {
    super.initState();
    _index = widget.mediaUrls.isEmpty
        ? 0
        : widget.initialIndex.clamp(0, widget.mediaUrls.length - 1);
    _controller = PageController(initialPage: _index);
    WidgetsBinding.instance.addPostFrameCallback((_) => _revealThumbnail());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _preloadAdjacent();
  }

  void _preloadAdjacent() {
    final width =
        (MediaQuery.sizeOf(context).width *
                MediaQuery.devicePixelRatioOf(context))
            .round()
            .clamp(480, 2560);
    for (final index in [_index - 1, _index + 1]) {
      if (index < 0 || index >= widget.mediaUrls.length) continue;
      final url = widget.mediaUrls[index];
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
  void dispose() {
    _controller.dispose();
    _thumbnailsController.dispose();
    super.dispose();
  }

  void _navigate(int offset) {
    final target = _index + offset;
    if (target < 0 || target >= widget.mediaUrls.length) return;
    _navigateTo(target);
  }

  void _navigateTo(int target) {
    if (!_controller.hasClients || target == _index) return;
    _controller.animateToPage(
      target,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Focus(
      autofocus: true,
      onKeyEvent: (_, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;
        if (event.logicalKey == LogicalKeyboardKey.escape) {
          Navigator.of(context).maybePop();
          return KeyEventResult.handled;
        }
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
      child: Scaffold(
        backgroundColor: AppColors.neutral900,
        appBar: AppBar(
          backgroundColor: AppColors.neutral900,
          foregroundColor: AppColors.white,
          leading: IconButton(
            tooltip: t.shared.close,
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: Semantics(
            liveRegion: true,
            child: Text(
              widget.mediaUrls.isEmpty
                  ? t.feed.mediaUnavailable
                  : '${_index + 1} / ${widget.mediaUrls.length}',
              textDirection: TextDirection.ltr,
            ),
          ),
        ),
        body: widget.mediaUrls.isEmpty
            ? Center(
                child: Text(
                  t.feed.mediaUnavailable,
                  style: const TextStyle(color: AppColors.white),
                ),
              )
            : SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: Stack(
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
                            child: PhotoViewGallery.builder(
                              pageController: _controller,
                              itemCount: widget.mediaUrls.length,
                              onPageChanged: (index) {
                                setState(() => _index = index);
                                _preloadAdjacent();
                              },
                              builder: (context, index) {
                                final url = widget.mediaUrls[index];
                                if (isVideoMediaUrl(url)) {
                                  return PhotoViewGalleryPageOptions.customChild(
                                    child: index == _index
                                        ? Center(
                                            child: VideoFeedItem(
                                              key: ValueKey(url),
                                              videoUrl: url,
                                              autoPlay: true,
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                                    disableGestures: true,
                                    initialScale:
                                        PhotoViewComputedScale.contained,
                                    minScale: PhotoViewComputedScale.contained,
                                    maxScale: PhotoViewComputedScale.contained,
                                  );
                                }
                                final width =
                                    (MediaQuery.sizeOf(context).width *
                                            MediaQuery.devicePixelRatioOf(
                                              context,
                                            ))
                                        .round()
                                        .clamp(480, 2560);
                                return PhotoViewGalleryPageOptions(
                                  imageProvider: CachedNetworkImageProvider(
                                    url,
                                    maxWidth: width,
                                  ),
                                  initialScale:
                                      PhotoViewComputedScale.contained,
                                  minScale: PhotoViewComputedScale.contained,
                                  maxScale: PhotoViewComputedScale.covered * 3,
                                  errorBuilder: (_, _, _) => Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.broken_image_outlined,
                                          color: AppColors.white,
                                        ),
                                        Text(
                                          t.feed.mediaUnavailable,
                                          style: const TextStyle(
                                            color: AppColors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                              loadingBuilder: (_, _) => const Center(
                                child: CircularProgressIndicator(),
                              ),
                              backgroundDecoration: const BoxDecoration(
                                color: AppColors.neutral900,
                              ),
                            ),
                          ),
                          if (widget.mediaUrls.length > 1) ...[
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: _arrow(
                                previous: true,
                                enabled: _index > 0,
                              ),
                            ),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: _arrow(
                                previous: false,
                                enabled: _index < widget.mediaUrls.length - 1,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (widget.mediaUrls.length > 1) _thumbnailStrip(),
                  ],
                ),
              ),
      ),
    );
  }

  void _revealThumbnail() {
    if (!mounted || !_thumbnailsController.hasClients) return;
    final position = _thumbnailsController.position;
    final offset = (_index * 68.0 - (position.viewportDimension - 60) / 2)
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    _thumbnailsController.jumpTo(offset);
  }

  Widget _thumbnailStrip() => SizedBox(
    height: 76,
    child: ListView.separated(
      controller: _thumbnailsController,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: widget.mediaUrls.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (context, index) {
        final selected = index == _index;
        final url = widget.mediaUrls[index];
        return Semantics(
          button: true,
          selected: selected,
          label:
              '${t.feed.openMedia} ${index + 1} / ${widget.mediaUrls.length}',
          child: InkWell(
            onTap: () => _navigateTo(index),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 60,
              decoration: BoxDecoration(
                border: Border.all(
                  color: selected ? AppColors.gold500 : AppColors.transparent,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              clipBehavior: Clip.antiAlias,
              child: isVideoMediaUrl(url)
                  ? const Icon(
                      Icons.play_circle_outline,
                      color: AppColors.white,
                    )
                  : CachedNetworkImage(
                      imageUrl: url,
                      memCacheWidth: 160,
                      fit: BoxFit.cover,
                      errorWidget: (_, _, _) => const Icon(
                        Icons.broken_image_outlined,
                        color: AppColors.white,
                      ),
                    ),
            ),
          ),
        );
      },
    ),
  );

  Widget _arrow({required bool previous, required bool enabled}) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: IconButton.filledTonal(
        tooltip: previous ? t.extracted.previous : t.extracted.next,
        onPressed: enabled ? () => _navigate(previous ? -1 : 1) : null,
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
        icon: Icon(previous != rtl ? Icons.chevron_left : Icons.chevron_right),
      ),
    );
  }
}
