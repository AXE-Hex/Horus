import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/authorization/data/supabase_authorization_repository.dart';
import 'package:horus/features/authorization/domain/authorization_repository.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';

class PlatformRoleCreationDialog extends ConsumerStatefulWidget {
  const PlatformRoleCreationDialog({super.key, required this.scope});

  final AuthenticatedUiScope scope;

  @override
  ConsumerState<PlatformRoleCreationDialog> createState() =>
      _PlatformRoleCreationDialogState();
}

class _PlatformRoleCreationDialogState
    extends ConsumerState<PlatformRoleCreationDialog> {
  static final _validCode = RegExp(r'^[a-z][a-z0-9_]{1,62}$');
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();
  AuthorityDomain _domain = AuthorityDomain.academic;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final userId = widget.scope.userId;
    if (_saving ||
        userId == null ||
        ref.read(authenticatedUiScopeProvider) != widget.scope ||
        !(_form.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(authorizationRepositoryProvider)
          .createRoleDefinition(
            userId,
            domain: _domain,
            code: _code.text.trim(),
          );
      if (mounted && ref.read(authenticatedUiScopeProvider) == widget.scope) {
        Navigator.of(context).pop(true);
      }
    } catch (error) {
      if (mounted && ref.read(authenticatedUiScopeProvider) == widget.scope) {
        setState(() => _error = AppErrorMapper.safeMessage(error));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = context.t;
    final active = ref.watch(authenticatedUiScopeProvider) == widget.scope;
    return PopScope(
      canPop: !_saving || !active,
      child: HorusDialog(
        title: Text(labels.access.create_role),
        content: !active
            ? Text(labels.resource_errors.forbidden)
            : Form(
                key: _form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(labels.access.create_role_inactive_description),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<AuthorityDomain>(
                      initialValue: _domain,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: labels.access.role_domain,
                      ),
                      items: [
                        for (final domain in AuthorityDomain.values)
                          DropdownMenuItem(
                            value: domain,
                            child: Text(switch (domain) {
                              AuthorityDomain.platform =>
                                labels.access.platform_authority,
                              AuthorityDomain.technical =>
                                labels.access.technical_authority,
                              AuthorityDomain.academic =>
                                labels.access.academic_authority,
                            }),
                          ),
                      ],
                      onChanged: _saving
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() => _domain = value);
                              }
                            },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _code,
                      maxLength: 63,
                      enabled: !_saving,
                      textDirection: TextDirection.ltr,
                      autocorrect: false,
                      decoration: InputDecoration(
                        labelText: labels.access.role_code,
                      ),
                      validator: (source) {
                        final value = source?.trim() ?? '';
                        return _validCode.hasMatch(value) &&
                                value != 'system_owner'
                            ? null
                            : labels.access.role_code_invalid;
                      },
                    ),
                    if (_error case final error?)
                      Semantics(liveRegion: true, child: Text(error)),
                  ],
                ),
              ),
        actions: [
          TextButton(
            onPressed: _saving && active
                ? null
                : () => Navigator.of(context).pop(),
            child: Text(labels.shared.cancel),
          ),
          if (active)
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(labels.access.create_role),
            ),
        ],
      ),
    );
  }
}
