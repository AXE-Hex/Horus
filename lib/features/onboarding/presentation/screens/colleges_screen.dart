import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/utils/responsive_helper.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/app_text_field.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_artwork.dart';

class CollegesScreen extends StatefulWidget {
  const CollegesScreen({
    super.key,
    this.isOnboarding = true,
    this.showSpotlight = false,
  });

  final bool isOnboarding;
  final bool showSpotlight;

  @override
  State<CollegesScreen> createState() => _CollegesScreenState();
}

class _CollegesScreenState extends State<CollegesScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = t.$meta.locale.languageCode == 'ar';
    final query = _search.text.trim().toLowerCase();
    final colleges = allColleges
        .where(
          (college) =>
              college.nameEn.toLowerCase().contains(query) ||
              college.nameAr.toLowerCase().contains(query),
        )
        .toList(growable: false);
    final theme = Theme.of(context);
    final content = Material(
      type: MaterialType.transparency,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final gutter = AppSpacing.pageGutterFor(width);
          final metrics = _CollegeGridMetrics.resolve(
            context,
            availableWidth: math.max(1.0, width - gutter * 2),
            compact: width < ResponsiveHelper.compactBreakpoint,
            colleges: colleges,
            isArabic: isArabic,
          );
          return CustomScrollView(
            key: const PageStorageKey('college-directory-scroll'),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  AppSpacing.md,
                  gutter,
                  AppSpacing.md,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.showSpotlight) ...[
                        const _CollegeDirectoryIntro(),
                        const SizedBox(height: AppSpacing.sectionSpacing),
                      ],
                      Semantics(
                        header: true,
                        child: Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              t.onboarding.faculties_directory.title,
                              style: theme.textTheme.headlineSmall,
                            ),
                            Container(
                              key: const ValueKey('college-result-count'),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    theme.colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.full,
                                ),
                              ),
                              child: Text(
                                '${colleges.length}',
                                style: theme.textTheme.labelLarge,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!widget.showSpotlight) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          t.onboarding.faculties_directory.subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        key: const ValueKey('college-search'),
                        controller: _search,
                        hintText: t.academic.search,
                        prefixIcon: const Icon(Icons.search),
                        textInputAction: TextInputAction.search,
                        onChanged: (_) => setState(() {}),
                        suffixIcon: query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: MaterialLocalizations.of(
                                  context,
                                ).deleteButtonTooltip,
                                onPressed: () => setState(_search.clear),
                                icon: const Icon(Icons.close),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              if (colleges.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: HorusEmptyState(
                    icon: Icons.search_off,
                    title: t.academic.no_data,
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    gutter,
                    0,
                    gutter,
                    AppSpacing.sectionSpacing,
                  ),
                  sliver: SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: metrics.columns,
                      crossAxisSpacing: AppSpacing.gridSpacing,
                      mainAxisSpacing: AppSpacing.gridSpacing,
                      mainAxisExtent: metrics.cardHeight,
                    ),
                    itemCount: colleges.length,
                    itemBuilder: (context, index) {
                      final college = colleges[index];
                      return _CollegeDirectoryCard(
                        college: college,
                        title: isArabic ? college.nameAr : college.nameEn,
                        artworkRatio: metrics.artworkRatio,
                        titleStyle: metrics.titleStyle,
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
    if (!widget.isOnboarding) return content;
    return HorusPageScaffold(applyPagePadding: false, body: content);
  }
}

class _CollegeDirectoryIntro extends StatelessWidget {
  const _CollegeDirectoryIntro();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      key: const ValueKey('college-directory-intro'),
      variant: AppCardVariant.premium,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(
              Icons.school_outlined,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.glass_ui.university_title,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  t.onboarding.faculties_directory.subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CollegeDirectoryCard extends StatelessWidget {
  const _CollegeDirectoryCard({
    required this.college,
    required this.title,
    required this.artworkRatio,
    required this.titleStyle,
  });

  final StaticCollegeData college;
  final String title;
  final double artworkRatio;
  final TextStyle titleStyle;

  @override
  Widget build(BuildContext context) {
    return HorusCard(
      key: ValueKey('college-${college.id}'),
      padding: EdgeInsets.zero,
      onTap: () => context.push(
        Uri(
          path: '/college-portal',
          queryParameters: {'collegeKey': college.id},
        ).toString(),
        extra: college,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: artworkRatio,
            child: AcademicArtwork(
              entityId: college.id,
              facultyId: college.id,
              aspectRatio: artworkRatio,
              caption: false,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(title, style: titleStyle),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Feature-local density rules. Keep the full official name outside the
/// artwork and measure it at the current text scale instead of truncating it.
class _CollegeGridMetrics {
  const _CollegeGridMetrics({
    required this.columns,
    required this.cardHeight,
    required this.artworkRatio,
    required this.titleStyle,
  });

  final int columns;
  final double cardHeight;
  final double artworkRatio;
  final TextStyle titleStyle;

  factory _CollegeGridMetrics.resolve(
    BuildContext context, {
    required double availableWidth,
    required bool compact,
    required List<StaticCollegeData> colleges,
    required bool isArabic,
  }) {
    final scaler = MediaQuery.textScalerOf(context);
    final largeText = scaler.scale(16) > 24;
    // Content-driven minimum widths, not additional device breakpoints.
    final minimumWidth = largeText ? 320.0 : (compact ? 140.0 : 200.0);
    final columns =
        ((availableWidth + AppSpacing.gridSpacing) /
                (minimumWidth + AppSpacing.gridSpacing))
            .floor()
            .clamp(1, compact ? 2 : 5);
    final cardWidth =
        (availableWidth - (columns - 1) * AppSpacing.gridSpacing) / columns;
    final artworkHeight = math.min(cardWidth, largeText ? 176.0 : 220.0);
    final defaultStyle = DefaultTextStyle.of(context).style;
    final titleStyle = defaultStyle.merge(
      Theme.of(
        context,
      ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
    );
    final measuredStyle = MediaQuery.boldTextOf(context)
        ? titleStyle.merge(const TextStyle(fontWeight: FontWeight.bold))
        : titleStyle;
    var titleHeight = 0.0;
    // Account for the card's border, footer padding and layout rounding.
    final labelWidth = math.max(1.0, cardWidth - AppSpacing.md * 2 - 4);
    for (final college in colleges) {
      final painter = TextPainter(
        text: TextSpan(
          text: isArabic ? college.nameAr : college.nameEn,
          style: measuredStyle,
        ),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        locale: Localizations.maybeLocaleOf(context),
      )..layout(maxWidth: labelWidth);
      titleHeight = math.max(titleHeight, painter.height);
      painter.dispose();
    }
    return _CollegeGridMetrics(
      columns: columns,
      cardHeight:
          artworkHeight +
          titleHeight.ceilToDouble() +
          AppSpacing.md * 2 +
          AppSpacing.xs +
          2,
      artworkRatio: cardWidth / artworkHeight,
      titleStyle: titleStyle,
    );
  }
}
