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
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

const _pageSize = 20;

typedef _CatalogPage = ({
  AuthenticatedUiScope scope,
  AuthorityDomain domain,
  String? afterCode,
  DateTime accessUntil,
  String? childId,
});

typedef _CatalogEntry = ({
  AuthorizationRoleSummary role,
  bool? inherited,
  bool changeAllowed,
});

final _rolePage = FutureProvider.autoDispose
    .family<List<_CatalogEntry>, _CatalogPage>((ref, request) async {
      final actor = request.scope.userId;
      if (actor == null ||
          ref.watch(authenticatedUiScopeProvider) != request.scope ||
          !request.accessUntil.isAfter(DateTime.now())) {
        return const [];
      }
      final repository = ref.watch(authorizationRepositoryProvider);
      final childId = request.childId;
      final List<_CatalogEntry> roles;
      if (childId == null) {
        final definitions = await repository.listRoleCatalog(
          actor,
          domain: request.domain,
          afterCode: request.afterCode,
          limit: _pageSize + 1,
        );
        roles = [
          for (final role in definitions)
            (role: role, inherited: null, changeAllowed: false),
        ];
      } else {
        final options = await repository.listRoleParentOptions(
          actor,
          childId: childId,
          afterCode: request.afterCode,
          limit: _pageSize + 1,
        );
        roles = [
          for (final option in options)
            (
              role: option.role,
              inherited: option.inherited,
              changeAllowed: option.changeAllowed,
            ),
        ];
      }
      if (!ref.mounted ||
          ref.read(authenticatedUiScopeProvider) != request.scope ||
          !request.accessUntil.isAfter(DateTime.now())) {
        return const [];
      }
      return roles;
    }, retry: (_, _) => null);

class PlatformRoleCatalogDialog extends ConsumerStatefulWidget {
  const PlatformRoleCatalogDialog({
    super.key,
    required this.scope,
    required this.accessUntil,
  });

  final AuthenticatedUiScope scope;
  final DateTime accessUntil;

  @override
  ConsumerState<PlatformRoleCatalogDialog> createState() =>
      _PlatformRoleCatalogDialogState();
}

