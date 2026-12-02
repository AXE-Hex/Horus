import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/app_text_field.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_artwork.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_catalog_widgets.dart';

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
        .toList();
    final content = Material(
      type: MaterialType.transparency,
      child: CustomScrollView(
        slivers: [
          if (widget.showSpotlight)
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.md),
              sliver: SliverToBoxAdapter(
                child: AcademicCatalogHero(
                  facultyId: 'university',
                  title: t.glass_ui.university_title,
                  subtitle: t.onboarding.faculties_directory.subtitle,
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.md),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.onboarding.faculties_directory.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (!widget.showSpotlight) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      t.onboarding.faculties_directory.subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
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
            SliverLayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.crossAxisExtent;
                const sidePadding = AppSpacing.md;
                final available = width - sidePadding * 2;
                final columns = (available / 320).floor().clamp(1, 6);
                final cardWidth =
                    (available - (columns - 1) * AppSpacing.md) / columns;
                final titleStyle = Theme.of(context).textTheme.titleSmall
                    ?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                    );
                final largeText =
                    MediaQuery.textScalerOf(context).scale(16) > 24;
                final scaler = MediaQuery.textScalerOf(context);
                var titleHeight = 0.0;
                for (final college in colleges) {
                  final painter = TextPainter(
                    text: TextSpan(
                      text: isArabic ? college.nameAr : college.nameEn,
                      style: titleStyle,
                    ),
                    textDirection: Directionality.of(context),
                    textScaler: scaler,
                  )..layout(maxWidth: cardWidth - AppSpacing.md * 2);
                  if (painter.height > titleHeight) {
                    titleHeight = painter.height;
                  }
                  painter.dispose();
                }
                final cardHeight =
                    cardWidth +
                    (largeText ? titleHeight + AppSpacing.md * 2 : 0);
                return SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    sidePadding,
                    0,
                    sidePadding,
                    AppSpacing.lg,
                  ),
                  sliver: SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: AppSpacing.md,
                      mainAxisSpacing: AppSpacing.md,
                      mainAxisExtent: cardHeight,
                    ),
                    itemCount: colleges.length,
                    itemBuilder: (context, index) {
                      final college = colleges[index];
                      final title = isArabic ? college.nameAr : college.nameEn;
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
                              aspectRatio: 1,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  AcademicArtwork(
                                    entityId: college.id,
                                    facultyId: college.id,
                                    aspectRatio: 1,
                                    caption: false,
                                  ),
                                  if (!largeText)
                                    Align(
                                      alignment: Alignment.bottomCenter,
                                      child: Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(
                                          AppSpacing.sm,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.navy950.withValues(
                                            alpha: .88,
                                          ),
                                          borderRadius:
                                              const BorderRadius.vertical(
                                                bottom: Radius.circular(12),
                                              ),
                                        ),
                                        child: Text(title, style: titleStyle),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (largeText)
                              Padding(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: Text(
                                  title,
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
        ],
      ),
    );
    if (!widget.isOnboarding) return content;
    return HorusPageScaffold(applyPagePadding: false, body: content);
  }
}
