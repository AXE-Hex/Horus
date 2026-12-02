import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:horus/features/messaging/presentation/providers/conversation_provider.dart';

/// A directory profile is discoverable without necessarily being messageable.
/// The server checks eligibility again when atomically opening the conversation.
class CollegeDirectMessageButton extends ConsumerStatefulWidget {
  const CollegeDirectMessageButton({
    super.key,
    required this.peerId,
    this.label,
  });

  final String peerId;
  final String? label;

  @override
  ConsumerState<CollegeDirectMessageButton> createState() =>
      _CollegeDirectMessageButtonState();
}

class _CollegeDirectMessageButtonState
    extends ConsumerState<CollegeDirectMessageButton> {
  bool _opening = false;
  bool _failed = false;
  AuthState? _identity;

  @override
  void didUpdateWidget(CollegeDirectMessageButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.peerId != widget.peerId) {
      _opening = false;
      _failed = false;
    }
  }

  Future<void> _open() async {
    if (_opening) return;
    final actor = ref.read(authControllerProvider);
    final peerId = widget.peerId;
    bool current() =>
        mounted &&
        widget.peerId == peerId &&
        identical(ref.read(authControllerProvider), actor);
    setState(() {
      _opening = true;
      _failed = false;
    });
    try {
      final id = await ref
          .read(conversationRepositoryProvider)
          .openCollegeConversation(peerId);
      if (mounted && current()) {
        ref.invalidate(conversationsProvider);
        context.push('/conversations/${Uri.encodeComponent(id)}');
      }
    } catch (_) {
      if (current()) setState(() => _failed = true);
    } finally {
      if (current()) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    if (!identical(_identity, auth)) {
      _identity = auth;
      _opening = false;
      _failed = false;
    }
    final eligibility = ref.watch(
      canMessageCollegeMemberProvider(widget.peerId),
    );
    if (eligibility.hasError) {
      return TextButton.icon(
        onPressed: () =>
            ref.invalidate(canMessageCollegeMemberProvider(widget.peerId)),
        icon: const Icon(Icons.refresh),
        label: Text(t.messaging.start_failed),
      );
    }
    if (eligibility.isLoading || eligibility.asData?.value != true) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FilledButton.icon(
          onPressed: _opening ? null : _open,
          icon: _opening
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.chat_bubble_outline, size: 18),
          label: Text(widget.label ?? t.messaging.new_message),
        ),
        if (_failed)
          Text(
            t.messaging.start_failed,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    );
  }
}