class _PlatformRoleCatalogDialogState
    extends ConsumerState<PlatformRoleCatalogDialog> {
  AuthorityDomain _domain = AuthorityDomain.academic;
  final List<String?> _cursors = [null];
  Timer? _expiry;
  bool _expired = false;
  AuthorizationRoleSummary? _child;
  String? _error;
  bool _saving = false;

  bool get _current =>
      mounted &&
      !_expired &&
      ref.read(authenticatedUiScopeProvider) == widget.scope &&
      widget.accessUntil.isAfter(DateTime.now());

  void _selectChild(AuthorizationRoleSummary? child) {
    setState(() {
      _child = child;
      _error = null;
      _cursors
        ..clear()
        ..add(null);
    });
  }

  Future<void> _changeParent(
    _CatalogEntry entry,
    FutureProvider<List<_CatalogEntry>> request,
  ) async {
    final child = _child;
    final actor = widget.scope.userId;
    if (!_current ||
        _saving ||
        child == null ||
        actor == null ||
        entry.inherited == null ||
        !entry.changeAllowed) {
      return;
    }
    final inherited = entry.inherited == false;
    final t = context.t;
    final action = inherited
        ? t.access.role_parent_add
        : t.access.role_parent_remove;
    final confirmed = await showHorusDialog<bool>(
      context: context,
      builder: (dialog) => HorusDialog(
        title: Text(action),
        content: Text(entry.role.code, textDirection: ui.TextDirection.ltr),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(t.shared.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
    if (confirmed != true || !_current || _saving || _child?.id != child.id) {
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(authorizationRepositoryProvider)
          .setRoleParent(
            actor,
            childId: child.id,
            parentId: entry.role.id,
            inherited: inherited,
          );
      if (_current) ref.invalidate(request);
    } catch (error) {
      if (_current) setState(() => _error = AppErrorMapper.safeMessage(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _expiry = Timer(
      widget.accessUntil.difference(DateTime.now()),
      () => setState(() => _expired = true),
    );
  }

  @override
  void dispose() {
    _expiry?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final active =
        !_expired &&
        ref.watch(authenticatedUiScopeProvider) == widget.scope &&
        widget.accessUntil.isAfter(DateTime.now());
    final request = _rolePage((
      scope: widget.scope,
      domain: _domain,
      afterCode: _cursors.last,
      accessUntil: widget.accessUntil,
      childId: _child?.id,
    ));
    return HorusDialog(
      title: Text(
        _child == null ? t.access.role_catalog : t.access.role_hierarchy,
      ),
      content: active
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_child case final child?) ...[
                  Text(
                    child.code,
                    textDirection: ui.TextDirection.ltr,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: _saving ? null : () => _selectChild(null),
                      child: Text(t.access.role_catalog),
                    ),
                  ),
                ] else
                  DropdownButtonFormField<AuthorityDomain>(
                    initialValue: _domain,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: t.access.role_domain,
                    ),
                    items: [
                      for (final domain in AuthorityDomain.values)
                        DropdownMenuItem(
                          value: domain,
                          child: Text(switch (domain) {
                            AuthorityDomain.platform =>
                              t.access.platform_authority,
                            AuthorityDomain.technical =>
                              t.access.technical_authority,
                            AuthorityDomain.academic =>
                              t.access.academic_authority,
                          }),
                        ),
                    ],
                    onChanged: (domain) {
                      if (domain == null || domain == _domain) return;
                      setState(() {
                        _domain = domain;
                        _cursors
                          ..clear()
                          ..add(null);
                      });
                    },
                  ),
                const SizedBox(height: AppSpacing.md),
                if (_saving) const LinearProgressIndicator(),
                if (_error case final error?)
                  Semantics(liveRegion: true, child: Text(error)),
                ref
                    .watch(request)
                    .when(
                      skipLoadingOnRefresh: false,
                      loading: () => const HorusLoadingState(inline: true),
                      error: (_, _) => HorusErrorState(
                        message: t.shared.error,
                        onRetry: () => ref.invalidate(request),
                      ),
                      data: (roles) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (roles.isEmpty)
                            Text(
                              _child == null
                                  ? t.access.role_catalog_empty
                                  : t.access.role_parent_empty,
                            ),
                          for (final entry in roles.take(_pageSize))
                            if (_child == null)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  entry.role.code,
                                  textDirection: ui.TextDirection.ltr,
                                ),
                                subtitle: Text(
                                  entry.role.active
                                      ? t.access.role_catalog_active
                                      : t.access.role_catalog_inactive,
                                ),
                                onTap: () => _selectChild(entry.role),
                              )
                            else
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.md,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      entry.role.code,
                                      textDirection: ui.TextDirection.ltr,
                                    ),
                                    if (entry.inherited == true)
                                      Text(t.access.role_parent_inherited),
                                    if (entry.changeAllowed)
                                      TextButton(
                                        onPressed: _saving
                                            ? null
                                            : () =>
                                                  _changeParent(entry, request),
                                        child: Text(
                                          entry.inherited == true
                                              ? t.access.role_parent_remove
                                              : t.access.role_parent_add,
                                          semanticsLabel:
                                              entry.inherited == true
                                              ? t.access.role_parent_remove_for(
                                                  role: entry.role.code,
                                                )
                                              : t.access.role_parent_add_for(
                                                  role: entry.role.code,
                                                ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                          Wrap(
                            spacing: AppSpacing.sm,
                            children: [
                              if (_cursors.length > 1)
                                TextButton(
                                  onPressed: () =>
                                      setState(_cursors.removeLast),
                                  child: Text(t.access.role_catalog_previous),
                                ),
                              if (roles.length > _pageSize)
                                TextButton(
                                  onPressed: () => setState(
                                    () => _cursors.add(
                                      roles[_pageSize - 1].role.code,
                                    ),
                                  ),
                                  child: Text(t.access.role_catalog_next),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
              ],
            )
          : Text(t.resource_errors.forbidden),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.shared.close),
        ),
      ],
    );
  }
}
