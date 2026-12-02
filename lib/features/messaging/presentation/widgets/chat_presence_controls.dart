import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:intl/intl.dart';
import '../../data/models/chat_presence.dart';
import '../providers/chat_presence_provider.dart';

class ChatPresenceLabel extends ConsumerWidget {
  const ChatPresenceLabel({super.key, required this.userId});
  final String userId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(chatPeerPresenceProvider(userId)).asData?.value;
    if (status == null) return const SizedBox.shrink();
    final labels = t.messaging.presence;
    final self = ref.watch(authControllerProvider).user?.id == userId;
    if (self &&
        ref.watch(chatPresenceProvider).asData?.value?.invisible == true) {
      return Text(
        labels.invisible,
        style: Theme.of(context).textTheme.labelSmall,
      );
    }
    final (label, icon) = switch (status.availability) {
      ChatAvailability.online => (labels.online, Icons.circle),
      ChatAvailability.away => (labels.away, Icons.bedtime_outlined),
      ChatAvailability.dnd => (labels.dnd, Icons.do_not_disturb_on_outlined),
      ChatAvailability.offline => (labels.offline, Icons.circle_outlined),
    };
    final text = status.lastSeen == null
        ? label
        : labels.last_seen(
            time: DateFormat.yMMMd(
              Localizations.localeOf(context).toString(),
            ).add_jm().format(status.lastSeen!.toLocal()),
          );
    return Semantics(
      label: text,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 12,
              color: status.availability == ChatAvailability.offline
                  ? Theme.of(context).colorScheme.onSurfaceVariant
                  : Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChatPresenceSettingsButton extends ConsumerWidget {
  const ChatPresenceSettingsButton({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actor = ref.watch(authControllerProvider);
    final preferences = ref.watch(chatPresenceProvider);
    if (preferences.asData?.value == null && !preferences.hasError) {
      return const SizedBox.shrink();
    }
    return IconButton(
      tooltip: t.messaging.presence.settings,
      icon: Icon(
        preferences.asData?.value?.invisible == true
            ? Icons.visibility_off_outlined
            : Icons.manage_accounts_outlined,
      ),
      onPressed: () async {
        if (!actor.isReady ||
            !identical(ref.read(authControllerProvider), actor)) {
          return;
        }
        if (preferences.hasError) {
          ref.invalidate(chatPresenceProvider);
          return;
        }
        await showDialog<void>(
          context: context,
          builder: (_) => _PresenceSettings(
            actor: actor,
            preferences: preferences.requireValue!,
          ),
        );
      },
    );
  }
}

class _PresenceSettings extends ConsumerStatefulWidget {
  const _PresenceSettings({required this.actor, required this.preferences});
  final AuthState actor;
  final ChatPresencePreferences preferences;
  @override
  ConsumerState<_PresenceSettings> createState() => _PresenceSettingsState();
}

class _PresenceSettingsState extends ConsumerState<_PresenceSettings> {
  late bool _online = widget.preferences.showOnline;
  late bool _lastSeen = widget.preferences.showLastSeen;
  late bool _invisible = widget.preferences.invisible;
  late bool _dnd =
      widget.preferences.dndEnabled &&
      (widget.preferences.dndUntil == null ||
          widget.preferences.dndUntil!.isAfter(DateTime.now()));
  late String? _start = widget.preferences.dndStart;
  late String? _end = widget.preferences.dndEnd;
  late final _zone = TextEditingController(text: widget.preferences.dndZone);
  int _duration = 60;
  bool _dndChanged = false;
  bool _busy = false;
  bool _failed = false;
  @override
  void dispose() {
    _zone.dispose();
    super.dispose();
  }

  Future<void> _time(bool start) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (!mounted || picked == null) return;
    final formatted =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}:00';
    setState(() {
      if (start) {
        _start = formatted;
      } else {
        _end = formatted;
      }
    });
  }

  Future<void> _save() async {
    if (!identical(ref.read(authControllerProvider), widget.actor)) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await ref
          .read(chatPresenceProvider.notifier)
          .save(
            ChatPresencePreferences(
              showOnline: _online,
              showLastSeen: _lastSeen,
              invisible: _invisible,
              dndEnabled: _dnd,
              dndUntil: _dnd
                  ? (_dndChanged
                        ? DateTime.now().toUtc().add(
                            Duration(minutes: _duration),
                          )
                        : widget.preferences.dndUntil)
                  : null,
              dndStart: _start,
              dndEnd: _end,
              dndZone: _zone.text.trim(),
            ),
          );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = t.messaging.presence;
    if (!identical(ref.watch(authControllerProvider), widget.actor)) {
      return AlertDialog(
        content: Text(t.shared.loading),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.shared.close),
          ),
        ],
      );
    }
    return AlertDialog(
      title: Text(labels.settings),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(labels.show_online),
                value: _online,
                onChanged: _busy ? null : (v) => setState(() => _online = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(labels.show_last_seen),
                value: _lastSeen,
                onChanged: _busy ? null : (v) => setState(() => _lastSeen = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(labels.invisible),
                subtitle: Text(labels.invisible_help),
                value: _invisible,
                onChanged: _busy ? null : (v) => setState(() => _invisible = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(labels.dnd),
                subtitle: Text(labels.dnd_help),
                value: _dnd,
                onChanged: _busy
                    ? null
                    : (v) => setState(() {
                        _dnd = v;
                        _dndChanged = true;
                        if (!v) {
                          _start = null;
                          _end = null;
                        }
                      }),
              ),
              if (_dnd)
                DropdownButtonFormField<int>(
                  initialValue: _duration,
                  decoration: InputDecoration(labelText: labels.duration),
                  items: [
                    for (final minutes in [15, 60, 480, 1440])
                      DropdownMenuItem(
                        value: minutes,
                        child: Text(labels.minutes(count: minutes)),
                      ),
                  ],
                  onChanged: _busy
                      ? null
                      : (v) => setState(() {
                          _duration = v!;
                          _dndChanged = true;
                        }),
                ),
              const SizedBox(height: 12),
              Text(labels.schedule),
              Wrap(
                spacing: AppSpacing.itemSpacing,
                children: [
                  TextButton(
                    onPressed: _busy ? null : () => _time(true),
                    child: Text(_start ?? labels.start),
                  ),
                  TextButton(
                    onPressed: _busy ? null : () => _time(false),
                    child: Text(_end ?? labels.end),
                  ),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            _start = null;
                            _end = null;
                          }),
                    child: Text(labels.clear_schedule),
                  ),
                ],
              ),
              TextField(
                controller: _zone,
                enabled: !_busy,
                decoration: InputDecoration(labelText: labels.timezone),
              ),
              if (_failed)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    t.shared.error,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text(t.shared.cancel),
        ),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: Text(t.shared.save),
        ),
      ],
    );
  }
}

