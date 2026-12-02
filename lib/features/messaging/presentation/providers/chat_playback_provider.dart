import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';

/// Coordinates only mounted players; never retains media bytes or public URLs.
class ChatPlaybackSession {
  final _players = <Object, Future<void> Function()>{};
  int _generation = 0;
  Future<bool> activate(Object key, Future<void> Function() pause) async {
    final generation = ++_generation;
    _players[key] = pause;
    for (final entry in List.of(_players.entries)) {
      if (entry.key != key) await entry.value();
    }
    return generation == _generation;
  }

  Future<void> pauseAll() async {
    _generation++;
    for (final pause in List.of(_players.values)) {
      await pause();
    }
  }

  void forget(Object key) => _players.remove(key);
  void stop() {
    _generation++;
    for (final pause in List.of(_players.values)) {
      unawaited(pause());
    }
    _players.clear();
  }
}

final chatPlaybackSessionProvider = Provider.autoDispose<ChatPlaybackSession>((
  ref,
) {
  ref.watch(authControllerProvider);
  final session = ChatPlaybackSession();
  ref.onDispose(session.stop);
  return session;
});
