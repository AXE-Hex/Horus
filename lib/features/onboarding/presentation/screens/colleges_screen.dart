import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CollegesScreen extends StatelessWidget {
  const CollegesScreen({super.key, this.isOnboarding = true});

  final bool isOnboarding;

  @override
  Widget build(BuildContext context) {
    final isArabic = t.$meta.locale.languageCode == 'ar';
    final content = CustomScrollView(
      slivers: [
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
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 400,
              mainAxisExtent: 116,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              final college = allColleges[index];
              final title = isArabic ? college.nameAr : college.nameEn;
              return AppCard(
                variant: AppCardVariant.academic,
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
                            color: college.themeColor.withValues(alpha: 0.12),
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
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Directionality.of(context) == TextDirection.rtl
                              ? LucideIcons.chevronLeft
                              : LucideIcons.chevronRight,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }, childCount: allColleges.length),
          ),
        ),
      ],
    );

    if (!isOnboarding) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: SizedBox(width: double.infinity, child: content),
        ),
      );
    }

    return HorusPageScaffold(
      maxContentWidth: 1200,
      applyPagePadding: false,
      body: content,
    );
  }
}
