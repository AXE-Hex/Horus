import 'package:horus/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SubmitRatingScreen extends StatefulWidget {
  const SubmitRatingScreen({super.key, required this.staffMember});

  final Map<String, dynamic> staffMember;

  @override
  State<SubmitRatingScreen> createState() => _SubmitRatingScreenState();
}

class _SubmitRatingScreenState extends State<SubmitRatingScreen> {
  double _generalRating = 0;
  double _curriculumRating = 0;
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = widget.staffMember['name']?.toString() ?? '—';

    return HorusPageScaffold(
      applyPagePadding: false,
      appBar: HorusAppBar(
        title: Text(t.academic.feedback),
        leading: IconButton(
          tooltip: t.shared.back,
          onPressed: () => context.backToHorus(),
          icon: const Icon(LucideIcons.arrowLeft),
        ),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 24, 24, 32),
        children: [
          Text(
            t.staff_ratings.experience_prompt(name: name),
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sectionSpacing),
          _RatingCategory(
            title: t.staff_ratings.general_performance,
            subtitle: t.staff_ratings.general_performance_help,
            icon: LucideIcons.userRound,
            rating: _generalRating,
            onRatingUpdate: (value) => setState(() => _generalRating = value),
          ),
          const SizedBox(height: 12),
          _RatingCategory(
            title: t.staff_ratings.curriculum_quality,
            subtitle: t.staff_ratings.curriculum_quality_help,
            icon: LucideIcons.bookOpen,
            rating: _curriculumRating,
            onRatingUpdate: (value) =>
                setState(() => _curriculumRating = value),
          ),
          const SizedBox(height: AppSpacing.sectionSpacing),
          AppCard(
            variant: AppCardVariant.standard,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  LucideIcons.info,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.academic.reviews_unavailable),
                      Text(
                        t.academic.reviews_unavailable_description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.fieldSpacing),
          TextField(
            controller: _commentController,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: t.staff_ratings.optional_comments,
              hintText: t.staff_ratings.comment_hint,
              enabled: false,
            ),
          ),
          const SizedBox(height: AppSpacing.fieldSpacing),
          FilledButton(
            onPressed: null,
            child: Text(t.academic.reviews_unavailable),
          ),
        ],
      ),
    );
  }
}

class _RatingCategory extends StatelessWidget {
  const _RatingCategory({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.rating,
    required this.onRatingUpdate,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final double rating;
  final ValueChanged<double> onRatingUpdate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      variant: AppCardVariant.academic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
            ],
          ),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 4,
            children: [
              for (var index = 1; index <= 5; index++)
                IconButton(
                  tooltip: '$index / 5',
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    onRatingUpdate(index.toDouble());
                  },
                  icon: Icon(
                    LucideIcons.star,
                    color: rating >= index
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
