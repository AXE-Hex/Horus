import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/shared/presentation/widgets/animated_mesh_background.dart';

void main() {
  testWidgets('animated mesh remains static when reduced motion is enabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: const AnimatedMeshBackground(),
        ),
      ),
    );

    expect(find.byType(AnimatedMeshBackground), findsOneWidget);
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.takeException(), isNull);
  });
}
