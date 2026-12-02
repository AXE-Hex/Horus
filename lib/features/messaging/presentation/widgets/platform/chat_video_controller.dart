import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import 'chat_video_controller_io.dart'
    if (dart.library.js_interop) 'chat_video_controller_web.dart'
    as platform;

export 'chat_video_controller_io.dart'
    if (dart.library.js_interop) 'chat_video_controller_web.dart';

final chatVideoControllerFactoryProvider =
    Provider<VideoPlayerController Function(String)>(
      (ref) => platform.chatVideoController,
    );
