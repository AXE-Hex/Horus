import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/theme/horus_glass_theme.dart';
import 'package:horus/core/utils/responsive_helper.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:horus/features/messaging/presentation/providers/conversation_provider.dart';
import 'package:horus/features/messaging/presentation/screens/conversation_list_screen.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:intl/intl.dart';

class ConversationThreadScreen extends ConsumerWidget {
  const ConversationThreadScreen({
    super.key,
    required this.conversationId,
    this.initialConversation,
    this.legacyProfessorContext = false,
  });

  final String conversationId;
  final ConversationRecord? initialConversation;
  final bool legacyProfessorContext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    if (!auth.isReady || !auth.hasPermission(RolePermission.accessForums)) {
      return Scaffold(
        appBar: AppBar(leading: const BackButton()),
        body: HorusEmptyState(
          icon: Icons.lock_outline,
          title: t.messaging.unavailable,
        ),
      );
    }
    final conversation = initialConversation == null
        ? ref.watch(conversationProvider(conversationId))
        : AsyncValue.data(initialConversation);

    return conversation.when(
      loading: () => const Scaffold(body: HorusLoadingState()),
      error: (_, _) => Scaffold(
        appBar: AppBar(leading: const BackButton()),
        body: HorusErrorState(
          message: t.shared.error,
          onRetry: () => ref.invalidate(conversationProvider(conversationId)),
        ),
      ),
      data: (record) {
        if (record == null) {
          return Scaffold(
            appBar: AppBar(leading: const BackButton()),
            body: HorusEmptyState(
              icon: Icons.lock_outline,
              title: t.messaging.unavailable,
            ),
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final masterDetail = ResponsiveHelper.supportsMessageDetail(
              context,
              constraints.maxWidth,
            );
            final thread = ConversationThreadView(
              key: ValueKey(record.id),
              conversation: record,
            );
            final detail = Scaffold(
              appBar: _conversationAppBar(context, ref, record),
              body: thread,
            );

            if (!masterDetail) return detail;

            final listWidth = ResponsiveHelper.messageListWidth(
              constraints.maxWidth,
            );
            return Row(
              children: [
                SizedBox(
                  width: listWidth,
                  child: ConversationListScreen(
                    embedded: true,
                    selectedConversationId: record.id,
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: detail),
              ],
            );
          },
        );
      },
    );
  }

  AppBar _conversationAppBar(
    BuildContext context,
    WidgetRef ref,
    ConversationRecord record,
  ) => AppBar(
    leading: BackButton(onPressed: () => context.backToHorus()),
    title: legacyProfessorContext
        ? _ProfessorTeamTitle(conversation: record)
        : _ConversationTitle(conversation: record),
    actions: [
      if (legacyProfessorContext)
        IconButton(
          tooltip: t.messaging.info_unavailable,
          onPressed: null,
          icon: const Icon(Icons.info_outline_rounded),
        ),
      IconButton(
        tooltip: t.messaging.refresh,
        onPressed: () => ref.invalidate(messagesProvider(record.id)),
        icon: const Icon(Icons.refresh_rounded),
      ),
      const SizedBox(width: AppSpacing.sm),
    ],
  );
}

class _ProfessorTeamTitle extends StatelessWidget {
  const _ProfessorTeamTitle({required this.conversation});

  final ConversationRecord conversation;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(t.academic.ta_team_chat, maxLines: 1),
      Text(
        t.messaging.participant_count(count: conversation.members.length),
        maxLines: 1,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ],
  );
}

class ConversationThreadView extends ConsumerStatefulWidget {
  const ConversationThreadView({
    super.key,
    required this.conversation,
    this.embedded = false,
  });

  final ConversationRecord conversation;
  final bool embedded;

  @override
  ConsumerState<ConversationThreadView> createState() =>
      _ConversationThreadViewState();
}

