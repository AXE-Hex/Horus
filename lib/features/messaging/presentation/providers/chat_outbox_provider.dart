import 'package:horus/features/messaging/domain/chat_message_limits.dart';
import 'package:file_selector/file_selector.dart';
import '../../data/models/chat_attachment.dart';
import '../../data/repositories/chat_media_repository.dart';
import 'package:horus/core/platform/app_lifecycle_subscription.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart'
    show PostgrestException, FunctionException;
import 'package:uuid/uuid.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/config/env_config.dart';
import '../../data/models/chat_pending_message.dart';
import '../../data/repositories/conversation_repository.dart';
import '../../data/services/chat_outbox_store.dart';
import 'chat_privacy_provider.dart';
import 'conversation_provider.dart';

enum ChatOutboxPhase { uploading, sending }

class ChatOutboxState {
  const ChatOutboxState({
    required this.supported,
    this.entries = const [],
    this.sendingOperation,
    this.phase = ChatOutboxPhase.sending,
    this.uploadProgress = 0,
  });
  final bool supported;
  final List<ChatPendingMessage> entries;
  final String? sendingOperation;
  final ChatOutboxPhase phase;
  final double uploadProgress;
  ChatOutboxState copyWith({
    bool? supported,
    List<ChatPendingMessage>? entries,
    String? sendingOperation,
    bool clearSending = false,
    ChatOutboxPhase? phase,
    double? uploadProgress,
  }) => ChatOutboxState(
    supported: supported ?? this.supported,
    phase: phase ?? this.phase,
    uploadProgress: uploadProgress ?? this.uploadProgress,
    entries: entries ?? this.entries,
    sendingOperation: clearSending
        ? null
        : sendingOperation ?? this.sendingOperation,
  );
}

final chatOutboxProvider =
    AsyncNotifierProvider<ChatOutboxController, ChatOutboxState>(
      ChatOutboxController.new,
      retry: (_, _) => null,
    );

final chatOutboxRetryTimerProvider =
    Provider<Timer Function(Duration, void Function())>((ref) => Timer.new);

/// Durable explicit send intent only; no draft is ever promoted automatically.
class ChatOutboxController extends AsyncNotifier<ChatOutboxState> {
  static const maxPending = 100;
  static const maxAttempts = 5;
  int _generation = 0;
  bool _flushing = false;
  Timer? _retryTimer;
  Completer<void>? _uploadAbort;
  Future<void> _mutations = Future.value();

  String _scope(AuthState actor) =>
      '${base64Url.encode(utf8.encode(EnvConfig.supabaseUrl))}.${chatAuthorizationStorageOwner(actor)}';
  bool _current(int generation, AuthState actor) =>
      ref.mounted &&
      generation == _generation &&
      identical(ref.read(authControllerProvider), actor) &&
      actor.isReady &&
      actor.hasPermission(RolePermission.accessMessaging);
  bool get _foreground =>
      WidgetsBinding.instance.lifecycleState == null ||
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

  @override
  Future<ChatOutboxState> build() async {
    final actor = ref.watch(authControllerProvider);
    _cancelUploadRequest();
    final generation = ++_generation;
    _flushing = false;
    _retryTimer?.cancel();
    ref.onDispose(() {
      _retryTimer?.cancel();
      _cancelUploadRequest();
    });
    if (!actor.isReady ||
        !actor.hasPermission(RolePermission.accessMessaging)) {
      return const ChatOutboxState(supported: false);
    }
    final repository = ref.watch(conversationRepositoryProvider);
    if (!await repository.supportsOutbox() || !_current(generation, actor)) {
      return const ChatOutboxState(supported: false);
    }
    final lifecycle = AppLifecycleSubscription((next) {
      if (!_current(generation, actor)) return;
      _retryTimer?.cancel();
      if (next == AppLifecycleState.resumed) {
        _retryTimer = Timer(Duration.zero, () {
          if (_current(generation, actor)) unawaited(flush());
        });
      }
    });
    ref.onDispose(lifecycle.dispose);
    final entries = await ref
        .watch(chatOutboxStoreProvider)
        .read(_scope(actor), actor.user!.id);
    if (_current(generation, actor)) {
      _retryTimer = Timer(Duration.zero, () => unawaited(flush()));
    }
    return ChatOutboxState(supported: true, entries: entries);
  }

