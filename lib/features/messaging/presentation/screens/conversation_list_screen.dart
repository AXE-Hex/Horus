import '../widgets/chat_workspace_flows.dart';
import '../providers/chat_private_read_provider.dart';
import '../widgets/chat_presence_controls.dart';
import '../widgets/chat_outbox_panel.dart';
import '../providers/chat_privacy_provider.dart';
import 'package:flutter/material.dart';
import 'package:horus/features/messaging/presentation/screens/college_people_picker.dart';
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
import '../widgets/chat_presentation.dart';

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
      identity.hasPermission(RolePermission.accessMessaging);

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
        final header = AppBar(
          automaticallyImplyLeading: false,
          leading: widget.embedded
              ? null
              : const ChatBackButton(fallback: '/feed'),
          title: Text(
            t.messaging.title,
            style: Theme.of(
              context,
            ).textTheme.displayMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          actions: [
            const ChatOutboxAction(),
            if (auth.isReady &&
                auth.hasPermission(RolePermission.accessMessaging))
              IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.gold500,
                  foregroundColor: AppColors.navy900,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                tooltip: t.messaging.new_message,
                onPressed: _newConversation,
                icon: const Icon(Icons.edit_square),
              ),
            IconButton(
              tooltip: t.messaging.refresh,
              onPressed: _refresh,
              icon: const Icon(Icons.refresh_rounded),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
        );
        return Scaffold(
          appBar: wide && conversations.asData?.value.isNotEmpty == true
              ? null
              : header,
          body: conversations.when(
            loading: () => const HorusLoadingState(),
            error: (_, _) =>
                HorusErrorState(message: t.shared.error, onRetry: _refresh),
            data: (firstPage) {
              final all = [...firstPage, ..._additional];
              final active = wide && all.isNotEmpty ? all.first : null;

              if (!wide || all.isEmpty) {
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
                    child: Column(
                      children: [
                        SizedBox(height: 84, child: header),
                        Expanded(
                          child: _ConversationListPanel(
                            key: ValueKey(currentUserId),
                            conversations: all,
                            currentUserId: currentUserId,
                            selectedId:
                                widget.selectedConversationId ?? active?.id,
                            hasMore: _hasMore && firstPage.length == 30,
                            isLoadingMore: _loadingMore,
                            onLoadMore: () => _loadMore(firstPage.length),
                            onSelect: (conversation) =>
                                _openConversation(context, conversation.id),
                          ),
                        ),
                      ],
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

  Future<void> _newConversation() async {
    final identity = ref.read(authControllerProvider);
    final id = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (context) => FractionallySizedBox(
        heightFactor: .9,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: const CollegePeoplePicker(),
        ),
      ),
    );
    if (!mounted ||
        id == null ||
        !identical(ref.read(authControllerProvider), identity)) {
      return;
    }
    _refresh();
    _openConversation(context, id);
  }

  void _refresh() {
    setState(_resetPagination);
    ref.invalidate(conversationsProvider);
  }
}

class _ConversationListPanel extends ConsumerStatefulWidget {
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
  ConsumerState<_ConversationListPanel> createState() =>
      _ConversationListPanelState();
}

class _ConversationListPanelState
    extends ConsumerState<_ConversationListPanel> {
  final _search = TextEditingController();
  int _filter = 0;
  Map<String, DateTime> _privateReadCutoffs = const {};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(ConversationRecord conversation) {
    if (_filter == 1 &&
        !_conversationUnread(
          conversation,
          widget.currentUserId,
          _privateReadCutoffs[conversation.id],
        )) {
      return false;
    }
    if (_filter == 2 && !conversation.isGroup) return false;
    final query = _search.text.trim().toLowerCase();
    return query.isEmpty ||
        [
          conversation.title,
          if (ref
                  .watch(chatLockEnabledProvider(conversation.id))
                  .asData
                  ?.value ==
              false)
            conversation.lastMessage,
          ...conversation.members
              .where((member) => member.userId != widget.currentUserId)
              .map((member) => member.profile?.fullName),
        ].whereType<String>().any((text) => text.toLowerCase().contains(query));
  }

  @override
  Widget build(BuildContext context) {
    final ids = widget.conversations.map((row) => row.id).toList()..sort();
    _privateReadCutoffs =
        ref
            .watch(chatPrivateReadCutoffsProvider(ids.join(',')))
            .asData
            ?.value ??
        const {};
    final conversations = widget.conversations.where(_matches).toList();
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              TextButton.icon(
                onPressed: () => setState(() => _filter = 0),
                icon: const Icon(Icons.chat_bubble_outline),
                label: Text(t.messaging.title),
              ),
              TextButton.icon(
                onPressed: () => setState(() => _filter = 5),
                icon: const Icon(Icons.call_outlined),
                label: Text(t.messaging.workspace.calls),
              ),
              if (_filter == 2)
                IconButton(
                  tooltip: t.messaging.workspace.new_group,
                  onPressed: () =>
                      showChatFeature(context, const ChatCollectiveForm()),
                  icon: const Icon(Icons.group_add_outlined),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _search,
            style: chatTextStyle(Theme.of(context).textTheme.bodyLarge),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: t.messaging.search_hint,
              filled: true,
              fillColor: Theme.of(context).colorScheme.surfaceContainerLow,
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
                borderRadius: BorderRadius.circular(16),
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
                  (3, t.messaging.workspace.favorites),
                  (2, t.academic.groups),
                  (4, t.messaging.workspace.communities),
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
          child: _filter == 5
              ? const ChatCallsWorkspace()
              : _filter == 4
              ? const ChatCommunitiesWorkspace()
              : _filter == 3
              ? HorusEmptyState(
                  icon: Icons.star_border,
                  title: t.messaging.workspace.no_favorites,
                )
              : conversations.isEmpty && !widget.hasMore
              ? HorusEmptyState(
                  icon: _search.text.isEmpty
                      ? Icons.forum_outlined
                      : Icons.search_off_rounded,
                  title: t.messaging.no_conversations,
                  subtitle: _search.text.isNotEmpty || _filter != 0
                      ? t.extracted.no_results
                      : null,
                )
              : ListView.builder(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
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
                      ownReadCutoff: _privateReadCutoffs[conversation.id],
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

bool _conversationUnread(
  ConversationRecord conversation,
  String? actor, [
  DateTime? privateCutoff,
]) {
  final membership = conversation.members.where(
    (member) => member.userId == actor,
  );
  final publicCutoff = membership.isEmpty ? null : membership.first.lastReadAt;
  final lastReadAt =
      privateCutoff != null &&
          (publicCutoff == null || privateCutoff.isAfter(publicCutoff))
      ? privateCutoff
      : publicCutoff;
  return lastReadAt != null &&
      conversation.lastMessageAt?.isAfter(lastReadAt) == true;
}

class _ConversationTile extends ConsumerWidget {
  const _ConversationTile({
    required this.conversation,
    required this.currentUserId,
    this.ownReadCutoff,
    required this.selected,
    required this.onTap,
  });

  final ConversationRecord conversation;
  final String? currentUserId;
  final DateTime? ownReadCutoff;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final privacy = ref.watch(chatLockEnabledProvider(conversation.id));
    final hidePreview = privacy.asData?.value != false;
    final theme = Theme.of(context);
    final members = conversation.members;
    final unread = _conversationUnread(
      conversation,
      currentUserId,
      ownReadCutoff,
    );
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
        color: selected
            ? AppColors.navy700.withValues(
                alpha: theme.brightness == Brightness.dark ? .65 : .08,
              )
            : AppColors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? theme.colorScheme.primary : AppColors.transparent,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          selected: selected,
          selectedTileColor: AppColors.transparent,
          onTap: onTap,
          minVerticalPadding: 14,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
          leading: ChatAvatar(
            name: title,
            url: avatarUrl,
            isGroup: conversation.isGroup,
            size: 52,
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: chatTextStyle(theme.textTheme.titleSmall)?.copyWith(
                    fontWeight: unread ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
              if (conversation.lastMessageAt != null) ...[
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    DateUtils.isSameDay(
                          conversation.lastMessageAt!.toLocal(),
                          DateTime.now(),
                        )
                        ? DateFormat.Hm(
                            Localizations.localeOf(context).toString(),
                          ).format(conversation.lastMessageAt!.toLocal())
                        : DateFormat.MMMd(
                            Localizations.localeOf(context).toString(),
                          ).format(conversation.lastMessageAt!.toLocal()),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: unread
                          ? theme.colorScheme.tertiary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!conversation.isGroup && otherMember.isNotEmpty)
                ChatPresenceLabel(userId: otherMember.first.userId),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        hidePreview
                            ? t.messaging.locked_chat
                            : conversation.lastMessage ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: chatTextStyle(
                          theme.textTheme.bodySmall,
                        )?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ),
                    if (members.any(
                      (member) =>
                          member.userId == currentUserId && member.isMuted,
                    ))
                      Icon(
                        Icons.notifications_off_outlined,
                        size: 16,
                        color: theme.colorScheme.onSurfaceVariant,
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
            ],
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