class _ConversationThreadViewState
    extends ConsumerState<ConversationThreadView> {
  final _messageController = TextEditingController();
  final _messageFocus = FocusNode();
  final List<MessageRecord> _olderMessages = [];
  bool _sending = false;
  bool _loadingOlder = false;
  bool _hasOlder = true;
  AuthState? _identity;
  int _pageGeneration = 0;
  bool _messagesLoading = false;

  void _resetPages() {
    _pageGeneration++;
    _olderMessages.clear();
    _hasOlder = true;
    _loadingOlder = false;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _markRead());
  }

  @override
  void dispose() {
    _messageController.dispose();
    _messageFocus.dispose();
    super.dispose();
  }

  bool _isCurrentIdentity(AuthState identity) =>
      mounted &&
      identical(ref.read(authControllerProvider), identity) &&
      identity.isReady &&
      identity.hasPermission(RolePermission.accessForums);

  Future<void> _markRead() async {
    final actor = ref.read(authControllerProvider);
    if (!_isCurrentIdentity(actor)) return;
    try {
      await ref
          .read(conversationRepositoryProvider)
          .markConversationRead(widget.conversation.id);
      if (!_isCurrentIdentity(actor)) return;
      ref.invalidate(conversationsProvider);
    } catch (_) {
      if (_isCurrentIdentity(actor)) _showMessage(t.shared.error);
    }
  }

  Future<void> _send() async {
    final content = _messageController.text.trim();
    if (content.isEmpty || _sending) return;
    final actor = ref.read(authControllerProvider);
    if (!_isCurrentIdentity(actor)) return;
    setState(() => _sending = true);
    try {
      await ref
          .read(conversationRepositoryProvider)
          .sendMessage(
            conversationId: widget.conversation.id,
            content: content,
          );
      if (!_isCurrentIdentity(actor)) return;
      _messageController.clear();
      HapticFeedback.selectionClick();
      ref.invalidate(messagesProvider(widget.conversation.id));
      ref.invalidate(conversationsProvider);
    } catch (_) {
      // Keep the draft in the composer so the user can retry.
      if (_isCurrentIdentity(actor)) {
        _showMessage(t.messaging.send_failed);
      }
    } finally {
      if (_isCurrentIdentity(actor)) setState(() => _sending = false);
    }
  }

  Future<void> _loadOlder(List<MessageRecord> loadedMessages) async {
    if (_loadingOlder || !_hasOlder || loadedMessages.isEmpty) return;
    final actor = ref.read(authControllerProvider);
    if (!_isCurrentIdentity(actor)) return;
    final generation = _pageGeneration;
    setState(() => _loadingOlder = true);
    try {
      final page = await ref
          .read(conversationRepositoryProvider)
          .getMessages(
            widget.conversation.id,
            before: loadedMessages.last.createdAt,
            beforeId: loadedMessages.last.id,
          );
      if (!(_isCurrentIdentity(actor) && generation == _pageGeneration)) return;
      setState(() {
        final knownIds = loadedMessages.map((message) => message.id).toSet();
        _olderMessages.addAll(
          page.where((message) => knownIds.add(message.id)),
        );
        _hasOlder = page.length == 50;
      });
    } catch (_) {
      if (_isCurrentIdentity(actor) && generation == _pageGeneration) {
        _showMessage(t.shared.error);
      }
    } finally {
      if (_isCurrentIdentity(actor) && generation == _pageGeneration) {
        setState(() => _loadingOlder = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final currentUserId = auth.user?.id;
    if (!identical(_identity, auth)) {
      _identity = auth;
      _resetPages();
      _messageController.clear();
      _sending = false;
      _messagesLoading = false;
    }
    if (!auth.isReady || !auth.hasPermission(RolePermission.accessForums)) {
      return HorusEmptyState(
        icon: Icons.lock_outline,
        title: t.messaging.unavailable,
      );
    }
    final messagesAsync = ref.watch(messagesProvider(widget.conversation.id));
    if (messagesAsync.isLoading && !_messagesLoading) _resetPages();
    _messagesLoading = messagesAsync.isLoading;

    return Column(
      children: [
        if (widget.embedded)
          Material(
            color: HorusGlassTheme.of(context).surface,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _ConversationTitle(
                      conversation: widget.conversation,
                    ),
                  ),
                  IconButton(
                    tooltip: t.messaging.refresh,
                    onPressed: () => ref.invalidate(
                      messagesProvider(widget.conversation.id),
                    ),
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
            ),
          ),
        Expanded(
          child: messagesAsync.when(
            loading: () => const HorusLoadingState(),
            error: (_, _) => HorusErrorState(
              message: t.shared.error,
              onRetry: () =>
                  ref.invalidate(messagesProvider(widget.conversation.id)),
            ),
            data: (latest) {
              if (latest.isEmpty && _olderMessages.isEmpty) {
                return HorusEmptyState(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: t.messaging.no_messages,
                );
              }
              final knownIds = latest.map((message) => message.id).toSet();
              final messages = [
                ...latest,
                ..._olderMessages.where((message) => knownIds.add(message.id)),
              ];
              final showOlderControl = _hasOlder && latest.length == 50;
              return RefreshIndicator(
                onRefresh: () async =>
                    ref.invalidate(messagesProvider(widget.conversation.id)),
                child: ListView.builder(
                  key: PageStorageKey<String>(
                    'messages-${widget.conversation.id}',
                  ),
                  reverse: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  itemCount: messages.length + (showOlderControl ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == messages.length) {
                      return Align(
                        alignment: Alignment.center,
                        child: TextButton(
                          onPressed: _loadingOlder
                              ? null
                              : () => _loadOlder(messages),
                          child: _loadingOlder
                              ? const HorusLoadingState(inline: true)
                              : Text(t.messaging.load_older),
                        ),
                      );
                    }
                    return _MessageBubble(
                      message: messages[index],
                      currentUserId: currentUserId,
                    );
                  },
                ),
              );
            },
          ),
        ),
        _MessageComposer(
          controller: _messageController,
          focusNode: _messageFocus,
          isSending: _sending,
          onSend: _send,
        ),
      ],
    );
  }
}