  void _cancelUploadRequest() {
    final active = _uploadAbort;
    if (active != null && !active.isCompleted) active.complete();
    _uploadAbort = null;
  }

  void cancelUpload(ChatPendingMessage expected) {
    final actor = ref.read(authControllerProvider);
    _requireCurrent(_generation, actor);
    final current = state.requireValue;
    if (expected.senderId != actor.user?.id ||
        current.sendingOperation != expected.operationId ||
        current.phase != ChatOutboxPhase.uploading) {
      throw StateError('No cancellable upload');
    }
    _cancelUploadRequest();
  }

  Future<T> _serialize<T>(Future<T> Function() operation) {
    final result = _mutations.then((_) => operation());
    _mutations = result.then<void>(
      (_) {},
      onError: (Object error, StackTrace stack) {},
    );
    return result;
  }

  Future<void> _commit(
    List<ChatPendingMessage> entries,
    int generation,
    AuthState actor,
  ) async {
    await ref.read(chatOutboxStoreProvider).write(_scope(actor), entries);
    if (_current(generation, actor)) {
      if (entries.isEmpty) _retryTimer?.cancel();
      state = AsyncData(
        state.requireValue.copyWith(entries: List.unmodifiable(entries)),
      );
    }
  }

  void _requireCurrent(int generation, AuthState actor) {
    if (!_current(generation, actor)) {
      throw StateError('Outbox identity changed');
    }
  }

  Future<void> enqueue({
    required String conversationId,
    required String content,
    String? replyToId,
    List<ChatPendingAttachment> attachments = const [],
  }) async {
    final actor = ref.read(authControllerProvider);
    final generation = _generation;
    final text = content.trim();
    _requireCurrent(generation, actor);
    if (text.isEmpty || text.length > ChatMessageLimits.textCharacters) {
      throw ArgumentError('Invalid queued content');
    }
    if (attachments.length > ChatMessageLimits.attachmentsPerMessage ||
        attachments.map((a) => a.id).toSet().length != attachments.length) {
      throw ArgumentError('Invalid attachment selection');
    }
    if (attachments.isNotEmpty &&
        !await ref.read(chatMediaRepositoryProvider).supported()) {
      throw StateError('Media server unavailable');
    }
    final entry = ChatPendingMessage(
      operationId: const Uuid().v4(),
      senderId: actor.user!.id,
      conversationId: conversationId,
      content: text,
      queuedAt: DateTime.now().toUtc(),
      replyToId: replyToId,
      attachments: List.unmodifiable(attachments),
    );
    await _serialize(() async {
      _requireCurrent(generation, actor);
      final current = state.requireValue;
      if (!current.supported) throw StateError('Server outbox unavailable');
      if (current.entries.length >= maxPending) {
        throw StateError('Outbox capacity reached');
      }
      await _commit([...current.entries, entry], generation, actor);
    });
    if (_current(generation, actor)) unawaited(flush());
  }