/// Direct control of the existing private preference; DND is preserved separately.
class ChatInvisibleToggle extends ConsumerStatefulWidget {
  const ChatInvisibleToggle({super.key});
  @override
  ConsumerState<ChatInvisibleToggle> createState() =>
      _ChatInvisibleToggleState();
}

class _ChatInvisibleToggleState extends ConsumerState<ChatInvisibleToggle> {
  bool _busy = false;
  bool _failed = false;
  @override
  Widget build(BuildContext context) {
    final preferences = ref.watch(chatPresenceProvider).asData?.value;
    if (preferences == null) return const SizedBox.shrink();
    return Semantics(
      toggled: preferences.invisible,
      child: IconButton(
        key: const ValueKey('chat-invisible-toggle'),
        tooltip: _failed ? t.shared.retry : t.messaging.presence.invisible,
        onPressed: _busy
            ? null
            : () async {
                setState(() {
                  _busy = true;
                  _failed = false;
                });
                try {
                  await ref
                      .read(chatPresenceProvider.notifier)
                      .save(
                        ChatPresencePreferences(
                          showOnline: preferences.showOnline,
                          showLastSeen: preferences.showLastSeen,
                          invisible: !preferences.invisible,
                          dndEnabled: preferences.dndEnabled,
                          dndUntil: preferences.dndUntil,
                          dndStart: preferences.dndStart,
                          dndEnd: preferences.dndEnd,
                          dndZone: preferences.dndZone,
                        ),
                      );
                } catch (_) {
                  if (mounted) setState(() => _failed = true);
                } finally {
                  if (mounted) setState(() => _busy = false);
                }
              },
        icon: Icon(
          _failed
              ? Icons.refresh
              : preferences.invisible
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
        ),
      ),
    );
  }
}