class _ConversationTitle extends ConsumerWidget {
  const _ConversationTitle({required this.conversation});

  final ConversationRecord conversation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(authControllerProvider).user?.id;
    final otherMember = conversation.members.where(
      (member) => member.userId != userId,
    );
    final profile = otherMember.isEmpty ? null : otherMember.first.profile;
    final title = conversation.isGroup
        ? (conversation.title ?? t.academic.groups)
        : (profile?.fullName ?? t.extracted.user);
    return Text(title, maxLines: 1, overflow: TextOverflow.ellipsis);
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.currentUserId});

  final MessageRecord message;
  final String? currentUserId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final own = message.senderId == currentUserId;
    final sender = own
        ? t.messaging.you
        : (message.sender?.fullName ?? t.extracted.user);
    final background = own
        ? (theme.brightness == Brightness.dark
              ? AppColors.navy600
              : AppColors.navy700)
        : theme.colorScheme.surfaceContainerLow;
    final foreground = own ? AppColors.white : theme.colorScheme.onSurface;
    final alignment = own
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart;

    return Semantics(
      container: true,
      child: Align(
        alignment: alignment,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadiusDirectional.only(
                topStart: const Radius.circular(AppRadius.xl),
                topEnd: const Radius.circular(AppRadius.xl),
                bottomStart: Radius.circular(own ? AppRadius.xl : AppRadius.xs),
                bottomEnd: Radius.circular(own ? AppRadius.xs : AppRadius.xl),
              ),
              border: own
                  ? null
                  : Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sender,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: own ? AppColors.white : theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  message.content,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: foreground,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    DateFormat.Hm(
                      Localizations.localeOf(context).toString(),
                    ).format(message.createdAt.toLocal()),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: foreground.withValues(alpha: 0.7),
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

class _MessageComposer extends StatelessWidget {
  const _MessageComposer({
    required this.controller,
    required this.focusNode,
    required this.isSending,
    required this.onSend,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isSending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Material(
      color: HorusGlassTheme.of(context).surface,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                readOnly: isSending,
                minLines: 1,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: t.messaging.message_hint,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) {
                final enabled = value.text.trim().isNotEmpty && !isSending;
                return IconButton.filled(
                  tooltip: t.academic.send_message,
                  constraints: const BoxConstraints.tightFor(
                    width: AppLayout.minimumTouchTarget,
                    height: AppLayout.minimumTouchTarget,
                  ),
                  onPressed: enabled ? onSend : null,
                  icon: isSending
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded),
                );
              },
            ),
          ],
        ),
      ),
    ),
  );
}
