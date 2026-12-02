import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/authorization/data/supabase_authorization_repository.dart';
import 'package:horus/features/authorization/domain/authorization_repository.dart';
import 'package:horus/features/authorization/presentation/platform_step_up_dialog.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/app_section_header.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';

final platformTransferWorkspaceProvider = FutureProvider.autoDispose
    .family<PlatformTransferWorkspace?, AuthenticatedUiScope>((
      ref,
      scope,
    ) async {
      final actor = scope.userId;
      if (actor == null ||
          scope.context == null ||
          ref.watch(authenticatedUiScopeProvider) != scope) {
        return null;
      }
      final result = await ref
          .watch(authorizationRepositoryProvider)
          .platformTransfers(actor);
      if (result == null ||
          !ref.mounted ||
          ref.read(authenticatedUiScopeProvider) != scope) {
        return null;
      }
      final now = DateTime.now();
      final expirations = [
        ?result.requestAccessUntil,
        for (final transfer in result.transfers)
          if (transfer.state == PlatformTransferState.requested) ...[
            transfer.expiresAt,
            ?transfer.accessUntil,
          ],
      ].where((value) => value.isAfter(now)).toList()..sort();
      if (expirations.isNotEmpty) {
        final timer = Timer(
          expirations.first.difference(now),
          ref.invalidateSelf,
        );
        ref.onDispose(timer.cancel);
      }
      return result;
    }, retry: (_, _) => null);

class PlatformOwnershipTransfers extends ConsumerStatefulWidget {
  const PlatformOwnershipTransfers({
    super.key,
    required this.scope,
    required this.onChanged,
    required this.hasSharedStepUp,
  });

  final AuthenticatedUiScope scope;
  final VoidCallback onChanged;
  final bool hasSharedStepUp;

  @override
  ConsumerState<PlatformOwnershipTransfers> createState() =>
      _PlatformOwnershipTransfersState();
}