  Future<void> retry(ChatPendingMessage expected) async {
    final operationId = expected.operationId;
    final actor = ref.read(authControllerProvider);
    if (actor.user?.id != expected.senderId) {
      throw StateError('Pending item identity changed');
    }
    final generation = _generation;
    _requireCurrent(generation, actor);
    if (!await ref.read(conversationRepositoryProvider).supportsOutbox()) {
      throw StateError('Server outbox unavailable');
    }
    await _serialize(() async {
      _requireCurrent(generation, actor);
      final current = state.requireValue;
      if (!current.entries.any(
        (entry) =>
            entry.operationId == operationId &&
            entry.senderId == actor.user!.id,
      )) {
        throw StateError('Pending item unavailable');
      }
      await _commit(
        [
          for (final entry in current.entries)
            entry.operationId == operationId
                ? entry.withAttempt(attempts: 0)
                : entry,
        ],
        generation,
        actor,
      );
      if (_current(generation, actor)) {
        state = AsyncData(state.requireValue.copyWith(supported: true));
      }
    });
    if (_current(generation, actor)) unawaited(flush());
  }

  Future<void> reselectSource(
    ChatPendingMessage expected,
    ChatPendingAttachment attachment,
    XFile file,
  ) async {
    final actor = ref.read(authControllerProvider);
    final generation = _generation;
    _requireCurrent(generation, actor);
    if (expected.senderId != actor.user?.id) {
      throw StateError('Pending source identity changed');
    }
    final selected = await ref
        .read(chatMediaRepositoryProvider)
        .reselect(actor.user!.id, attachment, file);
    await _serialize(() async {
      _requireCurrent(generation, actor);
      await _commit(
        [
          for (final entry in state.requireValue.entries)
            entry.operationId == expected.operationId
                ? entry.withAttempt(
                    attempts: entry.attempts,
                    needsRetry: entry.needsRetry,
                    attachments: [
                      for (final asset in entry.attachments)
                        asset.id == selected.id ? selected : asset,
                    ],
                  )
                : entry,
        ],
        generation,
        actor,
      );
    });
  }

  Future<void> removeLocal(ChatPendingMessage expected) async {
    final operationId = expected.operationId;
    final actor = ref.read(authControllerProvider);
    if (actor.user?.id != expected.senderId) {
      throw StateError('Pending item identity changed');
    }
    final generation = _generation;
    List<ChatPendingAttachment> removed = const [];
    await _serialize(() async {
      _requireCurrent(generation, actor);
      final current = state.requireValue;
      if (current.sendingOperation == operationId) {
        throw StateError('Send currently in flight');
      }
      removed = current.entries
          .where((entry) => entry.operationId == operationId)
          .expand((entry) => entry.attachments)
          .toList();
      await _commit(
        current.entries
            .where((entry) => entry.operationId != operationId)
            .toList(),
        generation,
        actor,
      );
    });
    await ref
        .read(chatMediaRepositoryProvider)
        .releaseSources(actor.user!.id, removed);
  }

  bool _transient(Object error) =>
      error is! http.RequestAbortedException &&
      (error is http.ClientException ||
          error is TimeoutException ||
          (error is PostgrestException &&
              const {
                'PGRST000',
                'PGRST001',
                'PGRST002',
                '57014',
                '53300',
                '57P01',
                'XX000',
              }.contains(error.code)) ||
          (error is FunctionException &&
              const {408, 429, 500, 502, 503, 504}.contains(error.status)));

