import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:uuid/uuid.dart';

class ChatReportDialog extends ConsumerStatefulWidget {
  const ChatReportDialog({super.key, required this.message});
  final MessageRecord message;
  @override
  ConsumerState<ChatReportDialog> createState() => _ChatReportDialogState();
}

class _ChatReportDialogState extends ConsumerState<ChatReportDialog> {
  final _notes = TextEditingController();
  final _operationId = const Uuid().v4();
  String? _reason;
  bool _sending = false;
  bool _failed = false;
  AuthenticatedUiScope? _ownerScope;

  bool _ownsScope(AuthenticatedUiScope scope) =>
      mounted &&
      _ownerScope == scope &&
      ref.read(authenticatedUiScopeProvider) == scope;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_reason == null || _sending) return;
    final actor = ref.read(authControllerProvider);
    final scope = ref.read(authenticatedUiScopeProvider);
    if (!actor.isReady ||
        !actor.hasPermission(RolePermission.accessMessaging) ||
        !_ownsScope(scope)) {
      return;
    }
    final dialogRoute = ModalRoute.of(context);
    final navigator = Navigator.of(context);
    setState(() {
      _sending = true;
      _failed = false;
    });
    try {
      await ref
          .read(conversationRepositoryProvider)
          .reportMessage(
            widget.message,
            reason: _reason!,
            notes: _notes.text.trim(),
            operationId: _operationId,
          );
      if (_ownsScope(scope) &&
          navigator.mounted &&
          dialogRoute != null &&
          dialogRoute.isActive) {
        if (dialogRoute.isCurrent) {
          navigator.pop(true);
        } else {
          navigator.removeRoute(dialogRoute, true);
        }
      }
    } catch (_) {
      if (_ownsScope(scope)) {
        setState(() => _failed = true);
      }
    } finally {
      if (_ownsScope(scope)) {
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final scope = ref.watch(authenticatedUiScopeProvider);
    _ownerScope ??= scope;
    if (_ownerScope != scope) {
      _notes.clear();
      _reason = null;
      return AlertDialog(
        content: Text(t.messaging.unavailable),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.shared.close),
          ),
        ],
      );
    }
    if (!auth.isReady || !auth.hasPermission(RolePermission.accessMessaging)) {
      return AlertDialog(content: Text(t.messaging.unavailable));
    }
    return AlertDialog(
      title: Text(t.messaging.report),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(t.messaging.report_privacy),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _reason,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: t.messaging.report_reason,
                ),
                items: [
                  for (final entry in {
                    'spam': t.messaging.reason_spam,
                    'harassment': t.messaging.reason_harassment,
                    'inappropriate': t.messaging.reason_inappropriate,
                    'privacy': t.messaging.reason_privacy,
                    'other': t.messaging.reason_other,
                  }.entries)
                    DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                ],
                onChanged: _sending
                    ? null
                    : (value) => setState(() => _reason = value),
              ),
              TextField(
                controller: _notes,
                enabled: !_sending,
                maxLength: 2000,
                minLines: 2,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: t.messaging.report_notes,
                ),
              ),
              if (_sending) const LinearProgressIndicator(),
              if (_failed) Text(t.messaging.action_failed),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.pop(context),
          child: Text(t.shared.cancel),
        ),
        FilledButton(
          onPressed: _sending || _reason == null ? null : _submit,
          child: Text(t.messaging.report),
        ),
      ],
    );
  }
}
