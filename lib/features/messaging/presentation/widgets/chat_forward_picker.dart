import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';

class ChatForwardPicker extends ConsumerStatefulWidget {
  const ChatForwardPicker({super.key});
  @override
  ConsumerState<ChatForwardPicker> createState() => _ChatForwardPickerState();
}

class _ChatForwardPickerState extends ConsumerState<ChatForwardPicker> {
  final _conversations = <ConversationRecord>[];
  AuthState? _identity;
  bool _loading = false;
  bool _failed = false;
  bool _hasMore = true;

  Future<void> _load(AuthState actor) async {
    if (_loading ||
        !_hasMore ||
        !actor.isReady ||
        !actor.hasPermission(RolePermission.accessMessaging)) {
      return;
    }
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final page = await ref
          .read(conversationRepositoryProvider)
          .getConversations(offset: _conversations.length);
      if (!mounted || !identical(ref.read(authControllerProvider), actor)) {
        return;
      }
      setState(() {
        final known = _conversations.map((c) => c.id).toSet();
        _conversations.addAll(page.where((c) => known.add(c.id)));
        _hasMore = page.length == 30;
      });
    } catch (_) {
      if (mounted && identical(ref.read(authControllerProvider), actor)) {
        setState(() => _failed = true);
      }
    } finally {
      if (mounted && identical(ref.read(authControllerProvider), actor)) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final actor = ref.watch(authControllerProvider);
    if (!identical(_identity, actor)) {
      _identity = actor;
      _conversations.clear();
      _loading = false;
      _hasMore = true;
      _failed = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && identical(ref.read(authControllerProvider), actor)) {
          _load(actor);
        }
      });
    }
    return AlertDialog(
      title: Text(t.messaging.forward),
      content: SizedBox(
        width: 480,
        height: MediaQuery.sizeOf(context).height * .5,
        child: Column(
          children: [
            if (_loading) const LinearProgressIndicator(),
            if (_failed)
              TextButton(
                onPressed: () => _load(actor),
                child: Text(t.shared.retry),
              ),
            Expanded(
              child: ListView(
                children: [
                  for (final conversation in _conversations)
                    ListTile(
                      leading: Icon(
                        conversation.isGroup
                            ? Icons.groups
                            : Icons.person_outline,
                      ),
                      title: Text(
                        conversation.isGroup
                            ? conversation.title ?? t.academic.groups
                            : conversation.members
                                  .where((m) => m.userId != actor.user?.id)
                                  .map(
                                    (m) =>
                                        m.profile?.fullName ?? t.extracted.user,
                                  )
                                  .join(', '),
                      ),
                      onTap: () => Navigator.pop(context, conversation.id),
                    ),
                  if (_hasMore && !_loading && !_failed)
                    TextButton(
                      onPressed: () => _load(actor),
                      child: Text(t.messaging.load_more),
                    ),
                  if (!_hasMore && _conversations.isEmpty)
                    Text(t.messaging.no_conversations),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.shared.cancel),
        ),
      ],
    );
  }
}
