import 'dart:io';

import 'package:video_player_media_kit/video_player_media_kit.dart';

bool _configured = false;

void ensureVideoPlaybackEnvironment() {
  if (!Platform.isLinux || _configured) return;
  try {
    VideoPlayerMediaKit.ensureInitialized(linux: true);
    _configured = true;
  } catch (_) {
    throw UnsupportedError('Linux media runtime is unavailable');
  }
}
