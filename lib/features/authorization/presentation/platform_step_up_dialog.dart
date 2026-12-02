import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/authorization/data/platform_step_up_repository.dart';
import 'package:horus/features/authorization/domain/authorization_repository.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

final _verifiedFactors = FutureProvider.autoDispose
    .family<List<AuthenticatorFactor>, AuthenticatedUiScope>((
      ref,
      scope,
    ) async {
      final repository = ref.watch(platformStepUpRepositoryProvider);
      if (scope.userId == null ||
          ref.watch(authenticatedUiScopeProvider) != scope) {
        return const [];
      }
      return repository.verifiedFactors(
        scope.userId!,
        isCurrent: () =>
            ref.mounted && ref.read(authenticatedUiScopeProvider) == scope,
      );
    }, retry: (_, _) => null);

class PlatformStepUpDialog extends ConsumerStatefulWidget {
  const PlatformStepUpDialog({super.key, required this.scope});

  final AuthenticatedUiScope scope;

  @override
  ConsumerState<PlatformStepUpDialog> createState() =>
      _PlatformStepUpDialogState();
}

class _PlatformStepUpDialogState extends ConsumerState<PlatformStepUpDialog> {
  final _passcode = TextEditingController();
  String? _selected;
  bool _busy = false;
  bool _failed = false;

  bool get _isCurrent =>
      mounted &&
      ref.read(authenticatedUiScopeProvider) == widget.scope &&
      ref.read(authControllerProvider).isReady;

  @override
  void dispose() {
    _passcode.dispose();
    super.dispose();
  }

  Future<void> _verify(AuthenticatorFactor factor) async {
    final userId = widget.scope.userId;
    if (_busy || userId == null || !_isCurrent || _passcode.text.length != 6) {
      return;
    }
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await ref
          .read(platformStepUpRepositoryProvider)
          .verify(
            userId,
            factorId: factor.id,
            code: _passcode.text,
            isCurrent: () => _isCurrent,
          );
      if (mounted && ref.read(authenticatedUiScopeProvider) == widget.scope) {
        Navigator.of(context).pop(true);
      }
    } catch (_) {
      if (_isCurrent) setState(() => _failed = true);
    } finally {
      if (mounted) {
        _passcode.clear();
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = context.t;
    final active = ref.watch(authenticatedUiScopeProvider) == widget.scope;
    final request = _verifiedFactors(widget.scope);
    final factors = active
        ? ref.watch(request)
        : const AsyncData<List<AuthenticatorFactor>>([]);
    final available = factors.value ?? const <AuthenticatorFactor>[];
    final selected =
        available.where((factor) => factor.id == _selected).firstOrNull ??
        available.firstOrNull;

    return PopScope(
      canPop: !_busy || !active,
      child: HorusDialog(
        title: Text(labels.access.verify_authenticator),
        content: !active
            ? Text(labels.resource_errors.forbidden)
            : factors.when(
                loading: () => const HorusLoadingState(inline: true),
                error: (_, _) => HorusErrorState(
                  message: labels.shared.error,
                  onRetry: () => ref.invalidate(request),
                ),
                data: (values) => values.isEmpty
                    ? Text(labels.access.no_verified_authenticator)
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (values.length > 1) ...[
                            DropdownButtonFormField<String>(
                              initialValue: selected?.id,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: labels.access.authenticator,
                              ),
                              items: [
                                for (final (index, factor) in values.indexed)
                                  DropdownMenuItem(
                                    value: factor.id,
                                    child: Text(
                                      factor.displayName ??
                                          '${labels.access.authenticator} ${index + 1}',
                                    ),
                                  ),
                              ],
                              onChanged: _busy
                                  ? null
                                  : (value) =>
                                        setState(() => _selected = value),
                            ),
                            const SizedBox(height: AppSpacing.md),
                          ],
                          TextField(
                            controller: _passcode,
                            enabled: !_busy,
                            obscureText: true,
                            enableSuggestions: false,
                            autocorrect: false,
                            textDirection: TextDirection.ltr,
                            keyboardType: TextInputType.number,
                            autofillHints: const [AutofillHints.oneTimeCode],
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            maxLength: 6,
                            decoration: InputDecoration(
                              labelText: labels.access.authenticator_code,
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                          if (_failed)
                            Semantics(
                              liveRegion: true,
                              child: Text(labels.access.authenticator_failed),
                            ),
                        ],
                      ),
              ),
        actions: [
          TextButton(
            onPressed: _busy && active
                ? null
                : () => Navigator.of(context).pop(),
            child: Text(labels.shared.cancel),
          ),
          if (active && selected != null)
            FilledButton(
              onPressed: _busy || _passcode.text.length != 6
                  ? null
                  : () => _verify(selected),
              child: Text(labels.access.verify_authenticator),
            ),
        ],
      ),
    );
  }
}
