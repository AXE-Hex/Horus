import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import '../../flutter_test_config.dart' as parent;
import 'support/chat_platform_fixture.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(installChatPlatformFixture);
  await parent.testExecutable(testMain);
}
