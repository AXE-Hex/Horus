import 'dart:io';

import 'package:horus/shared/utils/video_playback_environment.dart';
import 'package:video_player/video_player.dart';

VideoPlayerController chatVideoController(String path) {
  ensureVideoPlaybackEnvironment();
  return VideoPlayerController.file(File(path));
}
