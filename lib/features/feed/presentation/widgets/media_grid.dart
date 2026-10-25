import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:horus/features/feed/presentation/widgets/video_feed_item.dart';
import 'package:horus/features/feed/presentation/widgets/full_screen_gallery.dart';

class MediaGrid extends StatelessWidget {
  final List<String> mediaUrls;
  final double borderRadius;

  const MediaGrid({
    super.key,
    required this.mediaUrls,
    this.borderRadius = 0.0, // Default to 0 for Facebook style
  });

  bool _isVideo(String url) {
    final lower = url.toLowerCase();
    return lower.endsWith('.mp4') ||
        lower.endsWith('.mov') ||
        lower.endsWith('.avi');
  }

  void _openGallery(BuildContext context, int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            FullScreenGallery(mediaUrls: mediaUrls, initialIndex: index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (mediaUrls.isEmpty) return const SizedBox.shrink();

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: AspectRatio(
        aspectRatio: _getAspectRatio(),
        child: _buildGrid(context),
      ),
    );
  }

  double _getAspectRatio() {
    final count = mediaUrls.length;
    if (count == 1) return 16 / 9;
    if (count == 2) return 1.5;
    return 1.2;
  }

  Widget _buildGrid(BuildContext context) {
    final count = mediaUrls.length;

    if (count == 1) {
      return _buildMediaItem(context, mediaUrls[0], 0, isLarge: true);
    } else if (count == 2) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _buildMediaItem(context, mediaUrls[0], 0)),
          const SizedBox(width: 2),
          Expanded(child: _buildMediaItem(context, mediaUrls[1], 1)),
        ],
      );
    } else if (count == 3) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 2, child: _buildMediaItem(context, mediaUrls[0], 0)),
          const SizedBox(width: 2),
          Expanded(
            flex: 1,
            child: Column(
              children: [
                Expanded(child: _buildMediaItem(context, mediaUrls[1], 1)),
                const SizedBox(height: 2),
                Expanded(child: _buildMediaItem(context, mediaUrls[2], 2)),
              ],
            ),
          ),
        ],
      );
    } else {
      return Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _buildMediaItem(context, mediaUrls[0], 0)),
                const SizedBox(width: 2),
                Expanded(child: _buildMediaItem(context, mediaUrls[1], 1)),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _buildMediaItem(context, mediaUrls[2], 2)),
                const SizedBox(width: 2),
                Expanded(
                  child: _buildMoreItem(context, mediaUrls[3], 3, count - 4),
                ),
              ],
            ),
          ),
        ],
      );
    }
  }

  Widget _buildMediaItem(
    BuildContext context,
    String url,
    int index, {
    bool isLarge = false,
  }) {
    Widget child;
    if (_isVideo(url)) {
      // Pass a non-autoplay video item or maybe just a thumbnail if possible
      child = VideoFeedItem(videoUrl: url);
    } else {
      final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
      final decodeWidth = (MediaQuery.sizeOf(context).width * devicePixelRatio)
          .round()
          .clamp(480, 1600);
      child = CachedNetworkImage(
        imageUrl: url,
        memCacheWidth: decodeWidth,
        fit: BoxFit.cover,
        width: double.infinity,
        height: isLarge ? null : double.infinity,
        placeholder: (context, url) => Container(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          child: const HorusLoadingState(inline: true),
        ),
        errorWidget: (context, url, error) => Container(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          child: Icon(
            Icons.broken_image_outlined,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            semanticLabel: t.feed.mediaUnavailable,
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      label: t.feed.openMedia,
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: () => _openGallery(context, index),
          child: Hero(tag: url, child: child),
        ),
      ),
    );
  }

  Widget _buildMoreItem(
    BuildContext context,
    String url,
    int index,
    int remaining,
  ) {
    return Stack(
      fit: StackFit.expand,
      children: [
        _buildMediaItem(context, url, index),
        if (remaining > 0)
          IgnorePointer(
            child: Container(
              color: AppColors.neutral900.withValues(alpha: 0.62),
              child: Center(
                child: Text(
                  '+$remaining',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
