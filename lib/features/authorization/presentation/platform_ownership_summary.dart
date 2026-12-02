import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/authorization/data/supabase_authorization_repository.dart';
import 'package:horus/features/authorization/domain/authorization_repository.dart';
import 'package:horus/features/authorization/presentation/platform_ownership_transfers.dart';
import 'package:horus/features/authorization/presentation/platform_role_catalog_dialog.dart';
import 'package:horus/features/authorization/presentation/platform_role_creation_dialog.dart';
import 'package:horus/features/authorization/presentation/platform_step_up_dialog.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/app_section_header.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

typedef _PlatformDecisions = ({
  AuthorizationDecision ownership,
  AuthorizationDecision roleCreation,
  AuthorizationDecision roleCatalog,
});

final _platformOwnership = FutureProvider.autoDispose
    .family<_PlatformDecisions?, AuthenticatedUiScope>((ref, scope) async {
      final userId = scope.userId;
      if (userId == null ||
          scope.context == null ||
          ref.watch(authenticatedUiScopeProvider) != scope) {
        return null;
      }
      final decisions = await ref
          .watch(authorizationRepositoryProvider)
          .checkOwn(userId, const [
            AuthorizationOperation.readOwnPlatformOwnership,
            AuthorizationOperation.createPlatformRole,
            AuthorizationOperation.readPlatformRoleCatalog,
          ]);
      if (!ref.mounted || ref.read(authenticatedUiScopeProvider) != scope) {
        return null;
      }
      if (decisions == null) return null;
      final ownership = decisions[0];
      final roleCreation = decisions[1];
      final roleCatalog = decisions[2];
      final now = DateTime.now();
      final expirations = [
        ?roleCreation.expiresAt,
        ?roleCatalog.expiresAt,
      ].where((expiry) => expiry.isAfter(now)).toList()..sort();
      if (expirations.isNotEmpty) {
        final expiry = Timer(
          expirations.first.difference(now),
          ref.invalidateSelf,
        );
        ref.onDispose(expiry.cancel);
      }
      return (
        ownership: ownership,
        roleCreation: roleCreation,
        roleCatalog: roleCatalog,
      );
    }, retry: (_, _) => null);

class PlatformOwnershipSummary extends ConsumerWidget {
  const PlatformOwnershipSummary({super.key, required this.scope});

  final AuthenticatedUiScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(authenticatedUiScopeProvider) != scope) {
      return const SizedBox.shrink();
    }
    final labels = context.t;
    final access = _platformOwnership(scope);
    final decisions = ref.watch(access);
    final summary = decisions.when(
      skipLoadingOnRefresh: false,
      loading: () => const HorusLoadingState(inline: true),
      error: (_, _) => HorusErrorState(
        message: labels.shared.error,
        onRetry: () => ref.invalidate(access),
      ),
      data: (decisions) {
        if (decisions == null || !decisions.ownership.allowed) {
          return const SizedBox.shrink();
        }
        final roleCreation = decisions.roleCreation;
        final canCreateRole =
            roleCreation.allowed &&
            (roleCreation.expiresAt?.isAfter(DateTime.now()) ?? false);
        final catalogExpiry = decisions.roleCatalog.expiresAt;
        final needsStepUp =
            roleCreation.reasonCode == 'step_up_required' ||
            decisions.roleCatalog.reasonCode == 'step_up_required';
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: HorusCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HorusSectionHeader(title: labels.access.platform_authority),
                const SizedBox(height: AppSpacing.md),
                Text(labels.access.system_owner),
                if (canCreateRole) ...[
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton(
                    onPressed: () async {
                      final saved = await showHorusDialog<bool>(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) =>
                            PlatformRoleCreationDialog(scope: scope),
                      );
                      if (saved == true &&
                          context.mounted &&
                          ref.read(authenticatedUiScopeProvider) == scope) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(labels.access.role_created)),
                        );
                      }
                    },
                    child: Text(labels.access.create_role),
                  ),
                ],
                if (decisions.roleCatalog.allowed &&
                    catalogExpiry != null &&
                    catalogExpiry.isAfter(DateTime.now())) ...[
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton(
                    onPressed: () => showHorusDialog<void>(
                      context: context,
                      builder: (_) => PlatformRoleCatalogDialog(
                        scope: scope,
                        accessUntil: catalogExpiry,
                      ),
                    ),
                    child: Text(labels.access.role_catalog),
                  ),
                ],
                if (needsStepUp) ...[
                  const SizedBox(height: AppSpacing.sm),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton(
                    onPressed: () async {
                      final verified = await showHorusDialog<bool>(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => PlatformStepUpDialog(scope: scope),
                      );
                      if (verified == true &&
                          context.mounted &&
                          ref.read(authenticatedUiScopeProvider) == scope) {
                        ref.invalidate(access);
                        ref.invalidate(
                          platformTransferWorkspaceProvider(scope),
                        );
                      }
                    },
                    child: Text(labels.access.verify_authenticator),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
    final current = decisions.asData?.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        summary,
        PlatformOwnershipTransfers(
          key: ValueKey(scope),
          scope: scope,
          hasSharedStepUp:
              current?.ownership.allowed == true &&
              (current?.roleCreation.reasonCode == 'step_up_required' ||
                  current?.roleCatalog.reasonCode == 'step_up_required'),
          onChanged: () => ref.invalidate(access),
        ),
      ],
    );
  }
}