class _PlatformOwnershipTransfersState
    extends ConsumerState<PlatformOwnershipTransfers> {
  bool _busy = false;
  String? _error;

  bool get _ownsScope =>
      mounted && ref.read(authenticatedUiScopeProvider) == widget.scope;

  void _refresh() {
    if (!_ownsScope) return;
    ref.invalidate(platformTransferWorkspaceProvider(widget.scope));
    widget.onChanged();
  }

  Future<void> _verify() async {
    final passed = await showHorusDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PlatformStepUpDialog(scope: widget.scope),
    );
    if (passed == true) _refresh();
  }

  Future<void> _mutate(
    Future<void> Function(AuthorizationRepository repository, String actor)
    operation,
  ) async {
    final actor = widget.scope.userId;
    if (!_ownsScope || actor == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await operation(ref.read(authorizationRepositoryProvider), actor);
      _refresh();
    } catch (error) {
      if (_ownsScope) {
        setState(() => _error = AppErrorMapper.safeMessage(error));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _request() async {
    final target = await showHorusDialog<String>(
      context: context,
      builder: (_) => _PlatformTransferTargetDialog(scope: widget.scope),
    );
    if (target == null) return;
    await _mutate((repo, actor) => repo.requestPlatformTransfer(actor, target));
  }

  Future<void> _decide(PlatformTransfer transfer) async {
    final t = context.t;
    final label = transfer.incoming
        ? t.access.transfer_accept
        : t.access.transfer_cancel;
    final confirmed = await showHorusDialog<bool>(
      context: context,
      builder: (dialog) => HorusDialog(
        title: Text(label),
        content: Text(
          transfer.incoming
              ? t.access.transfer_accept_description
              : t.access.transfer_cancel_description,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(t.shared.close),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(label),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _mutate(
      (repo, actor) => repo.decidePlatformTransfer(
        actor,
        transfer.id,
        accept: transfer.incoming,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(authenticatedUiScopeProvider) != widget.scope) {
      return const SizedBox.shrink();
    }
    final t = context.t;
    final request = platformTransferWorkspaceProvider(widget.scope);
    return ref
        .watch(request)
        .when(
          skipLoadingOnRefresh: false,
          loading: () => const SizedBox.shrink(),
          error: (_, _) => HorusErrorState(
            message: t.shared.error,
            onRetry: () => ref.invalidate(request),
          ),
          data: (workspace) {
            if (workspace == null ||
                (workspace.transfers.isEmpty &&
                    !workspace.canRequest &&
                    !workspace.requestStepUp)) {
              return const SizedBox.shrink();
            }
            final localizations = MaterialLocalizations.of(context);
            final hasPendingOutgoing = workspace.transfers.any(
              (transfer) =>
                  !transfer.incoming &&
                  transfer.state == PlatformTransferState.requested,
            );
            final needsStepUp =
                workspace.requestStepUp ||
                workspace.transfers.any((transfer) => transfer.stepUp);
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: HorusCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HorusSectionHeader(title: t.access.transfer_title),
                    if (_error case final error?)
                      Semantics(liveRegion: true, child: Text(error)),
                    if (_busy) const LinearProgressIndicator(),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: [
                        if (workspace.canRequest && !hasPendingOutgoing)
                          OutlinedButton(
                            onPressed: _busy ? null : _request,
                            child: Text(t.access.transfer_request),
                          ),
                        if (needsStepUp && !widget.hasSharedStepUp)
                          OutlinedButton(
                            onPressed: _busy ? null : _verify,
                            child: Text(t.access.verify_authenticator),
                          ),
                      ],
                    ),
                    for (final transfer in workspace.transfers)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              transfer.incoming
                                  ? t.access.transfer_incoming
                                  : t.access.transfer_outgoing,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(switch (transfer.state) {
                              PlatformTransferState.requested =>
                                t.access.transfer_pending,
                              PlatformTransferState.accepted =>
                                t.access.transfer_accepted,
                              PlatformTransferState.cancelled =>
                                t.access.transfer_cancelled,
                              PlatformTransferState.expired =>
                                t.access.transfer_expired,
                            }),
                            if (transfer.state ==
                                PlatformTransferState.requested) ...[
                              Text(
                                t.access.transfer_deadline(
                                  date:
                                      '${localizations.formatMediumDate(transfer.expiresAt.toLocal())} '
                                      '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(transfer.expiresAt.toLocal()))}',
                                ),
                              ),
                              if (transfer.allowed)
                                TextButton(
                                  onPressed: _busy
                                      ? null
                                      : () => _decide(transfer),
                                  child: Text(
                                    transfer.incoming
                                        ? t.access.transfer_accept
                                        : t.access.transfer_cancel,
                                  ),
                                ),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
  }
}

class _PlatformTransferTargetDialog extends ConsumerStatefulWidget {
  const _PlatformTransferTargetDialog({required this.scope});

  final AuthenticatedUiScope scope;

  @override
  ConsumerState<_PlatformTransferTargetDialog> createState() =>
      _PlatformTransferTargetDialogState();
}

class _PlatformTransferTargetDialogState
    extends ConsumerState<_PlatformTransferTargetDialog> {
  static final _accountId = RegExp(
    r'^[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}$',
  );
  final _form = GlobalKey<FormState>();
  final _account = TextEditingController();

  @override
  void dispose() {
    _account.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final active = ref.watch(authenticatedUiScopeProvider) == widget.scope;
    return HorusDialog(
      title: Text(t.access.transfer_request),
      content: !active
          ? Text(t.resource_errors.forbidden)
          : Form(
              key: _form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(t.access.transfer_request_description),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _account,
                    textDirection: ui.TextDirection.ltr,
                    autocorrect: false,
                    maxLength: 36,
                    decoration: InputDecoration(
                      labelText: t.access.transfer_account_id,
                    ),
                    validator: (value) {
                      final id = value?.trim().toLowerCase() ?? '';
                      return _accountId.hasMatch(id) &&
                              id != widget.scope.userId
                          ? null
                          : t.access.transfer_account_invalid;
                    },
                  ),
                ],
              ),
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.shared.cancel),
        ),
        if (active)
          FilledButton(
            onPressed: () {
              if (_form.currentState?.validate() == true) {
                Navigator.of(context).pop(_account.text.trim().toLowerCase());
              }
            },
            child: Text(t.access.transfer_request),
          ),
      ],
    );
  }
}
