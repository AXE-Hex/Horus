import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';

void main() {
  // UX-01-OBS-001: recovery actions must remain reachable in short viewports.
  for (final empty in [false, true]) {
    for (final size in [
      const Size(320, 240),
      const Size(768, 600),
      const Size(1440, 900),
    ]) {
      for (final direction in TextDirection.values) {
        for (final brightness in Brightness.values) {
          testWidgets(
            '${empty ? 'empty' : 'error'} recovery at $size $direction $brightness with large text',
            (tester) async {
              tester.view.physicalSize = size;
              tester.view.devicePixelRatio = 1;
              addTearDown(tester.view.resetPhysicalSize);
              addTearDown(tester.view.resetDevicePixelRatio);
              var calls = 0;
              const message =
                  'Recovery details remain readable when space is limited and text is enlarged.';
              await tester.pumpWidget(
                MaterialApp(
                  theme: ThemeData(brightness: brightness),
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: const TextScaler.linear(2)),
                    child: Directionality(
                      textDirection: direction,
                      child: child!,
                    ),
                  ),
                  home: Scaffold(
                    body: empty
                        ? HorusEmptyState(
                            icon: Icons.inbox_outlined,
                            title: 'Nothing here yet',
                            subtitle: message,
                            action: OutlinedButton(
                              onPressed: () => calls++,
                              child: const Text('Try again'),
                            ),
                          )
                        : HorusErrorState(
                            message: message,
                            onRetry: () => calls++,
                          ),
                  ),
                ),
              );
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
              expect(find.text(message), findsOneWidget);
              final action = find.byType(OutlinedButton);
              await tester.ensureVisible(action);
              await tester.pumpAndSettle();
              await tester.tap(action);
              expect(calls, 1);
              expect(tester.takeException(), isNull);
            },
          );
        }
      }
    }
  }
}
