import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/settings/data/repositories/reviewer_request_repository.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/app_section_header.dart';
import 'package:uuid/uuid.dart';

typedef _HistoryQuery = ({
  AuthenticatedUiScope scope,
  ReviewerRequestCursor? before,
});

final _historyProvider = FutureProvider.autoDispose
    .family<List<ReviewerRequest>?, _HistoryQuery>((ref, query) {
      if (ref.watch(authenticatedUiScopeProvider) != query.scope) {
        return null;
      }
      return ref
          .watch(reviewerRequestRepositoryProvider)
          .listOwn(query.scope.userId!, before: query.before);
    });

class ReviewerRequestHistory extends ConsumerStatefulWidget {
  const ReviewerRequestHistory({required this.scope, super.key});
  final AuthenticatedUiScope scope;

  @override
  ConsumerState<ReviewerRequestHistory> createState() =>
      _ReviewerRequestHistoryState();
}

class _ReviewerRequestHistoryState
    extends ConsumerState<ReviewerRequestHistory> {
  final _pages = <ReviewerRequestCursor?>[null];
  final _operationIds = <String, String>{};
  String? _busyRequest;
  bool _withdrawFailed = false;

  _HistoryQuery get _query => (scope: widget.scope, before: _pages.last);

  Future<void> _withdraw(ReviewerRequest request) async {
    if (_busyRequest != null) return;
    final labels = context.t.access;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(labels.withdraw_title),
        content: Text(labels.withdraw_confirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.t.common.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(labels.withdraw_title),
          ),
        ],
      ),
    );
    if (!mounted ||
        confirmed != true ||
        _busyRequest != null ||
        ref.read(authenticatedUiScopeProvider) != widget.scope) {
      return;
    }
    setState(() {
      _busyRequest = request.id;
      _withdrawFailed = false;
    });
    final operation = _operationIds.putIfAbsent(request.id, const Uuid().v4);
    try {
      await ref
          .read(reviewerRequestRepositoryProvider)
          .withdrawOwn(widget.scope.userId!, request, operation);
      if (!mounted) return;
      _operationIds.remove(request.id);
      ref.invalidate(_historyProvider(_query));
    } on Exception {
      if (mounted) setState(() => _withdrawFailed = true);
    } on StateError {
      if (mounted) setState(() => _withdrawFailed = true);
    } finally {
      if (mounted) setState(() => _busyRequest = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final history = ref.watch(_historyProvider(_query));
    if (history.hasValue && history.value == null) {
      return const SizedBox.shrink();
    }
    final rows = history.asData?.value;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: HorusCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HorusSectionHeader(title: t.access.reviewer_requests),
            const SizedBox(height: AppSpacing.sm),
            if (history.isLoading)
              const LinearProgressIndicator()
            else if (history.hasError) ...[
              Text(t.shared.error),
              OutlinedButton(
                onPressed: () => ref.invalidate(_historyProvider(_query)),
                child: Text(t.shared.retry),
              ),
            ] else if (rows != null) ...[
              if (rows.isEmpty) Text(t.access.no_reviewer_requests),
              if (_withdrawFailed)
                Semantics(
                  liveRegion: true,
                  child: Text(t.access.withdraw_failed),
                ),
              for (final request in rows) ...[
                Text(request.decisionCode, textDirection: TextDirection.ltr),
                Text(
                  request.state == ReviewerRequestState.submitted
                      ? t.access.reviewer_request_pending
                      : t.access.reviewer_request_withdrawn,
                ),
                Text(
                  MaterialLocalizations.of(
                    context,
                  ).formatMediumDate(request.createdAt.toLocal()),
                ),
                if (request.state == ReviewerRequestState.submitted)
                  TextButton(
                    onPressed: _busyRequest == null
                        ? () => _withdraw(request)
                        : null,
                    child: Text(t.access.withdraw_title),
                  ),
                const Divider(),
              ],
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  if (_pages.length > 1)
                    OutlinedButton(
                      onPressed: _busyRequest == null
                          ? () => setState(_pages.removeLast)
                          : null,
                      child: Text(t.access.previous_requests),
                    ),
                  if (rows.length == ReviewerRequestRepository.pageSize)
                    OutlinedButton(
                      onPressed: _busyRequest == null
                          ? () => setState(() => _pages.add(rows.last.cursor))
                          : null,
                      child: Text(t.access.next_requests),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