  Future<void> flush() async {
    final actor = ref.read(authControllerProvider);
    final generation = _generation;
    final current = state.asData?.value;
    if (_flushing ||
        !_foreground ||
        !_current(generation, actor) ||
        current?.supported != true) {
      return;
    }
    _flushing = true;
    try {
      while (_foreground && _current(generation, actor)) {
        final pending = state.requireValue.entries
            .where((entry) => !entry.needsRetry)
            .firstOrNull;
        if (pending == null) break;
        state = AsyncData(
          state.requireValue.copyWith(
            sendingOperation: pending.operationId,
            phase: pending.attachments.isEmpty
                ? ChatOutboxPhase.sending
                : ChatOutboxPhase.uploading,
            uploadProgress: 0,
          ),
        );
        var attempted = pending.withAttempt(attempts: pending.attempts + 1);
        try {
          await _serialize(() async {
            _requireCurrent(generation, actor);
            await _commit(
              [
                for (final entry in state.requireValue.entries)
                  entry.operationId == pending.operationId ? attempted : entry,
              ],
              generation,
              actor,
            );
          });
          if (!_current(generation, actor) || !_foreground) break;
          if (attempted.attachments.isNotEmpty) {
            final cancellation = Completer<void>();
            _uploadAbort = cancellation;
            for (final (index, attachment) in attempted.attachments.indexed) {
              await ref
                  .read(chatMediaRepositoryProvider)
                  .upload(
                    owner: actor.user!.id,
                    conversationId: pending.conversationId,
                    attachment: attachment,
                    abort: cancellation.future,
                    onCheckpoint: (checkpoint) => _serialize(() async {
                      _requireCurrent(generation, actor);
                      await _commit(
                        [
                          for (final entry in state.requireValue.entries)
                            entry.operationId == pending.operationId
                                ? entry.withAttempt(
                                    attempts: entry.attempts,
                                    needsRetry: entry.needsRetry,
                                    attachments: [
                                      for (final asset in entry.attachments)
                                        asset.id == checkpoint.id
                                            ? checkpoint
                                            : asset,
                                    ],
                                  )
                                : entry,
                        ],
                        generation,
                        actor,
                      );
                    }),
                    onProgress: (progress) {
                      if (_current(generation, actor)) {
                        state = AsyncData(
                          state.requireValue.copyWith(
                            uploadProgress:
                                (index + progress) /
                                attempted.attachments.length,
                          ),
                        );
                      }
                    },
                  );
            }
            _requireCurrent(generation, actor);
            if (cancellation.isCompleted) throw http.RequestAbortedException();
            attempted = state.requireValue.entries.firstWhere(
              (entry) => entry.operationId == pending.operationId,
            );
            state = AsyncData(
              state.requireValue.copyWith(phase: ChatOutboxPhase.sending),
            );
            _uploadAbort = null;
          }
          await ref
              .read(conversationRepositoryProvider)
              .sendQueuedMessage(attempted)
              .timeout(const Duration(seconds: 20));
          if (!_current(generation, actor)) break;
          await _serialize(() async {
            _requireCurrent(generation, actor);
            await _commit(
              state.requireValue.entries
                  .where((entry) => entry.operationId != pending.operationId)
                  .toList(),
              generation,
              actor,
            );
          });
          if (!_current(generation, actor)) break;
          ref.invalidate(messagesProvider(pending.conversationId));
          ref.invalidate(conversationsProvider);
        } catch (error) {
          if (!_current(generation, actor)) break;
          final retryable =
              _transient(error) && attempted.attempts < maxAttempts;
          await _serialize(() async {
            _requireCurrent(generation, actor);
            await _commit(
              [
                for (final entry in state.requireValue.entries)
                  entry.operationId == pending.operationId
                      ? entry.withAttempt(
                          attempts: attempted.attempts,
                          needsRetry: !retryable,
                        )
                      : entry,
              ],
              generation,
              actor,
            );
          });
          if (!_current(generation, actor)) break;
          // Retain terminal failures for explicit retry without starving other
          // authorized sends already queued behind the failed intent.
          if (!retryable) continue;
          if (_foreground) {
            final delay = (2 << (attempted.attempts - 1)).clamp(2, 30);
            _retryTimer?.cancel();
            _retryTimer = ref.read(chatOutboxRetryTimerProvider)(
              Duration(seconds: delay),
              () {
                if (_current(generation, actor)) unawaited(flush());
              },
            );
          }
          break;
        } finally {
          if (_current(generation, actor) && state.hasValue) {
            state = AsyncData(state.requireValue.copyWith(clearSending: true));
          }
        }
      }
    } catch (error, stack) {
      if (_current(generation, actor)) state = AsyncError(error, stack);
    } finally {
      if (generation == _generation) _flushing = false;
    }
  }
}
