import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() => integrationDriver(
  onScreenshot: (name, bytes, [arguments]) async {
    if (!RegExp(r'^[a-z0-9_-]+$').hasMatch(name)) return false;
    final directory = Directory(Platform.environment['HORUS_SCREENSHOT_DIR']!);
    await directory.create(recursive: true);
    await File('${directory.path}/$name.png').writeAsBytes(bytes, flush: true);
    return true;
  },
);
