import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/navigation/horus_primary_destination.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';

class TutorialsScreen extends ConsumerWidget {
  const TutorialsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final copy = t.shared.tutorial_guides;
    final guides =
        [
              _TutorialGuide(HorusPrimaryDestination.feed, copy.feed),
              _TutorialGuide(HorusPrimaryDestination.messages, copy.messages),
              _TutorialGuide(HorusPrimaryDestination.courses, copy.courses),
              _TutorialGuide(
                HorusPrimaryDestination.university,
                copy.university,
              ),
              _TutorialGuide(HorusPrimaryDestination.more, copy.more),
            ]
            .where(
              (guide) =>
                  canAccessRouteForState(guide.destination.location, auth),
            )
            .toList();

    return HorusPageScaffold(
      maxContentWidth: AppLayout.readingWidth,
      appBar: HorusAppBar(title: Text(t.shared.tutorials)),
      body: ListView.separated(
        itemCount: guides.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          if (index == 0) return Text(copy.intro);
          final guide = guides[index - 1];
          return _TutorialCard(guide: guide);
        },
      ),
    );
  }
}

class _TutorialCard extends ConsumerWidget {
  const _TutorialCard({required this.guide});

  final _TutorialGuide guide;

  @override
  Widget build(BuildContext context, WidgetRef ref) => HorusCard(
    onTap: () {
      final currentAuth = ref.read(authControllerProvider);
      if (canAccessRouteForState(guide.destination.location, currentAuth)) {
        context.push(guide.destination.location);
      }
    },
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              guide.destination.icon,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                guide.destination.label(context),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.chevron_left
                  : Icons.chevron_right,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(guide.instructions, style: Theme.of(context).textTheme.bodyMedium),
      ],
    ),
  );
}

class _TutorialGuide {
  const _TutorialGuide(this.destination, this.instructions);

  final HorusPrimaryDestination destination;
  final String instructions;
}
