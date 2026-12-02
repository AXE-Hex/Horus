import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;
import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/platform/app_lifecycle_subscription.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/chat_presence.dart';
import '../../data/repositories/chat_presence_repository.dart';
import 'conversation_provider.dart';

final chatPresenceProvider =
    AsyncNotifierProvider<ChatPresenceController, ChatPresencePreferences?>(
      ChatPresenceController.new,
      retry: (_, _) => null,
    );

class ChatPresenceController extends AsyncNotifier<ChatPresencePreferences?> {
  int _generation = 0;
  DateTime _lastInteraction = DateTime.now();
  Timer? _timer;
  bool _sending = false;
  bool _offlinePending = false;
  int _failures = 0;
  final String _connection = const Uuid().v4();
  String? _presenceOwner;
  ChatPresencePreferences? _lastPreferences;
  AuthState? _actor;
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
  Future<ChatPresencePreferences?> build() async {
    final actor = ref.watch(authControllerProvider);
    final generation = ++_generation;
    _actor = actor;
    _timer?.cancel();
    _sending = false;
    _offlinePending = false;
    _failures = 0;
    if (actor.user == null) {
      _presenceOwner = null;
      _lastPreferences = null;
    }
    ref.onDispose(() => _timer?.cancel());
    if (!actor.isReady ||
        !actor.hasPermission(RolePermission.accessMessaging)) {
      return null;
    }
    final repository = ref.watch(chatPresenceRepositoryProvider);
    final preferences = await repository.preferences().timeout(
      const Duration(seconds: 10),
    );
    if (!_current(generation, actor) || preferences == null) return null;
    _lastPreferences = preferences;
    if (_presenceOwner != actor.user!.id) _lastInteraction = DateTime.now();
    _presenceOwner = actor.user!.id;
    final lifecycle = AppLifecycleSubscription((next) {
      if (!_current(generation, actor)) return;
      _timer?.cancel();
      if (next == AppLifecycleState.resumed) {
        _lastInteraction = DateTime.now();
        _failures = 0;
        unawaited(_heartbeat(generation, actor));
      } else {
        unawaited(_heartbeat(generation, actor, offline: true));
      }
    });
    ref.onDispose(lifecycle.dispose);
    _timer = Timer(
      Duration.zero,
      () => unawaited(_heartbeat(generation, actor)),
    );
    return preferences;
  }

  void touch() {
    if (DateTime.now().difference(_lastInteraction) >
            const Duration(minutes: 5) &&
        _actor != null) {
      _lastInteraction = DateTime.now();
      _failures = 0;
      _timer?.cancel();
      unawaited(_heartbeat(_generation, _actor!));
    } else {
      _lastInteraction = DateTime.now();
    }
  }

  Future<void> _heartbeat(
    int generation,
    AuthState actor, {
    bool offline = false,
  }) async {
    if (!_current(generation, actor)) return;
    if (_sending) {
      if (offline) _offlinePending = true;
      return;
    }
    _sending = true;
    try {
      final activity = offline || !_foreground
          ? 'offline'
          : DateTime.now().difference(_lastInteraction) >=
                const Duration(minutes: 5)
          ? 'away'
          : 'online';
      await ref
          .read(chatPresenceRepositoryProvider)
          .heartbeat(actor.user!.id, _connection, activity)
          .timeout(const Duration(seconds: 10));
      if (!_current(generation, actor)) return;
      _failures = 0;
      final preferences = await ref
          .read(chatPresenceRepositoryProvider)
          .preferences()
          .timeout(const Duration(seconds: 10));
      if (!_current(generation, actor)) return;
      if (preferences != _lastPreferences || state.hasError) {
        _lastPreferences = preferences;
        state = AsyncData(preferences);
      }
    } catch (error, stack) {
      if (!_current(generation, actor)) return;
      _failures = error is PostgrestException && error.code == '42501'
          ? 5
          : _failures + 1;
      if (_failures >= 5) state = AsyncError(error, stack);
    } finally {
      if (_current(generation, actor)) {
        _sending = false;
        if (_offlinePending) {
          _offlinePending = false;
          unawaited(_heartbeat(generation, actor, offline: true));
        } else if (_foreground && _failures < 5) {
          final seconds = _failures == 0
              ? 20
              : (2 << (_failures - 1)).clamp(2, 30);
          _timer?.cancel();
          _timer = Timer(
            Duration(seconds: seconds),
            () => unawaited(_heartbeat(generation, actor)),
          );
        }
      }
    }
  }

  Future<void> save(ChatPresencePreferences preferences) async {
    final actor = ref.read(authControllerProvider);
    final generation = _generation;
    if (!_current(generation, actor)) {
      throw StateError('Presence identity changed');
    }
    final saved = await ref
        .read(chatPresenceRepositoryProvider)
        .save(actor.user!.id, preferences);
    if (!_current(generation, actor)) {
      throw StateError('Presence identity changed');
    }
    _lastPreferences = saved;
    state = AsyncData(saved);
  }
}

final chatPresenceSnapshotsProvider =
    StreamProvider.autoDispose<Map<String, ChatPresence>>((ref) {
      final actor = ref.watch(authControllerProvider);
      final preferences = ref.watch(chatPresenceProvider);
      final conversations = ref.watch(conversationsProvider).asData?.value;
      if (!actor.isReady ||
          preferences.asData?.value == null ||
          conversations == null) {
        return Stream.value(const {});
      }
      final ids = {
        for (final conversation in conversations)
          for (final member in conversation.members) member.userId,
      }.take(100).toList()..sort();
      final repository = ref.watch(chatPresenceRepositoryProvider);
      final changes = StreamController<Map<String, ChatPresence>>();
      Timer? timer;
      bool disposed = false;
      int failures = 0;
      Future<void> refresh() async {
        if (disposed || !identical(ref.read(authControllerProvider), actor)) {
          return;
        }
        try {
          final peers = await repository
              .peers(ids)
              .timeout(const Duration(seconds: 10));
          if (disposed) return;
          failures = 0;
          changes.add(peers);
        } catch (error, stack) {
          if (disposed) return;
          failures++;
          changes.addError(error, stack);
        }
        if (!disposed && failures < 5) {
          timer = Timer(
            Duration(
              seconds: failures == 0 ? 20 : (2 << (failures - 1)).clamp(2, 30),
            ),
            refresh,
          );
        }
      }

      timer = Timer(Duration.zero, refresh);
      ref.onDispose(() {
        disposed = true;
        timer?.cancel();
        unawaited(changes.close());
      });
      return changes.stream;
    }, retry: (_, _) => null);

final chatPeerPresenceProvider = FutureProvider.autoDispose
    .family<ChatPresence?, String>((ref, peerId) async {
      final actor = ref.watch(authControllerProvider);
      if (!actor.isReady ||
          ref.watch(chatPresenceProvider).asData?.value == null) {
        return null;
      }
      final available = ref.watch(chatPresenceSnapshotsProvider).asData?.value;
      if (available?.containsKey(peerId) == true) return available![peerId];
      final peers = await ref.watch(chatPresenceRepositoryProvider).peers([
        peerId,
      ]);
      if (!ref.mounted || !identical(ref.read(authControllerProvider), actor)) {
        return null;
      }
      final timer = Timer(const Duration(seconds: 20), () {
        if (ref.mounted) ref.invalidateSelf();
      });
      ref.onDispose(timer.cancel);
      return peers[peerId];
    }, retry: (_, _) => null);
