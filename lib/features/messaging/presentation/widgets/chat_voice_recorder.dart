import 'chat_media_presentation.dart';
import '../../data/services/chat_voice_capture.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/platform/app_lifecycle_subscription.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/theme/app_spacing.dart';
import '../providers/chat_privacy_provider.dart';
import '../providers/chat_voice_provider.dart';
import 'chat_binary_player.dart';

/// The pointer listener survives replacement of the normal composer while held.
class ChatInlineVoiceComposer extends ConsumerStatefulWidget {
  const ChatInlineVoiceComposer({
    super.key,
    required this.conversationId,
    required this.builder,
  });
  final String conversationId;
  final Widget Function(Widget microphone) builder;
  @override
  ConsumerState<ChatInlineVoiceComposer> createState() =>
      _ChatInlineVoiceComposerState();
}

class _ChatInlineVoiceComposerState
    extends ConsumerState<ChatInlineVoiceComposer> {
  int? _pointer;
  Offset? _origin;
  AppLifecycleSubscription? _lifecycle;
  (String, String)? _scope;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleSubscription((status) {
      if (status != AppLifecycleState.resumed && _scope != null) {
        _pointer = null;
        unawaited(ref.read(chatVoiceProvider(_scope!).notifier).finish());
      }
    });
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final actor = ref.watch(authControllerProvider);
    if (!actor.isReady ||
        !actor.hasPermission(RolePermission.accessMessaging)) {
      _scope = null;
      _pointer = null;
      return widget.builder(const SizedBox.shrink());
    }
    final scope = (chatAuthorizationStorageOwner(actor), widget.conversationId);
    if (scope != _scope) {
      _pointer = null;
      _scope = scope;
    }
    final provider = chatVoiceProvider(scope);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final labels = t.messaging.media;
    final microphone = Tooltip(
      message: labels.hold_to_record,
      child: Semantics(
        button: true,
        label: labels.hold_to_record,
        onTap: () => controller.start(locked: true),
        child: FocusableActionDetector(
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          },
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                unawaited(controller.start(locked: true));
                return null;
              },
            ),
          },
          child: Listener(
            onPointerDown: (event) {
              if (state.phase != ChatVoicePhase.idle || _pointer != null) {
                return;
              }
              _pointer = event.pointer;
              _origin = event.position;
              unawaited(controller.start());
            },
            child: Container(
              key: const ValueKey('chat-composer-microphone'),
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              decoration: const BoxDecoration(
                color: AppColors.gold500,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.mic, color: AppColors.navy900),
            ),
          ),
        ),
      ),
    );
    final capturing = state.capturing;
    final busy =
        state.phase == ChatVoicePhase.stopping ||
        state.phase == ChatVoicePhase.sending;
    final seconds = state.duration.inSeconds;
    final clock =
        '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerMove: (event) {
        if (event.pointer != _pointer ||
            _origin == null ||
            !state.capturing ||
            state.locked) {
          return;
        }
        final delta = event.position - _origin!;
        if (delta.dx *
                (Directionality.of(context) == TextDirection.rtl ? -1 : 1) <=
            -80) {
          _pointer = null;
          unawaited(controller.cancel());
        } else if (delta.dy <= -64) {
          controller.lock();
        }
      },
      onPointerUp: (event) {
        if (event.pointer != _pointer) return;
        _pointer = null;
        final latest = ref.read(provider);
        if (latest.capturing && !latest.locked) {
          if (latest.phase == ChatVoicePhase.starting) {
            unawaited(controller.cancel());
          } else {
            unawaited(controller.finish());
          }
        }
      },
      onPointerCancel: (event) {
        if (event.pointer != _pointer) return;
        _pointer = null;
        if (!ref.read(provider).locked) unawaited(controller.cancel());
      },
      child: state.phase == ChatVoicePhase.idle
          ? widget.builder(microphone)
          : LayoutBuilder(
              builder: (context, c) {
                if (state.phase == ChatVoicePhase.starting) {
                  return Semantics(
                    liveRegion: true,
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: labels.cancel_recording,
                          onPressed: controller.cancel,
                          icon: const BackButtonIcon(),
                        ),
                        Expanded(
                          child: Text(
                            labels.requesting_permission,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                if (state.phase == ChatVoicePhase.error) {
                  final failure = switch (state.failure) {
                    ChatVoiceFailure.permissionDenied =>
                      labels.permission_denied,
                    ChatVoiceFailure.deviceUnavailable =>
                      labels.device_unavailable,
                    ChatVoiceFailure.noSignal => labels.no_signal,
                    ChatVoiceFailure.unsupported => labels.format_unsupported,
                    _ => labels.recording_failed,
                  };
                  return Semantics(
                    liveRegion: true,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(failure),
                        Wrap(
                          children: [
                            TextButton(
                              onPressed: controller.cancel,
                              child: Text(labels.discard),
                            ),
                            TextButton(
                              onPressed: () async {
                                await controller.cancel();
                                await controller.start(locked: true);
                              },
                              child: Text(t.shared.retry),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }
                final preview =
                    state.phase == ChatVoicePhase.preview ||
                    state.phase == ChatVoicePhase.sending;
                final status = state.phase == ChatVoicePhase.starting
                    ? labels.requesting_permission
                    : state.phase == ChatVoicePhase.paused
                    ? t.messaging.workspace.paused
                    : preview
                    ? labels.preview
                    : state.locked
                    ? labels.recording_locked
                    : labels.recording;
                final narrow =
                    c.maxWidth < 360 ||
                    MediaQuery.textScalerOf(context).scale(14) > 21;
                final discard = IconButton(
                  key: const ValueKey('chat-voice-cancel'),
                  tooltip: labels.discard,
                  onPressed: busy ? null : controller.cancel,
                  icon: const Icon(Icons.delete_outline),
                );
                final pause = IconButton(
                  key: const ValueKey('chat-voice-pause'),
                  tooltip: state.phase == ChatVoicePhase.paused
                      ? t.messaging.workspace.resume
                      : labels.pause,
                  onPressed: controller.pauseOrResume,
                  icon: Icon(
                    state.phase == ChatVoicePhase.paused
                        ? Icons.mic
                        : Icons.pause,
                  ),
                );
                final lock = IconButton(
                  key: const ValueKey('chat-voice-lock'),
                  tooltip: labels.lock_recording,
                  onPressed: controller.lock,
                  icon: const Icon(Icons.lock_outline),
                );
                final once = IconButton(
                  tooltip: t.messaging.workspace.view_once,
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(t.messaging.workspace.view_once),
                      content: Text(
                        '${t.shared.coming_soon}\n${t.messaging.workspace.privacy_unavailable}',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(t.shared.close),
                        ),
                      ],
                    ),
                  ),
                  icon: const Icon(Icons.looks_one_outlined),
                );
                final action = IconButton.filled(
                  key: ValueKey(
                    preview ? 'chat-voice-send' : 'chat-voice-stop',
                  ),
                  tooltip: preview ? t.academic.send_message : labels.stop,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.gold500,
                    foregroundColor: AppColors.navy900,
                  ),
                  onPressed: busy || state.phase == ChatVoicePhase.error
                      ? null
                      : preview
                      ? controller.send
                      : controller.finish,
                  icon: busy
                      ? const Icon(Icons.hourglass_top)
                      : Icon(preview ? Icons.send : Icons.stop),
                );
                final body = preview && state.bytes != null
                    ? ChatBinaryPlayer(
                        key: ValueKey(state.bytes),
                        bytes: state.bytes!,
                        mimeType: 'audio/wav',
                        owner: actor.user!.id,
                        compactAudio: true,
                        knownDuration: state.duration,
                        autoPlay: false,
                      )
                    : Row(
                        children: [
                          Tooltip(
                            message: state.locked
                                ? labels.recording_locked
                                : labels.swipe_guidance,
                            child: Icon(
                              state.locked ? Icons.lock : Icons.mic,
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SizedBox(
                              height: 28,
                              child: ChatWaveform(
                                levels: state.levels,
                                progress: 1,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            clock,
                            key: const ValueKey('chat-recording-duration'),
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            state.phase == ChatVoicePhase.paused
                                ? Icons.pause
                                : Icons.fiber_manual_record,
                            size: 10,
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ],
                      );
                final controls = [
                  discard,
                  if (!preview &&
                      (capturing || state.phase == ChatVoicePhase.paused))
                    pause,
                  if (capturing && !state.locked) lock,
                  if (preview) once,
                  action,
                ];
                return Semantics(
                  label: status,
                  liveRegion: true,
                  child: Column(
                    key: const ValueKey('chat-inline-recording'),
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (narrow) ...[
                        body,
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: controls,
                        ),
                      ] else
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 520),
                            child: Row(
                              key: const ValueKey(
                                'chat-recording-control-cluster',
                              ),
                              children: [
                                discard,
                                Expanded(child: body),
                                const SizedBox(width: AppSpacing.xs),
                                if (!preview &&
                                    (capturing ||
                                        state.phase == ChatVoicePhase.paused))
                                  pause,
                                if (capturing && !state.locked) lock,
                                once,
                                action,
                              ],
                            ),
                          ),
                        ),
                      if (state.phase == ChatVoicePhase.error || state.failed)
                        Text(
                          state.failed
                              ? t.shared.error
                              : labels.microphone_error,
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
