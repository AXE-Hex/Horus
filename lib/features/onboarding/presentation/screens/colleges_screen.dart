import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_feature_banner.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CollegesScreen extends StatelessWidget {
  const CollegesScreen({
    super.key,
    this.isOnboarding = true,
    this.showSpotlight = false,
  });

  final bool isOnboarding;
  final bool showSpotlight;

  @override
  Widget build(BuildContext context) {
    final isArabic = t.$meta.locale.languageCode == 'ar';
    final content = CustomScrollView(
      slivers: [
        if (showSpotlight)
          SliverPadding(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 24, 24, 0),
            sliver: SliverToBoxAdapter(
              child: HorusFeatureBanner(
                title: t.glass_ui.university_title,
                subtitle: t.onboarding.faculties_directory.subtitle,
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 28, 24, 16),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.onboarding.faculties_directory.title,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  t.onboarding.faculties_directory.subtitle,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 32),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 400,
              mainAxisExtent:
                  260 +
                  (MediaQuery.textScalerOf(context).scale(16) - 16).clamp(
                        0,
                        double.infinity,
                      ) *
                      6,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              final college = allColleges[index];
              final title = isArabic ? college.nameAr : college.nameEn;
              return AppCard(
                variant: AppCardVariant.standard,
                padding: EdgeInsets.zero,
                onTap: () => context.push(
                  Uri(
                    path: '/college-portal',
                    queryParameters: {'collegeKey': college.id},
                  ).toString(),
                  extra: college,
                ),
                child: Semantics(
                  button: true,
                  label: title,
                  child: Column(
                    children: [
                      Image.asset(
                        college.imagePath,
                        height: 132,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: college.themeColor.withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  LucideIcons.school,
                                  color: college.themeColor,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Directionality.of(context) == TextDirection.rtl
                                    ? LucideIcons.chevronLeft
                                    : LucideIcons.chevronRight,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }, childCount: allColleges.length),
          ),
        ),
      ],
    );

    if (!isOnboarding) return content;

    return HorusPageScaffold(applyPagePadding: false, body: content);
  }
}
