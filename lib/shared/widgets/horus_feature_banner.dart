import 'package:horus/core/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/theme/app_spacing.dart';

/// Institutional artwork with an opaque reading layer for reliable contrast.
class HorusFeatureBanner extends StatelessWidget {
  const HorusFeatureBanner({
    super.key,
    required this.title,
    required this.subtitle,
    this.image = 'assets/images/HUE1.jpg',
    this.action,
  });

  final String title;
  final String subtitle;
  final String image;
  final Widget? action;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final split =
              constraints.maxWidth >= 720 &&
              MediaQuery.textScalerOf(context).scale(16) <= 24;
          return Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  image,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.centerStart,
                      end: AlignmentDirectional.centerEnd,
                      colors: [
                        AppColors.navy900,
                        AppColors.navy700.withValues(alpha: split ? .70 : .95),
                      ],
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                end: -70,
                top: -90,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: Container(
                      width: 290,
                      height: 290,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.gold500.withValues(alpha: .22),
                          width: 36,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xxl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            t.ui.welcome.horus,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: AppColors.gold300,
                                  letterSpacing: 1.4,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Container(
                            width: 42,
                            height: 3,
                            decoration: BoxDecoration(
                              color: AppColors.gold500,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            title,
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(color: AppColors.white),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            subtitle,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppColors.white),
                          ),
                          if (action != null) ...[
                            const SizedBox(height: AppSpacing.lg),
                            action!,
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (split)
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          child: Image.asset(
                            image,
                            height: 208,
                            fit: BoxFit.cover,
                            excludeFromSemantics: true,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    ),
  );
}
