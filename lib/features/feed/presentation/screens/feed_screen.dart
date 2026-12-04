import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:horus/core/i18n/relative_time.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/utils/content_direction.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:horus/shared/widgets/horus_bottom_sheet.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:horus/shared/widgets/app_text_field.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/app_skeleton.dart';
import 'package:horus/shared/widgets/horus_feature_banner.dart';

import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/feed/data/repositories/post_repository.dart';
import 'package:horus/features/feed/domain/models/post_model.dart';
import 'package:horus/features/feed/domain/feed_media.dart';
import 'package:horus/features/feed/domain/post_link.dart';
import 'package:horus/features/feed/presentation/providers/feed_provider.dart';
import 'package:horus/features/feed/presentation/widgets/media_grid.dart';
import 'package:horus/features/feed/presentation/widgets/link_preview_widget.dart';

part 'feed_post_card.dart';
part 'feed_post_options.dart';
part 'feed_comments.dart';
part 'feed_comment_widgets.dart';
part 'feed_post_grid.dart';
part 'feed_reference_panels.dart';

// Existing modal and skeleton consumers share these palette aliases.
const _kPrimary = AppColors.navy600;
const _kGold = AppColors.gold500;
const _kDanger = AppColors.danger;
const _kSurface = AppColors.darkSurfaceElevated;
const _kBg = AppColors.darkBackground;
const _kBorderLight = AppColors.neutral200;

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(feedProvider);
    final auth = ref.watch(authControllerProvider);
    final controller = ref.read(feedProvider.notifier);
    final canPost = canAccessRouteForState('/create-post', auth);
    final posts = feed.asData?.value ?? const <PostModel>[];
    final visible = posts;
    final filter = controller.filter;

    return Scaffold(
      backgroundColor: AppColors.transparent,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: controller.refresh,
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification.metrics.axis == Axis.vertical &&
                          notification.metrics.extentAfter < 520 &&
                          controller.hasMore &&
                          !controller.isLoadingMore) {
                        controller.loadMore();
                      }
                      return false;
                    },
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        const SliverToBoxAdapter(child: SizedBox(height: 12)),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              12,
                              0,
                              12,
                              12,
                            ),
                            child: HorusFeatureBanner(
                              key: const ValueKey('feed-university-banner'),
                              imageAlignment: Alignment.center,
                              title: t.auth.login.welcome,
                              subtitle: t.feed.shareThoughts,
                            ),
                          ),
                        ),
                        if (canPost)
                          SliverToBoxAdapter(child: _QuickPostBar(auth: auth)),
                        SliverToBoxAdapter(
                          child: _FeedContentWidth(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    for (final option
                                        in <(FeedFilter?, String)>[
                                          (FeedFilter.all, t.academic.all),
                                          (
                                            FeedFilter.announcements,
                                            t.extracted.announcements,
                                          ),
                                        ])
                                      Padding(
                                        padding:
                                            const EdgeInsetsDirectional.only(
                                              end: 8,
                                            ),
                                        child: Tooltip(
                                          message: option.$1 == null
                                              ? t.feed.filterUnavailable
                                              : '',
                                          child: ChoiceChip(
                                            label: Text(option.$2),
                                            selected:
                                                option.$1 != null &&
                                                filter == option.$1,
                                            showCheckmark: false,
                                            selectedColor: AppColors.gold500,
                                            labelStyle: Theme.of(context)
                                                .textTheme
                                                .labelSmall
                                                ?.copyWith(
                                                  color:
                                                      option.$1 != null &&
                                                          filter == option.$1
                                                      ? AppColors.navy950
                                                      : Theme.of(
                                                          context,
                                                        ).colorScheme.onSurface,
                                                  fontWeight:
                                                      option.$1 != null &&
                                                          filter == option.$1
                                                      ? FontWeight.w600
                                                      : FontWeight.w400,
                                                ),
                                            onSelected: option.$1 == null
                                                ? null
                                                : (_) => controller
                                                      .selectFilter(option.$1!),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        feed.when(
                          data: (_) => visible.isEmpty
                              ? controller.hasMore ||
                                        controller.loadMoreError != null
                                    ? const SliverToBoxAdapter(
                                        child: SizedBox(height: 8),
                                      )
                                    : SliverFillRemaining(
                                        hasScrollBody: false,
                                        child: filter == FeedFilter.all
                                            ? const _EmptyFeedState()
                                            : HorusEmptyState(
                                                icon: LucideIcons.rss,
                                                title: t.feed.emptyTitle,
                                              ),
                                      )
                              : _FeedPostGrid(posts: visible),
                          loading: () => SliverList.builder(
                            itemCount: 3,
                            itemBuilder: (_, _) =>
                                const _FeedContentWidth(child: _PostSkeleton()),
                          ),
                          error: (_, _) => SliverFillRemaining(
                            hasScrollBody: false,
                            child: HorusErrorState(
                              message: t.academic.error,
                              onRetry: controller.refresh,
                            ),
                          ),
                        ),
                        if (feed.hasValue)
                          SliverToBoxAdapter(
                            child: _PaginationFooter(
                              isLoading: controller.isLoadingMore,
                              hasMore: controller.hasMore,
                              hasError: controller.loadMoreError != null,
                              onRetry: controller.loadMore,
                            ),
                          ),
                        const SliverToBoxAdapter(
                          child: SizedBox(height: AppSpacing.sectionSpacing),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _QuickPostBar extends StatelessWidget {
  const _QuickPostBar({required this.auth});
  final AuthState auth;

  @override
  Widget build(BuildContext context) => _FeedContentWidth(
    child: HorusCard(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              _AvatarWidget(
                avatarUrl: auth.profile?.avatarUrl,
                name: auth.profile?.fullName,
                radius: 19,
                highlighted: true,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('feed-create-prompt'),
                  style: OutlinedButton.styleFrom(
                    alignment: AlignmentDirectional.centerStart,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerLow,
                    textStyle: Theme.of(context).textTheme.bodySmall,
                    foregroundColor: Theme.of(
                      context,
                    ).colorScheme.onSurfaceVariant,
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () => context.push('/create-post'),
                  child: Text(
                    t.feed.shareThoughts,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const _FeedComposerActions(),
        ],
      ),
    ),
  );
}

class _FeedComposerActions extends StatelessWidget {
  const _FeedComposerActions();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final theme = Theme.of(context);
      final enlarged = MediaQuery.textScalerOf(context).scale(14) > 21;
      final showLabels = constraints.maxWidth >= 600 && !enlarged;
      final attachments = Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final option in [
            (PostType.image, LucideIcons.image, t.feed.addImage),
            (PostType.video, LucideIcons.video, t.feed.addVideo),
            (PostType.link, LucideIcons.link, t.feed.filterLinks),
          ])
            if (showLabels)
              TextButton.icon(
                style: TextButton.styleFrom(
                  backgroundColor: theme.colorScheme.surfaceContainerLow,
                  foregroundColor: theme.colorScheme.onSurface,
                  textStyle: theme.textTheme.labelSmall,
                  shape: const StadiumBorder(),
                  minimumSize: const Size(48, 48),
                ),
                onPressed: () =>
                    context.push('/create-post', extra: {'type': option.$1}),
                icon: Icon(option.$2, size: 16),
                label: Text(option.$3),
              )
            else
              IconButton.outlined(
                tooltip: option.$3,
                onPressed: () =>
                    context.push('/create-post', extra: {'type': option.$1}),
                icon: Icon(option.$2, size: 18),
              ),
        ],
      );
      final publish = FilledButton(
        key: const ValueKey('feed-create-post'),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.gold500,
          foregroundColor: AppColors.navy950,
        ),
        onPressed: () => context.push('/create-post'),
        child: Text(t.feed.createPost),
      );
      if (constraints.maxWidth < 420 || enlarged) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: attachments,
            ),
            const SizedBox(height: 8),
            publish,
          ],
        );
      }
      return Row(
        children: [
          Expanded(child: attachments),
          const SizedBox(width: 8),
          publish,
        ],
      );
    },
  );
}

class _FeedContentWidth extends StatelessWidget {
  const _FeedContentWidth({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: double.infinity, child: child);
}

class _PaginationFooter extends StatelessWidget {
  const _PaginationFooter({
    required this.isLoading,
    required this.hasMore,
    required this.hasError,
    required this.onRetry,
  });
  final bool isLoading;
  final bool hasMore;
  final bool hasError;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: HorusLoadingState(inline: true),
      );
    }
    if (hasError) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Center(
          child: TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(t.shared.retry),
          ),
        ),
      );
    }
    if (hasMore) {
      return Center(
        child: TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.expand_more),
          label: Text(t.feed.showMore),
        ),
      );
    }
    return const SizedBox(height: AppSpacing.fieldSpacing);
  }
}

// ─── Post Card ────────────────────────────────────────────────────────────────
