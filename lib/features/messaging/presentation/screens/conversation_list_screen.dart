import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/utils/responsive_helper.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:horus/features/messaging/presentation/providers/conversation_provider.dart';
import 'package:horus/features/messaging/presentation/screens/conversation_thread_screen.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:intl/intl.dart';

class ConversationListScreen extends ConsumerStatefulWidget {
  const ConversationListScreen({
    super.key,
    this.embedded = false,
    this.selectedConversationId,
  });

  final bool embedded;
  final String? selectedConversationId;

  @override
  ConsumerState<ConversationListScreen> createState() =>
      _ConversationListScreenState();
}

class _ConversationListScreenState
    extends ConsumerState<ConversationListScreen> {
  final List<ConversationRecord> _additional = [];
  bool _hasMore = true;
  bool _loadingMore = false;
  AuthState? _identity;
  int _pageGeneration = 0;

  void _resetPagination() {
    _pageGeneration++;
    _additional.clear();
    _hasMore = true;
    _loadingMore = false;
  }

  bool _isCurrentPage(int generation, AuthState identity) =>
      mounted &&
      generation == _pageGeneration &&
      identical(ref.read(authControllerProvider), identity) &&
      identity.isReady &&
      identity.hasPermission(RolePermission.accessForums);

  Future<void> _loadMore(int currentPageLength) async {
    final identity = _identity;
    final generation = _pageGeneration;
    if (_loadingMore ||
        !_hasMore ||
        identity == null ||
        ref.read(conversationsProvider).isLoading ||
        !_isCurrentPage(generation, identity)) {
      return;
    }
    setState(() => _loadingMore = true);
    try {
      final page = await ref
          .read(conversationRepositoryProvider)
          .getConversations(offset: currentPageLength + _additional.length);
      if (!_isCurrentPage(generation, identity)) return;
      setState(() {
        final existingIds = {
          ...ref
                  .read(conversationsProvider)
                  .asData
                  ?.value
                  .map((item) => item.id) ??
              [],
          ..._additional.map((item) => item.id),
        };
        _additional.addAll(page.where((item) => existingIds.add(item.id)));
        _hasMore = page.length == 30;
      });
    } catch (_) {
      if (_isCurrentPage(generation, identity)) _showError();
    } finally {
      if (_isCurrentPage(generation, identity)) {
        setState(() => _loadingMore = false);
      }
    }
  }

  void _showError() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.shared.error)));
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final currentUserId = auth.user?.id;
    if (!identical(_identity, auth)) {
      _identity = auth;
      _resetPagination();
    }
    final conversations = ref.watch(conversationsProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = ResponsiveHelper.supportsMessageDetail(
          context,
          constraints.maxWidth,
        );
        return Scaffold(
          appBar: AppBar(
            title: Text(t.messaging.title),
            actions: [
              IconButton(
                tooltip: t.messaging.refresh,
                onPressed: _refresh,
                icon: const Icon(Icons.refresh_rounded),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
          ),
          body: conversations.when(
            loading: () => const HorusLoadingState(),
            error: (_, _) =>
                HorusErrorState(message: t.shared.error, onRetry: _refresh),
            data: (firstPage) {
              final all = [...firstPage, ..._additional];
              final active = wide && all.isNotEmpty ? all.first : null;

              if (!wide) {
                return _ConversationListPanel(
                  key: ValueKey(currentUserId),
                  conversations: all,
                  currentUserId: currentUserId,
                  hasMore: _hasMore && firstPage.length == 30,
                  isLoadingMore: _loadingMore,
                  onLoadMore: () => _loadMore(firstPage.length),
                  selectedId: widget.selectedConversationId,
                  onSelect: (conversation) =>
                      _openConversation(context, conversation.id),
                );
              }

              return Row(
                children: [
                  SizedBox(
                    width: ResponsiveHelper.messageListWidth(
                      constraints.maxWidth,
                    ),
                    child: _ConversationListPanel(
                      key: ValueKey(currentUserId),
                      conversations: all,
                      currentUserId: currentUserId,
                      selectedId: widget.selectedConversationId ?? active?.id,
                      hasMore: _hasMore && firstPage.length == 30,
                      isLoadingMore: _loadingMore,
                      onLoadMore: () => _loadMore(firstPage.length),
                      onSelect: (conversation) =>
                          _openConversation(context, conversation.id),
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: active == null
                        ? const _ConversationPlaceholder()
                        : ConversationThreadView(
                            key: ValueKey(active.id),
                            conversation: active,
                            embedded: true,
                          ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  void _openConversation(BuildContext context, String conversationId) {
    final location = '/conversations/$conversationId';
    if (widget.embedded) {
      context.go(location);
    } else {
      context.push(location);
    }
  }

  void _refresh() {
    setState(_resetPagination);
    ref.invalidate(conversationsProvider);
  }
}

class _ConversationListPanel extends StatefulWidget {
  const _ConversationListPanel({
    super.key,
    required this.conversations,
    required this.currentUserId,
    required this.hasMore,
    required this.isLoadingMore,
    required this.onLoadMore,
    required this.onSelect,
    this.selectedId,
  });

  final List<ConversationRecord> conversations;
  final String? currentUserId;
  final String? selectedId;
  final bool hasMore;
  final bool isLoadingMore;
  final VoidCallback onLoadMore;
  final ValueChanged<ConversationRecord> onSelect;

  @override
  State<_ConversationListPanel> createState() => _ConversationListPanelState();
}

class _ConversationListPanelState extends State<_ConversationListPanel> {
  final _search = TextEditingController();
  int _filter = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(ConversationRecord conversation) {
    if (_filter == 1 &&
        !_conversationUnread(conversation, widget.currentUserId)) {
      return false;
    }
    if (_filter == 2 && !conversation.isGroup) return false;
    final query = _search.text.trim().toLowerCase();
    return query.isEmpty ||
        [
          conversation.title,
          conversation.lastMessage,
          ...conversation.members
              .where((member) => member.userId != widget.currentUserId)
              .map((member) => member.profile?.fullName),
        ].whereType<String>().any((text) => text.toLowerCase().contains(query));
  }

  @override
  Widget build(BuildContext context) {
    final conversations = widget.conversations.where(_matches).toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: t.academic.search,
              prefixIcon: const Icon(Icons.search, size: 18),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).deleteButtonTooltip,
                      onPressed: () => setState(_search.clear),
                      icon: const Icon(Icons.close, size: 18),
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final option in [
                  (0, t.academic.all),
                  (1, t.messaging.unread),
                  (2, t.academic.groups),
                ])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: ChoiceChip(
                      label: Text(option.$2),
                      selected: _filter == option.$1,
                      showCheckmark: false,
                      selectedColor: AppColors.gold500,
                      labelStyle: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(
                            color: _filter == option.$1
                                ? AppColors.navy950
                                : Theme.of(context).colorScheme.onSurface,
                          ),
                      onSelected: (_) => setState(() => _filter = option.$1),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          child: conversations.isEmpty && !widget.hasMore
              ? const _ConversationPlaceholder()
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  itemCount: conversations.length + (widget.hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == conversations.length) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: widget.isLoadingMore
                              ? const HorusLoadingState(inline: true)
                              : TextButton(
                                  onPressed: widget.onLoadMore,
                                  child: Text(t.messaging.load_more),
                                ),
                        ),
                      );
                    }
                    final conversation = conversations[index];
                    return _ConversationTile(
                      conversation: conversation,
                      currentUserId: widget.currentUserId,
                      selected: widget.selectedId == conversation.id,
                      onTap: () => widget.onSelect(conversation),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

bool _conversationUnread(ConversationRecord conversation, String? actor) {
  final membership = conversation.members.where(
    (member) => member.userId == actor,
  );
  final lastReadAt = membership.isEmpty ? null : membership.first.lastReadAt;
  return lastReadAt != null &&
      conversation.lastMessageAt?.isAfter(lastReadAt) == true;
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({
    required this.conversation,
    required this.currentUserId,
    required this.selected,
    required this.onTap,
  });

  final ConversationRecord conversation;
  final String? currentUserId;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final members = conversation.members;
    final unread = _conversationUnread(conversation, currentUserId);
    final otherMember = members.where(
      (member) => member.userId != currentUserId,
    );
    final otherProfile = otherMember.isEmpty ? null : otherMember.first.profile;
    final title = conversation.isGroup
        ? (conversation.title ?? t.academic.groups)
        : (otherProfile?.fullName ?? t.extracted.user);
    final avatarUrl = conversation.isGroup ? null : otherProfile?.avatarUrl;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 12, 4),
      child: Material(
        color: selected ? theme.colorScheme.surface : AppColors.transparent,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          selected: selected,
          selectedTileColor: theme.colorScheme.primary.withValues(alpha: 0.08),
          onTap: onTap,
          minVerticalPadding: 8,
          leading: CircleAvatar(
            radius: 20,
            backgroundColor: Theme.of(context).colorScheme.primary,
            backgroundImage: avatarUrl == null || avatarUrl.isEmpty
                ? null
                : NetworkImage(avatarUrl),
            child: avatarUrl == null || avatarUrl.isEmpty
                ? Icon(
                    conversation.isGroup ? Icons.groups_rounded : Icons.person,
                    color: Theme.of(context).colorScheme.onPrimary,
                    size: conversation.isGroup ? 22 : 18,
                    semanticLabel: title,
                  )
                : null,
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: unread ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
              if (conversation.lastMessageAt != null)
                Text(
                  DateFormat.jm(
                    Localizations.localeOf(context).toString(),
                  ).format(conversation.lastMessageAt!.toLocal()),
                  style: theme.textTheme.labelSmall,
                ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    conversation.lastMessage ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                if (unread)
                  Semantics(
                    label: t.messaging.unread,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.tertiary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConversationPlaceholder extends StatelessWidget {
  const _ConversationPlaceholder();

  @override
  Widget build(BuildContext context) => HorusEmptyState(
    icon: Icons.forum_outlined,
    title: t.messaging.no_conversations,
  );
}
