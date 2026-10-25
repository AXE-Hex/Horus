import 'package:horus/core/theme/horus_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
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
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/feed/data/repositories/post_repository.dart';
import 'package:horus/features/feed/domain/models/post_model.dart';
import 'package:horus/features/feed/presentation/providers/feed_provider.dart';
import 'package:horus/features/feed/presentation/widgets/media_grid.dart';
import 'package:horus/features/feed/presentation/widgets/link_preview_widget.dart';

part 'feed_post_card.dart';
part 'feed_post_options.dart';
part 'feed_comments.dart';
part 'feed_comment_widgets.dart';
part 'feed_post_grid.dart';

// ─── Design Tokens ────────────────────────────────────────────────────────────
const _kPrimary = AppColors.navy600;
const _kGold = AppColors.gold500;
const _kDanger = AppColors.danger;
const _kSurface = AppColors.darkSurfaceElevated;
const _kBg = AppColors.darkBackground;
const _kBorderLight = AppColors.neutral200;

// ─── Feed Screen ──────────────────────────────────────────────────────────────
class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  @override
  Widget build(BuildContext context) {
    final feedState = ref.watch(feedProvider);
    final auth = ref.watch(authControllerProvider);
    final canPost = auth.hasPermission(RolePermission.createPost);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final feedController = ref.read(feedProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.transparent,
      body: RefreshIndicator(
        onRefresh: () => ref.read(feedProvider.notifier).refresh(),
        color: _kPrimary,
        backgroundColor: Theme.of(context).colorScheme.surface,
        displacement: 80,
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.extentAfter < 520 &&
                feedController.hasMore &&
                !feedController.isLoadingMore) {
              feedController.loadMore();
            }
            return false;
          },
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              // ── Header ──────────────────────────────────────────────────────
              _FeedHeader(canPost: canPost, isDark: isDark),
              SliverToBoxAdapter(
                child: _FeedContentWidth(
                  maxWidth: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: HorusFeatureBanner(
                      title: t.glass_ui.feed_title,
                      subtitle: t.glass_ui.feed_subtitle,
                    ),
                  ),
                ),
              ),

              // ── Story-style quick-post bar ───────────────────────────────────
              if (canPost)
                SliverToBoxAdapter(
                  child: _QuickPostBar(auth: auth, isDark: isDark),
                ),

              SliverToBoxAdapter(child: const SizedBox(height: 8)),

              // ── Posts ────────────────────────────────────────────────────────
              feedState.when(
                data: (posts) {
                  if (posts.isEmpty) {
                    return SliverFillRemaining(child: const _EmptyFeedState());
                  }
                  return _FeedPostGrid(posts: posts);
                },
                loading: () => SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) =>
                        const _FeedContentWidth(child: _PostSkeleton()),
                    childCount: 5,
                  ),
                ),
                error: (err, _) => SliverFillRemaining(
                  child: HorusErrorState(
                    message: t.academic.error,
                    onRetry: () => ref.read(feedProvider.notifier).refresh(),
                  ),
                ),
              ),

              if (feedState.hasValue)
                SliverToBoxAdapter(
                  child: _FeedContentWidth(
                    child: _PaginationFooter(
                      isLoading: feedController.isLoadingMore,
                      hasMore: feedController.hasMore,
                      hasError: feedController.loadMoreError != null,
                      onRetry: feedController.loadMore,
                    ),
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),

      // ── FAB ─────────────────────────────────────────────────────────────────
      floatingActionButton: canPost ? const _PostFab() : null,
    );
  }
}

// ─── Sliver App Bar / Header ──────────────────────────────────────────────────
class _FeedHeader extends StatelessWidget {
  final bool canPost;
  final bool isDark;
  const _FeedHeader({required this.canPost, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      floating: true,
      snap: true,
      expandedHeight: 110,
      backgroundColor: Theme.of(
        context,
      ).colorScheme.surface.withValues(alpha: .86),
      surfaceTintColor: AppColors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      shadowColor: AppColors.neutral900.withValues(alpha: 0.26),
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          14,
        ),
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_kPrimary, AppColors.navy400],
                ),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: const Icon(
                LucideIcons.rss,
                color: AppColors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                t.navigation.feed,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
        background: Container(
          decoration: const BoxDecoration(color: AppColors.transparent),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            56,
            AppSpacing.xl,
            0,
          ),
          child: Row(
            children: [
              Text(
                t.feed.latestUpdates,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        IconButton(
          onPressed: null,
          tooltip: t.feed.searchUnavailable,
          constraints: const BoxConstraints(
            minWidth: AppLayout.minimumTouchTarget,
            minHeight: AppLayout.minimumTouchTarget,
          ),
          icon: Icon(
            LucideIcons.search,
            size: 20,
            color: isDark
                ? AppColors.white.withValues(alpha: 0.70)
                : AppColors.neutral900.withValues(alpha: 0.54),
          ),
        ),
        IconButton(
          onPressed: null,
          tooltip: t.feed.filterUnavailable,
          constraints: const BoxConstraints(
            minWidth: AppLayout.minimumTouchTarget,
            minHeight: AppLayout.minimumTouchTarget,
          ),
          icon: Icon(
            LucideIcons.filter,
            size: 20,
            color: isDark
                ? AppColors.white.withValues(alpha: 0.70)
                : AppColors.neutral900.withValues(alpha: 0.54),
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

// ─── Quick Post Bar ───────────────────────────────────────────────────────────
class _QuickPostBar extends StatelessWidget {
  final AuthState auth;
  final bool isDark;
  const _QuickPostBar({required this.auth, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return _FeedContentWidth(
      child: HorusCard(
        margin: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            _AvatarWidget(
              avatarUrl: auth.profile?.avatarUrl,
              name: auth.profile?.fullName,
              radius: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Semantics(
                button: true,
                label: t.feed.createPost,
                child: Material(
                  color: AppColors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    onTap: () => context.push('/create-post'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.white.withValues(alpha: 0.05)
                            : AppColors.neutral100,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        t.feed.shareThoughts,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isDark
                              ? AppColors.white.withValues(alpha: 0.38)
                              : AppColors.neutral900.withValues(alpha: 0.38),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            _QuickActionBtn(
              icon: LucideIcons.image,
              color: HorusSemanticColors.of(context).success,
              onTap: () => context.push('/create-post'),
            ),
            const SizedBox(width: 6),
            _QuickActionBtn(
              icon: LucideIcons.video,
              color: _kDanger,
              onTap: () => context.push('/create-post'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _QuickActionBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: icon == LucideIcons.image ? t.feed.addImage : t.feed.addVideo,
      constraints: const BoxConstraints(
        minWidth: AppLayout.minimumTouchTarget,
        minHeight: AppLayout.minimumTouchTarget,
      ),
      style: IconButton.styleFrom(
        foregroundColor: color,
        backgroundColor: color.withValues(alpha: 0.12),
      ),
      icon: Icon(icon, size: 18),
    );
  }
}

// ─── FAB ──────────────────────────────────────────────────────────────────────
class _PostFab extends StatelessWidget {
  const _PostFab();

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () {
        HapticFeedback.mediumImpact();
        context.push('/create-post');
      },
      icon: const Icon(LucideIcons.plus),
      label: Text(t.feed.createPost),
    );
  }
}

class _FeedContentWidth extends StatelessWidget {
  const _FeedContentWidth({
    required this.child,
    this.maxWidth = AppLayout.readingWidth,
  });
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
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
    return SizedBox(height: hasMore ? AppSpacing.xxl : AppSpacing.lg);
  }
}

// ─── Post Card ────────────────────────────────────────────────────────────────
