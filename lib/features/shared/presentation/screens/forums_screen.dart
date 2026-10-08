import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/shared/data/shared_data_providers.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

/// Read-only compatibility directory while forum thread semantics remain
/// unresolved. Forum rows are not presented as direct-message conversations.
class ForumsScreen extends ConsumerWidget {
  const ForumsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final forumsAsync = ref.watch(forumsProvider);
    return HorusPageScaffold(
      maxContentWidth: AppLayout.readingWidth,
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.backToHorus()),
        title: Text(t.shared.forums),
      ),
      body: forumsAsync.when(
        loading: () => const HorusLoadingState(),
        error: (_, _) => HorusErrorState(
          message: t.shared.error,
          onRetry: () => ref.invalidate(forumsProvider),
        ),
        data: (forums) {
          if (forums.isEmpty) {
            return HorusEmptyState(
              icon: Icons.forum_outlined,
              title: t.forums.no_forums,
            );
          }
          final isArabic = t.$meta.locale.languageCode == 'ar';
          return ListView.separated(
            itemCount: forums.length,
            itemBuilder: (context, index) {
              final forum = forums[index];
              final name = isArabic ? (forum.nameAr ?? forum.name) : forum.name;
              return Card(
                child: ListTile(
                  minVerticalPadding: AppSpacing.md,
                  leading: CircleAvatar(
                    child: const Icon(Icons.forum_outlined),
                  ),
                  title: Text(name),
                  subtitle: forum.description == null
                      ? null
                      : Text(forum.description!),
                  // The current route has no forum detail destination. Avoid
                  // advertising its old no-op row as an actionable control.
                  onTap: null,
                ),
              );
            },
            separatorBuilder: (context, index) =>
                const SizedBox(height: AppSpacing.sm),
          );
        },
      ),
    );
  }
}
