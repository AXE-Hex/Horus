import '../../domain/chat_voice_audio.dart';
import '../providers/chat_audio_kind_provider.dart';
import '../../data/models/chat_attachment.dart';
import '../widgets/chat_message_status.dart';
import '../widgets/chat_voice_recorder.dart';
import 'package:horus/shared/widgets/horus_reference_surface.dart';
import '../providers/chat_media_provider.dart';
import '../widgets/chat_message_attachments.dart';
import '../widgets/chat_media_composer.dart';
import '../widgets/chat_outbox_panel.dart';
import '../providers/chat_privacy_provider.dart';
import '../providers/chat_outbox_provider.dart';
import '../widgets/chat_emoji_picker.dart';
import '../widgets/chat_conversation_header.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../../data/services/chat_local_draft.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_animations.dart';
import '../widgets/chat_presentation.dart';
import '../widgets/chat_message_menu.dart';
import '../widgets/chat_message_visibility.dart';
import '../widgets/chat_message_search.dart';
import '../widgets/chat_lock_gate.dart';
import '../../data/models/chat_message_details.dart';
import 'package:horus/features/feed/presentation/widgets/media_grid.dart';
import 'package:url_launcher/url_launcher.dart';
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

class ConversationThreadScreen extends StatelessWidget {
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
  Widget build(BuildContext context) => _ConversationThreadLayout(
    conversationId: conversationId,
    initialConversation: initialConversation,
    legacyProfessorContext: legacyProfessorContext,
  );
}

