import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/authorization/presentation/own_permission_request_history.dart';
import 'package:horus/features/authorization/presentation/platform_ownership_summary.dart';
import 'package:horus/features/settings/presentation/widgets/reviewer_request_history.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/app_section_header.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

/// Read-only current account projection, not a new permission evaluator.
class MyAccessScreen extends ConsumerWidget {
  const MyAccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final auth = ref.watch(authControllerProvider);
    return HorusPageScaffold(
      appBar: HorusAppBar(
        title: Text(t.access.title),
        leading: IconButton(
          tooltip: t.common.back,
          icon: const BackButtonIcon(),
          onPressed: () => context.backToHorus(),
        ),
      ),
      body: auth.isLoading
          ? const HorusLoadingState()
          : auth.error != null
          ? HorusErrorState(
              message: t.shared.error,
              onRetry: () => ref.invalidate(authControllerProvider),
            )
          : !auth.isReady
          ? HorusEmptyState(
              icon: Icons.lock_outline,
              title: t.access.unavailable_title,
              subtitle: t.access.unavailable_description,
            )
          : _CurrentAccountAccess(auth: auth),
    );
  }
}

class _CurrentAccountAccess extends ConsumerWidget {
  const _CurrentAccountAccess({required this.auth});
  final AuthState auth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scope = ref.watch(authenticatedUiScopeProvider);
    final t = context.t;
    final theme = Theme.of(context);
    final keys = auth.permissionCodes.toList()..sort();
    final roles = HorusCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HorusSectionHeader(title: t.access.roles_title),
          const SizedBox(height: AppSpacing.md),
          for (final role in auth.profile!.roles)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Text(role.displayName(), style: theme.textTheme.bodyLarge),
            ),
        ],
      ),
    );
    final explanation = HorusCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HorusSectionHeader(title: t.access.scope_title),
          const SizedBox(height: AppSpacing.md),
          Text(t.access.scope_description, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                auth.profile!.fullName,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(t.access.subtitle, style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.fieldSpacing),
              LayoutBuilder(
                builder: (context, constraints) => constraints.maxWidth >= 900
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: roles),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(flex: 2, child: explanation),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          roles,
                          const SizedBox(height: AppSpacing.md),
                          explanation,
                        ],
                      ),
              ),
              const SizedBox(height: AppSpacing.fieldSpacing),
              if (scope.context != null && scope.userId == auth.user?.id)
                PlatformOwnershipSummary(key: ValueKey(scope), scope: scope),
              HorusSectionHeader(title: t.access.permissions_title),
              const SizedBox(height: AppSpacing.md),
              if (keys.isEmpty) HorusCard(child: Text(t.access.no_permissions)),
            ],
          ),
        ),
        SliverList.separated(
          itemCount: keys.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (_, index) => HorusCard(
            child: SelectableText(
              keys[index],
              textDirection: TextDirection.ltr,
            ),
          ),
        ),
        const SliverToBoxAdapter(
          child: SizedBox(height: AppSpacing.fieldSpacing),
        ),
        if (scope.context != null && scope.userId == auth.user?.id)
          SliverToBoxAdapter(
            child: OwnPermissionRequestHistory(
              key: ValueKey(scope),
              scope: scope,
            ),
          ),
        if (scope.context != null && scope.userId == auth.user?.id)
          SliverToBoxAdapter(
            child: ReviewerRequestHistory(key: ValueKey(scope), scope: scope),
          ),
      ],
    );
  }
}
