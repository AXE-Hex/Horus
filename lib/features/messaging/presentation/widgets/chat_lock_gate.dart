import 'package:horus/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import '../../data/services/chat_device_lock.dart';
import '../providers/chat_privacy_provider.dart';
import 'chat_presentation.dart';

class ChatLockGate extends ConsumerStatefulWidget {
  const ChatLockGate({
    super.key,
    required this.conversationId,
    required this.builder,
  });
  final String conversationId;
  final WidgetBuilder builder;
  @override
  ConsumerState<ChatLockGate> createState() => _ChatLockGateState();
}

class _ChatLockGateState extends ConsumerState<ChatLockGate>
    with WidgetsBindingObserver {
  bool _unlocked = false;
  bool _authenticating = false;
  bool _failed = false;
  AuthState? _actor;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && !_authenticating && mounted) {
      setState(() => _unlocked = false);
    }
  }

  Future<void> _unlock() async {
    if (_authenticating) return;
    final actor = ref.read(authControllerProvider);
    setState(() {
      _authenticating = true;
      _failed = false;
    });
    try {
      final allowed = await ref
          .read(chatDeviceLockProvider)
          .authenticate(t.messaging.unlock_reason);
      if (!mounted || !identical(ref.read(authControllerProvider), actor)) {
        return;
      }
      setState(() {
        _unlocked = allowed;
        _failed = !allowed;
      });
    } catch (_) {
      if (mounted && identical(ref.read(authControllerProvider), actor)) {
        setState(() => _failed = true);
      }
    } finally {
      if (mounted && identical(ref.read(authControllerProvider), actor)) {
        setState(() => _authenticating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    if (!identical(_actor, auth)) {
      _actor = auth;
      _unlocked = false;
      _authenticating = false;
      _failed = false;
    }
    if (!auth.isReady || !auth.hasPermission(RolePermission.accessMessaging)) {
      return Scaffold(
        appBar: AppBar(leading: const ChatBackButton()),
        body: Center(
          child: auth.isLoading
              ? const CircularProgressIndicator()
              : Text(t.messaging.unavailable),
        ),
      );
    }
    final enabled = ref.watch(chatLockEnabledProvider(widget.conversationId));
    if (enabled.asData?.value == false || (enabled.hasValue && _unlocked)) {
      return widget.builder(context);
    }
    return Scaffold(
      appBar: AppBar(leading: const ChatBackButton()),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline, size: 48),
                const SizedBox(height: AppSpacing.fieldSpacing),
                Text(
                  t.messaging.locked_chat,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.fieldSpacing),
                if (enabled.isLoading || _authenticating)
                  const CircularProgressIndicator()
                else if (enabled.hasError)
                  TextButton(
                    onPressed: () => ref.invalidate(
                      chatLockEnabledProvider(widget.conversationId),
                    ),
                    child: Text(t.shared.retry),
                  )
                else
                  FilledButton.icon(
                    onPressed: _unlock,
                    icon: const Icon(Icons.fingerprint),
                    label: Text(t.messaging.unlock),
                  ),
                if (_failed) Text(t.messaging.unlock_failed),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ChatLockButton extends ConsumerStatefulWidget {
  const ChatLockButton({super.key, required this.conversationId});
  final String conversationId;
  @override
  ConsumerState<ChatLockButton> createState() => _ChatLockButtonState();
}

class _ChatLockButtonState extends ConsumerState<ChatLockButton> {
  bool _busy = false;
  Future<void> _toggle(bool enabled) async {
    if (_busy) return;
    final actor = ref.read(authControllerProvider);
    if (!actor.isReady ||
        !actor.hasPermission(RolePermission.accessMessaging)) {
      return;
    }
    final service = ref.read(chatDeviceLockProvider);
    setState(() => _busy = true);
    try {
      if (!service.supported) {
        throw UnsupportedError('Device authentication unavailable');
      }
      final changed = await service.setEnabled(
        actor.user!.id,
        widget.conversationId,
        enabled: !enabled,
        reason: t.messaging.unlock_reason,
      );
      if (!mounted || !identical(ref.read(authControllerProvider), actor)) {
        return;
      }
      if (changed) {
        ref.invalidate(chatLockEnabledProvider(widget.conversationId));
      }
    } catch (_) {
      if (mounted && identical(ref.read(authControllerProvider), actor)) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(t.messaging.lock_unavailable)));
      }
    } finally {
      if (mounted && identical(ref.read(authControllerProvider), actor)) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(chatDeviceLockProvider).supported) {
      return const SizedBox.shrink();
    }
    final enabled = ref.watch(chatLockEnabledProvider(widget.conversationId));
    return IconButton(
      tooltip: t.messaging.chat_lock,
      onPressed: _busy || enabled.isLoading || enabled.hasError
          ? null
          : () => _toggle(enabled.requireValue),
      icon: Icon(enabled.asData?.value == true ? Icons.lock : Icons.lock_open),
    );
  }
}
