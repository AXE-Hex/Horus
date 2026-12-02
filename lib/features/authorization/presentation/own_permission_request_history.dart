import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/authorization/data/supabase_authorization_repository.dart';
import 'package:horus/features/authorization/domain/authorization_repository.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/app_section_header.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

const _pageSize = 10;
typedef _HistoryPage = ({AuthenticatedUiScope scope, String? cursor});

final _history = FutureProvider.autoDispose
    .family<List<OwnPermissionRequest>?, _HistoryPage>((ref, page) async {
      final actor = page.scope.userId;
      if (actor == null ||
          ref.watch(authenticatedUiScopeProvider) != page.scope) {
        return null;
      }
      final requests = await ref
          .watch(authorizationRepositoryProvider)
          .listOwnPermissionRequests(
            actor,
            limit: _pageSize + 1,
            afterId: page.cursor,
          );
      return ref.mounted && ref.read(authenticatedUiScopeProvider) == page.scope
          ? requests
          : null;
    }, retry: (_, _) => null);

class OwnPermissionRequestHistory extends ConsumerStatefulWidget {
  const OwnPermissionRequestHistory({super.key, required this.scope});

  final AuthenticatedUiScope scope;

  @override
  ConsumerState<OwnPermissionRequestHistory> createState() =>
      _OwnPermissionRequestHistoryState();
}

class _OwnPermissionRequestHistoryState
    extends ConsumerState<OwnPermissionRequestHistory> {
  final List<String?> _pages = [null];

  @override
  Widget build(BuildContext context) {
    if (ref.watch(authenticatedUiScopeProvider) != widget.scope) {
      return const SizedBox.shrink();
    }
    final t = context.t;
    final provider = _history((scope: widget.scope, cursor: _pages.last));
    final history = ref.watch(provider);
    if (history.hasValue && history.value == null) {
      return const SizedBox.shrink();
    }
    final localizations = MaterialLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: HorusCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HorusSectionHeader(title: t.access.permission_requests),
            const SizedBox(height: AppSpacing.sm),
            history.when(
              skipLoadingOnRefresh: false,
              loading: () => const HorusLoadingState(inline: true),
              error: (_, _) => HorusErrorState(
                message: t.shared.error,
                onRetry: () => ref.invalidate(provider),
              ),
              data: (rows) {
                if (rows == null || rows.isEmpty && _pages.length == 1) {
                  return Text(t.access.permission_requests_empty);
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (rows.isEmpty) Text(t.access.permission_requests_empty),
                    for (final item in rows.take(_pageSize))
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.permissionKey,
                              textDirection: ui.TextDirection.ltr,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(switch (item.state) {
                              PermissionRequestState.draft =>
                                t.access.permission_request_draft,
                              PermissionRequestState.submitted =>
                                t.access.permission_request_submitted,
                              PermissionRequestState.withdrawn =>
                                t.access.permission_request_withdrawn,
                              PermissionRequestState.expired =>
                                t.access.permission_request_expired,
                            }),
                            Text(
                              localizations.formatMediumDate(
                                item.createdAt.toLocal(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: [
                        if (_pages.length > 1)
                          OutlinedButton(
                            onPressed: () => setState(_pages.removeLast),
                            child: Text(t.access.previous_requests),
                          ),
                        if (rows.length > _pageSize)
                          OutlinedButton(
                            onPressed: () => setState(
                              () => _pages.add(rows[_pageSize - 1].id),
                            ),
                            child: Text(t.access.next_requests),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