class _ConversationThreadLayout extends ConsumerWidget {
  const _ConversationThreadLayout({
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
    if (!auth.isReady || !auth.hasPermission(RolePermission.accessMessaging)) {
      return Scaffold(
        appBar: AppBar(leading: const ChatBackButton()),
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
      loading: () => Scaffold(
        appBar: AppBar(
          leading: const ChatBackButton(),
          title: Text(t.messaging.title),
        ),
        body: const HorusLoadingState(),
      ),
      error: (_, _) => Scaffold(
        appBar: AppBar(leading: const ChatBackButton()),
        body: HorusErrorState(
          message: t.shared.error,
          onRetry: () => ref.invalidate(conversationProvider(conversationId)),
        ),
      ),
      data: (record) {
        if (record == null) {
          return Scaffold(
            appBar: AppBar(leading: const ChatBackButton()),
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
              legacyProfessorContext: legacyProfessorContext,
            );
            final detail = Scaffold(body: thread);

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
}

class ConversationThreadView extends ConsumerStatefulWidget {
  const ConversationThreadView({
    super.key,
    required this.conversation,
    this.embedded = false,
    this.legacyProfessorContext = false,
  });

  final ConversationRecord conversation;
  final bool embedded;
  final bool legacyProfessorContext;

  @override
  ConsumerState<ConversationThreadView> createState() =>
      _ConversationThreadGateState();
}

class _ConversationThreadGateState
    extends ConsumerState<ConversationThreadView> {
  @override
  Widget build(BuildContext context) => ChatLockGate(
    key: ValueKey(widget.conversation.id),
    conversationId: widget.conversation.id,
    builder: (_) => _UnlockedConversationThreadView(
      conversation: widget.conversation,
      embedded: widget.embedded,
      legacyProfessorContext: widget.legacyProfessorContext,
    ),
  );
}

class _UnlockedConversationThreadView extends ConsumerStatefulWidget {
  const _UnlockedConversationThreadView({
    required this.conversation,
    required this.embedded,
    required this.legacyProfessorContext,
  });

  final ConversationRecord conversation;
  final bool embedded;
  final bool legacyProfessorContext;

  @override
  ConsumerState<_UnlockedConversationThreadView> createState() =>
      _ConversationThreadViewState();
}

class _ConversationThreadViewState
    extends ConsumerState<_UnlockedConversationThreadView>
    with WidgetsBindingObserver {
  final _messageController = TextEditingController();
  final _messageFocus = FocusNode();
  final _scrollController = ScrollController();
  final List<MessageRecord> _olderMessages = [];
  List<MessageRecord>? _messageWindow;
  bool _openingWindow = false;
  final Set<String> _receiptRequests = {};
  final Set<String> _failedReceipts = {};
  final Map<String, ChatMessageDetails> _olderDetails = {};
  MessageRecord? _replyTarget;
  MessageRecord? _editing;
  String? _preEditDraft;
  MessageRecord? _preEditReply;
  bool _sending = false;
  bool _selecting = false;
  final Set<String> _selectedMessages = {};
  bool _loadingOlder = false;
  bool _hasOlder = true;
  AuthState? _identity;
  int _pageGeneration = 0;
  bool _messagesLoading = false;
  String? _lastReadMessageKey;
  bool _atLatest = true;
  late final ChatLocalDraft _draftStorage;
  Timer? _draftTimer;
  String? _draftUser;
  bool _restoringDraft = false;
  bool _draftStorageFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _draftStorage = ref.read(chatLocalDraftProvider);
    _messageController.addListener(_draftChanged);
    _scrollController.addListener(_trackVisibleMessages);
  }

  String _draftOwner(AuthState actor) => chatAuthorizationStorageOwner(actor);

  void _draftChanged() {
    if (_restoringDraft || _sending) return;
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 400), _saveLocalDraft);
  }

  Future<void> _saveLocalDraft() async {
    final owner = _draftUser;
    if (owner == null || _restoringDraft) return;
    final content = _messageController.text;
    try {
      await _draftStorage.save(owner, widget.conversation.id, content);
    } catch (_) {
      if (mounted && _draftUser == owner && !_draftStorageFailed) {
        _draftStorageFailed = true;
        _showMessage(t.messaging.draft_storage_failed);
      }
    }
  }

  Future<void> _restoreLocalDraft(AuthState actor) async {
    try {
      final content = await _draftStorage.read(
        _draftOwner(actor),
        widget.conversation.id,
      );
      if (!_isCurrentIdentity(actor) || _messageController.text.isNotEmpty) {
        return;
      }
      _restoringDraft = true;
      _messageController.text = content ?? '';
      _restoringDraft = false;
    } catch (_) {
      if (_isCurrentIdentity(actor)) {
        _showMessage(t.messaging.draft_storage_failed);
      }
    }
  }

  void _trackVisibleMessages() {
    final atLatest =
        _scrollController.hasClients && _scrollController.offset <= 24;
    if (atLatest != _atLatest && mounted) setState(() => _atLatest = atLatest);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _draftTimer?.cancel();
      _saveLocalDraft();
    }
    if (mounted) setState(() {});
  }

  bool get _canAcknowledgeVisibleMessages {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    return _messageWindow == null &&
        _atLatest &&
        (lifecycle == null || lifecycle == AppLifecycleState.resumed) &&
        ModalRoute.of(context)?.isCurrent != false;
  }

  void _resetPages() {
    _pageGeneration++;
    _lastReadMessageKey = null;
    _olderMessages.clear();
    _olderDetails.clear();
    _messageWindow = null;
    _hasOlder = true;
    _loadingOlder = false;
  }

  @override
  void dispose() {
    _draftTimer?.cancel();
    _saveLocalDraft();
    _messageController.removeListener(_draftChanged);
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.removeListener(_trackVisibleMessages);
    _scrollController.dispose();
    _messageController.dispose();
    _messageFocus.dispose();
    super.dispose();
  }

  bool _isCurrentIdentity(AuthState identity) =>
      mounted &&
      identical(ref.read(authControllerProvider), identity) &&
      identity.isReady &&
      identity.hasPermission(RolePermission.accessMessaging);

  Future<void> _acknowledgeReceipts(
    List<MessageRecord> messages,
    AuthState actor, {
    bool read = false,
    bool retry = false,
  }) async {
    if (!_isCurrentIdentity(actor)) return;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (read &&
        ((lifecycle != null && lifecycle != AppLifecycleState.resumed) ||
            ModalRoute.of(context)?.isCurrent == false)) {
      return;
    }
    String key(MessageRecord m) =>
        '${actor.user!.id}:$read:${m.id}:${m.createdAt}';
    final pending = messages
        .where(
          (m) =>
              !_receiptRequests.contains(key(m)) &&
              (retry || !_failedReceipts.contains(key(m))),
        )
        .take(100)
        .toList();
    if (pending.isEmpty) return;
    final keys = pending.map(key).toSet();
    _receiptRequests.addAll(keys);
    try {
      await ref
          .read(conversationRepositoryProvider)
          .acknowledgeMessages(widget.conversation.id, pending, read: read);
      if (!_isCurrentIdentity(actor)) return;
      _failedReceipts.removeAll(keys);
      ref.invalidate(messageDetailsProvider(widget.conversation.id));
    } catch (_) {
      if (_isCurrentIdentity(actor)) {
        _failedReceipts.addAll(keys);
        _showMessage(
          t.messaging.receipt_failed,
          onRetry: () =>
              _acknowledgeReceipts(pending, actor, read: read, retry: true),
        );
      }
    } finally {
      _receiptRequests.removeAll(keys);
    }
  }

  Future<void> _markRead(MessageRecord seen, AuthState actor) async {
    if (!_isCurrentIdentity(actor) || !_canAcknowledgeVisibleMessages) return;
    try {
      await ref
          .read(conversationRepositoryProvider)
          .markConversationRead(
            widget.conversation.id,
            messageId: seen.id,
            createdAt: seen.createdAt,
          );
      if (!_isCurrentIdentity(actor)) return;
      ref.invalidate(conversationsProvider);
    } catch (_) {
      if (mounted && _isCurrentIdentity(actor)) {
        _lastReadMessageKey = null;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t.shared.error),
            action: SnackBarAction(
              label: t.shared.retry,
              onPressed: () => _markRead(seen, actor),
            ),
          ),
        );
      }
    }
  }

  Future<void> _openMessage(MessageRecord target) async {
    final actor = ref.read(authControllerProvider);
    if (!_isCurrentIdentity(actor) || _openingWindow) return;
    final generation = _pageGeneration;
    setState(() => _openingWindow = true);
    try {
      final repository = ref.read(conversationRepositoryProvider);
      final anchor = await repository.getMessage(target);
      if (!_isCurrentIdentity(actor) || generation != _pageGeneration) return;
      if (anchor == null) {
        _showMessage(t.messaging.quote_unavailable);
        return;
      }
      final older = await repository.getMessages(
        widget.conversation.id,
        before: anchor.createdAt,
        beforeId: anchor.id,
      );
      final details = await repository.messageDetailsBatch(
        widget.conversation.id,
        [anchor, ...older],
      );
      if (!_isCurrentIdentity(actor) || generation != _pageGeneration) return;
      setState(() {
        _messageWindow = [anchor, ...older];
        _olderDetails.addAll(details);
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_isCurrentIdentity(actor) && _scrollController.hasClients) {
          _scrollController.jumpTo(0);
        }
      });
    } catch (_) {
      if (_isCurrentIdentity(actor)) {
        _showMessage(t.messaging.quote_unavailable);
      }
    } finally {
      if (_isCurrentIdentity(actor)) setState(() => _openingWindow = false);
    }
  }

  Future<void> _searchConversation() async {
    final actor = ref.read(authControllerProvider);
    final target = await showDialog<MessageRecord>(
      context: context,
      builder: (_) => ChatMessageSearch(conversationId: widget.conversation.id),
    );
    if (target != null && _isCurrentIdentity(actor)) await _openMessage(target);
  }

  Future<void> _send() async {
    final content = _messageController.text.trim();
    if (content.isEmpty || _sending) return;
    final actor = ref.read(authControllerProvider);
    if (!_isCurrentIdentity(actor)) return;
    setState(() => _sending = true);
    try {
      final repository = ref.read(conversationRepositoryProvider);
      if (_editing != null) {
        await repository.editMessage(_editing!, content);
      } else {
        if (ref.read(chatOutboxProvider).hasError) {
          ref.invalidate(chatOutboxProvider);
        }
        final outbox = await ref.read(chatOutboxProvider.future);
        if (!_isCurrentIdentity(actor)) return;
        if (outbox.supported) {
          await ref
              .read(chatOutboxProvider.notifier)
              .enqueue(
                conversationId: widget.conversation.id,
                content: content,
                replyToId: _replyTarget?.id,
              );
        } else if (_replyTarget != null) {
          await repository.replyToMessage(_replyTarget!, content);
        } else {
          await repository.sendMessage(
            conversationId: widget.conversation.id,
            content: content,
          );
        }
      }
      if (!_isCurrentIdentity(actor)) return;
      final editing = _editing != null;
      _messageController.text = editing ? _preEditDraft ?? '' : '';
      _draftTimer?.cancel();
      await _saveLocalDraft();
      if (!_isCurrentIdentity(actor)) return;
      setState(() {
        _replyTarget = editing ? _preEditReply : null;
        _editing = null;
        _preEditDraft = null;
        _preEditReply = null;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_isCurrentIdentity(actor) || !_scrollController.hasClients) return;
        final duration = AppMotion.duration(context, AppDurations.standard);
        if (duration == Duration.zero) {
          _scrollController.jumpTo(0);
        } else {
          _scrollController.animateTo(
            0,
            duration: duration,
            curve: Curves.easeOut,
          );
        }
      });
      HapticFeedback.selectionClick();
      ref.invalidate(messagesProvider(widget.conversation.id));
      ref.invalidate(conversationsProvider);
    } catch (_) {
      // Keep the draft in the composer so the user can retry.
      if (_isCurrentIdentity(actor)) {
        _showMessage(
          _editing == null
              ? t.messaging.send_failed
              : t.messaging.action_failed,
          onRetry: _send,
        );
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
      final details =
          ref.read(messageDetailsProvider(widget.conversation.id)).hasValue
          ? await ref
                .read(conversationRepositoryProvider)
                .messageDetailsBatch(widget.conversation.id, page)
          : <String, ChatMessageDetails>{};
      if (!(_isCurrentIdentity(actor) && generation == _pageGeneration)) return;
      setState(() {
        _olderDetails.addAll(details);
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

  void _showMessage(String message, {VoidCallback? onRetry}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: onRetry == null
              ? null
              : SnackBarAction(label: t.shared.retry, onPressed: onRetry),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final currentUserId = auth.user?.id;
    if (!identical(_identity, auth)) {
      _saveLocalDraft();
      _identity = auth;
      _selectedMessages.clear();
      _selecting = false;
      _draftUser = auth.isReady ? _draftOwner(auth) : null;
      _resetPages();
      _restoringDraft = true;
      _messageController.clear();
      _restoringDraft = false;
      if (auth.isReady) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_isCurrentIdentity(auth)) _restoreLocalDraft(auth);
        });
      }
      _replyTarget = null;
      _editing = null;
      _preEditDraft = null;
      _preEditReply = null;
      _sending = false;
      _messagesLoading = false;
    }
    if (!auth.isReady || !auth.hasPermission(RolePermission.accessMessaging)) {
      return HorusEmptyState(
        icon: Icons.lock_outline,
        title: t.messaging.unavailable,
      );
    }
    final messagesAsync = ref.watch(messagesProvider(widget.conversation.id));
    final messageDetails = ref
        .watch(messageDetailsProvider(widget.conversation.id))
        .asData
        ?.value;
    if (messagesAsync.isLoading && !_messagesLoading) _resetPages();
    _messagesLoading = messagesAsync.isLoading;
    final messages = messagesAsync.asData?.value;
    if (!messagesAsync.isLoading &&
        !messagesAsync.hasError &&
        messages != null &&
        messages.isNotEmpty) {
      final seen = messages.first;
      final key = '${seen.id}:${seen.createdAt.toUtc().toIso8601String()}';
      if (key != _lastReadMessageKey) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_isCurrentIdentity(auth) &&
              _canAcknowledgeVisibleMessages &&
              _lastReadMessageKey != key) {
            _lastReadMessageKey = key;
            _markRead(seen, auth);
          }
        });
      }
    }

    final received = [...?messages, ..._olderMessages, ...?_messageWindow]
        .where((m) {
          final details = messageDetails?[m.id] ?? _olderDetails[m.id];
          return details?.canAcknowledge == true &&
              details?.deliveryAcknowledged != true;
        })
        .toList();
    if (received.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_isCurrentIdentity(auth)) _acknowledgeReceipts(received, auth);
      });
    }

    return HorusReferenceSurface(
      child: Column(
        children: [
          ChatConversationHeader(
            conversation: widget.conversation,
            currentUserId: currentUserId,
            showBack: !widget.embedded,
            legacyProfessorContext: widget.legacyProfessorContext,
            onSelectMessages: () => setState(() {
              _selecting = !_selecting;
              _selectedMessages.clear();
            }),
            onSearch: _searchConversation,
            onRefresh: () =>
                ref.invalidate(messagesProvider(widget.conversation.id)),
          ),
          if (_selecting)
            Row(
              children: [
                const SizedBox(width: AppSpacing.gridSpacing),
                Expanded(
                  child: Text(
                    '${t.messaging.workspace.selected}: ${_selectedMessages.length}',
                  ),
                ),
                IconButton(
                  tooltip: t.shared.close,
                  onPressed: () => setState(() {
                    _selecting = false;
                    _selectedMessages.clear();
                  }),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          if (_openingWindow) const LinearProgressIndicator(),
          if (_messageWindow != null)
            TextButton.icon(
              icon: const Icon(Icons.arrow_downward),
              label: Text(t.messaging.return_latest),
              onPressed: () => setState(() => _messageWindow = null),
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
                final messages =
                    _messageWindow ??
                    [
                      ...latest,
                      ..._olderMessages.where(
                        (message) => knownIds.add(message.id),
                      ),
                    ];
                final showOlderControl =
                    _messageWindow == null && _hasOlder && latest.length == 50;
                return RefreshIndicator(
                  onRefresh: () async =>
                      ref.invalidate(messagesProvider(widget.conversation.id)),
                  child: ListView.builder(
                    key: PageStorageKey<String>(
                      'messages-${widget.conversation.id}',
                    ),
                    controller: _scrollController,
                    reverse: true,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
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
                      final message = messages[index];
                      final older = index + 1 < messages.length
                          ? messages[index + 1]
                          : null;
                      final firstOfDay =
                          older == null ||
                          !DateUtils.isSameDay(
                            older.createdAt.toLocal(),
                            message.createdAt.toLocal(),
                          );
                      return Column(
                        children: [
                          if (firstOfDay)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.lg,
                              ),
                              child: Semantics(
                                container: true,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: AppColors.darkSurface,
                                    border: Border.all(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.outlineVariant,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.full,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.md,
                                      vertical: AppSpacing.xs,
                                    ),
                                    child: Text(
                                      DateFormat.yMMMd(
                                        Localizations.localeOf(
                                          context,
                                        ).toString(),
                                      ).format(message.createdAt.toLocal()),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            color: AppColors.neutral100,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ChatMessageMenu(
                            message: message,
                            selected: _selecting
                                ? _selectedMessages.contains(message.id)
                                : null,
                            onSelection: (_) => setState(() {
                              if (!_selectedMessages.remove(message.id)) {
                                _selectedMessages.add(message.id);
                              }
                            }),
                            onReply: (target) {
                              setState(() {
                                if (_editing != null) {
                                  _messageController.text = _preEditDraft ?? '';
                                }
                                _replyTarget = target;
                                _editing = null;
                                _preEditDraft = null;
                                _preEditReply = null;
                              });
                              _messageFocus.requestFocus();
                            },
                            onEdit: (target) {
                              setState(() {
                                if (_editing == null) {
                                  _preEditDraft = _messageController.text;
                                  _preEditReply = _replyTarget;
                                }
                                _editing = target;
                                _replyTarget = null;
                              });
                              _messageController.text = target.content;
                              _messageFocus.requestFocus();
                            },
                            onChanged: () {
                              setState(_resetPages);
                              ref.invalidate(
                                messagesProvider(widget.conversation.id),
                              );
                              ref.invalidate(conversationsProvider);
                            },
                            child: ChatMessageVisibility(
                              key: ValueKey(
                                'receipt-${message.id}-${message.createdAt}',
                              ),
                              enabled:
                                  (messageDetails?[message.id] ??
                                              _olderDetails[message.id])
                                          ?.canAcknowledge ==
                                      true &&
                                  (messageDetails?[message.id] ??
                                              _olderDetails[message.id])
                                          ?.readAcknowledged !=
                                      true,
                              onVisible: () => _acknowledgeReceipts(
                                [message],
                                auth,
                                read: true,
                              ),
                              child: _MessageBubble(
                                message: message,
                                currentUserId: currentUserId,
                                details:
                                    messageDetails?[message.id] ??
                                    _olderDetails[message.id],
                                onOpenReply: message.reply == null
                                    ? null
                                    : () => _openMessage(
                                        MessageRecord(
                                          id: message.reply!.id,
                                          conversationId:
                                              message.conversationId,
                                          senderId: '',
                                          content: '',
                                          status: MessageStatus.unknown,
                                          isEdited: false,
                                          createdAt: message.reply!.createdAt,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
          ),
          if (_replyTarget != null || _editing != null)
            ListTile(
              leading: Icon(
                _editing != null ? Icons.edit_outlined : Icons.reply,
              ),
              title: Text(
                _editing != null ? t.messaging.editing : t.messaging.reply,
              ),
              subtitle: Text(
                (_editing ?? _replyTarget)!.content,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: IconButton(
                tooltip: t.messaging.cancel_action,
                icon: const Icon(Icons.close),
                onPressed: () => setState(() {
                  final editing = _editing != null;
                  if (editing) _messageController.text = _preEditDraft ?? '';
                  _editing = null;
                  _replyTarget = editing ? _preEditReply : null;
                  _preEditDraft = null;
                  _preEditReply = null;
                }),
              ),
            ),
          ChatMediaLoadState(conversationId: widget.conversation.id),
          ChatOutboxPanel(conversationId: widget.conversation.id),
          _MessageComposer(
            conversationId: widget.conversation.id,
            controller: _messageController,
            focusNode: _messageFocus,
            isSending: _sending,
            onSend: _send,
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends ConsumerWidget {
  const _MessageBubble({
    required this.message,
    required this.currentUserId,
    this.onOpenReply,
    this.details,
  });

  final MessageRecord message;
  final String? currentUserId;
  final VoidCallback? onOpenReply;
  final ChatMessageDetails? details;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
    final mediaEnabled =
        ref.watch(chatMediaSupportedProvider).asData?.value == true;
    final mediaIndex = mediaEnabled
        ? ref
              .watch(chatAttachmentIndexProvider(message.conversationId))
              .asData
              ?.value
        : null;
    final List<ChatAttachment> attachments = mediaIndex == null
        ? const []
        : mediaIndex[message.id] ??
              ref
                  .watch(
                    chatMessageAttachmentsProvider((
                      message.id,
                      message.createdAt,
                    )),
                  )
                  .asData
                  ?.value ??
              const [];
    Widget fit(Widget child) => message.mediaUrl == null && attachments.isEmpty
        ? IntrinsicWidth(child: child)
        : child;

    final alignment = own
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart;

    final voice =
        attachments.length == 1 &&
        attachments.single.mimeType == 'audio/wav' &&
        ref.watch(chatAudioKindProvider(attachments.single.id)).asData?.value ==
            ChatAudioKind.voiceNote;
    final pureVisual =
        attachments.isNotEmpty &&
        attachments.every(
          (a) =>
              a.mimeType.startsWith('image/') ||
              a.mimeType.startsWith('video/'),
        );
    if ((voice || pureVisual) &&
        message.status != MessageStatus.deleted &&
        message.deletedAt == null &&
        message.mediaUrl == null) {
      return LayoutBuilder(
        builder: (context, c) => Align(
          widthFactor: 1,
          alignment: alignment,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!own && !voice) ...[
                  ChatAvatar(
                    name: sender,
                    url: message.sender?.avatarUrl,
                    size: 32,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Flexible(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: ((c.maxWidth - (own || voice ? 0 : 40)) * .78)
                          .clamp(80, 380),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: background,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: ChatMessageAttachments(
                          message: message,
                          compactBubble: true,
                          foreground: foreground,
                          header: message.reply == null
                              ? null
                              : InkWell(
                                  onTap: onOpenReply,
                                  child: Padding(
                                    padding: const EdgeInsets.all(
                                      AppSpacing.xs,
                                    ),
                                    child: Text(
                                      message.reply!.content,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(color: foreground),
                                    ),
                                  ),
                                ),
                          footer: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (details?.forwarded == true)
                                Text(
                                  t.messaging.forwarded,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: foreground,
                                  ),
                                ),
                              if (details != null)
                                Wrap(
                                  spacing: AppSpacing.xs,
                                  children: [
                                    if (details!.starred)
                                      Icon(
                                        Icons.star,
                                        size: 16,
                                        color: foreground,
                                        semanticLabel: t.messaging.star,
                                      ),
                                    if (details!.pinned)
                                      Icon(
                                        Icons.push_pin,
                                        size: 16,
                                        color: foreground,
                                        semanticLabel: t.messaging.pin,
                                      ),
                                    for (final emoji
                                        in details!.reactions
                                            .map((r) => r.emoji)
                                            .toSet())
                                      Text(
                                        '$emoji ${details!.reactions.where((r) => r.emoji == emoji).length}',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(color: foreground),
                                      ),
                                  ],
                                ),
                              ChatMessageStatus(
                                message: message,
                                currentUserId: currentUserId,
                                foreground: foreground,
                                details: details,
                              ),
                            ],
                          ),
                          avatar: ChatAvatar(
                            name: sender,
                            url: own
                                ? ref
                                      .watch(authControllerProvider)
                                      .profile
                                      ?.avatarUrl
                                : message.sender?.avatarUrl,
                            size: 32,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) => Semantics(
        container: true,
        child: Align(
          alignment: alignment,
          widthFactor: 1,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!own) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: ChatAvatar(
                    name: sender,
                    url: message.sender?.avatarUrl,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: 112,
                    maxWidth: ((constraints.maxWidth - (own ? 0 : 40)) * .85)
                        .clamp(112, 520),
                  ),
                  child: fit(
                    Container(
                      margin: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                      ),
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.md,
                        AppSpacing.sm,
                        AppSpacing.md,
                        AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: AppColors.surfaceDepth(background),
                        ),
                        borderRadius: BorderRadiusDirectional.only(
                          topStart: const Radius.circular(AppRadius.xl),
                          topEnd: const Radius.circular(AppRadius.xl),
                          bottomStart: Radius.circular(
                            own ? AppRadius.xl : AppRadius.xs,
                          ),
                          bottomEnd: Radius.circular(
                            own ? AppRadius.xs : AppRadius.xl,
                          ),
                        ),
                        border: own
                            ? null
                            : Border.all(
                                color: theme.colorScheme.outlineVariant,
                              ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 36),
                            child: Text(
                              sender,
                              style: chatTextStyle(theme.textTheme.labelSmall)
                                  ?.copyWith(
                                    color: own
                                        ? AppColors.white
                                        : theme.colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                          if (details?.forwarded ?? false)
                            Text(
                              t.messaging.forwarded,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: foreground,
                              ),
                            ),
                          const SizedBox(height: AppSpacing.xs),
                          if (message.reply != null &&
                              message.status != MessageStatus.deleted &&
                              message.deletedAt == null)
                            InkWell(
                              onTap: onOpenReply,
                              child: Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(
                                  bottom: AppSpacing.sm,
                                ),
                                padding: const EdgeInsets.all(AppSpacing.sm),
                                decoration: BoxDecoration(
                                  color: foreground.withValues(alpha: .08),
                                  border: BorderDirectional(
                                    start: BorderSide(
                                      color: foreground.withValues(alpha: .5),
                                      width: 3,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  message.reply!.content,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: chatTextStyle(
                                    theme.textTheme.bodySmall,
                                  )?.copyWith(color: foreground),
                                ),
                              ),
                            ),
                          if (message.mediaUrl != null &&
                              message.status != MessageStatus.deleted &&
                              message.deletedAt == null)
                            _MessageAttachment(
                              url: message.mediaUrl!,
                              foreground: foreground,
                            ),
                          ChatMessageAttachments(message: message),
                          Text(
                            message.status == MessageStatus.deleted ||
                                    message.deletedAt != null
                                ? t.messaging.deleted_message
                                : message.content,
                            style: chatTextStyle(
                              theme.textTheme.bodyMedium,
                            )?.copyWith(color: foreground),
                          ),
                          if (details != null)
                            Wrap(
                              spacing: AppSpacing.sm,
                              children: [
                                if (details!.starred)
                                  Icon(
                                    Icons.star,
                                    size: 16,
                                    color: foreground,
                                    semanticLabel: t.messaging.star,
                                  ),
                                if (details!.pinned)
                                  Icon(
                                    Icons.push_pin,
                                    size: 16,
                                    color: foreground,
                                    semanticLabel: t.messaging.pin,
                                  ),
                                for (final emoji
                                    in details!.reactions
                                        .map((r) => r.emoji)
                                        .toSet())
                                  Text(
                                    '$emoji ${details!.reactions.where((r) => r.emoji == emoji).length}',
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(color: foreground),
                                  ),
                              ],
                            ),
                          const SizedBox(height: AppSpacing.xs),
                          ChatMessageStatus(
                            message: message,
                            currentUserId: currentUserId,
                            foreground: foreground,
                            details: details,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageComposer extends StatelessWidget {
  const _MessageComposer({
    required this.conversationId,
    required this.controller,
    required this.focusNode,
    required this.isSending,
    required this.onSend,
  });

  final String conversationId;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isSending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Material(
      color: HorusGlassTheme.of(context).surface,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: ChatInlineVoiceComposer(
          conversationId: conversationId,
          builder: (microphone) => Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ChatMediaComposerButton(conversationId: conversationId),
              IconButton(
                tooltip: t.messaging.emoji,
                onPressed: isSending
                    ? null
                    : () => insertChatEmoji(context, controller, focusNode),
                icon: const Icon(Icons.emoji_emotions_outlined),
              ),
              Expanded(
                child: CallbackShortcuts(
                  bindings: {
                    const SingleActivator(
                      LogicalKeyboardKey.enter,
                      control: true,
                    ): onSend,
                    const SingleActivator(LogicalKeyboardKey.enter, meta: true):
                        onSend,
                  },
                  child: TextField(
                    controller: controller,
                    style: chatTextStyle(Theme.of(context).textTheme.bodyLarge),
                    focusNode: focusNode,
                    readOnly: isSending,
                    minLines: 1,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.newline,
                    onSubmitted: (_) => onSend(),
                    decoration: InputDecoration(
                      hintText: t.messaging.message_hint,
                      filled: true,
                      fillColor: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.sm,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) {
                  if (value.text.trim().isEmpty && !isSending) {
                    return microphone;
                  }
                  final enabled = value.text.trim().isNotEmpty && !isSending;
                  return IconButton.filled(
                    style: IconButton.styleFrom(
                      foregroundColor: AppColors.navy900,
                      backgroundColor: AppColors.gold500,
                    ),
                    tooltip: t.academic.send_message,
                    constraints: const BoxConstraints.tightFor(
                      width: AppLayout.minimumTouchTarget,
                      height: AppLayout.minimumTouchTarget,
                    ),
                    onPressed: enabled ? onSend : null,
                    icon: AnimatedSwitcher(
                      duration: AppMotion.duration(context, AppDurations.micro),
                      child: isSending
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(
                              Icons.send_rounded,
                              key: ValueKey('send-ready'),
                            ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Render the existing backend media field without adding unsupported upload actions.
class _MessageAttachment extends StatelessWidget {
  const _MessageAttachment({required this.url, required this.foreground});
  final String url;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !{'http', 'https'}.contains(uri.scheme) ||
        uri.host.isEmpty) {
      return Text(t.shared.error);
    }
    final path = uri.path.toLowerCase();
    final visual = RegExp(
      r'\.(png|jpe?g|webp|gif|avif|mp4|webm|mov)$',
    ).hasMatch(path);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: visual
          ? SizedBox(
              width: 360,
              child: MediaGrid(
                mediaUrls: [url],
                aspectRatio: 4 / 3,
                borderRadius: AppRadius.sm,
              ),
            )
          : TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: foreground,
                textStyle: chatTextStyle(
                  Theme.of(context).textTheme.labelLarge,
                ),
              ),
              onPressed: () async {
                try {
                  final opened = await launchUrl(
                    uri,
                    mode: LaunchMode.externalApplication,
                  );
                  if (!opened && context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(t.shared.error)));
                  }
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(t.shared.error)));
                  }
                }
              },
              icon: const Icon(Icons.attach_file_rounded),
              label: Text(
                uri.pathSegments.isEmpty
                    ? t.messaging.attachment
                    : uri.pathSegments.last,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
    );
  }
}
