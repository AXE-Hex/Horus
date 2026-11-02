import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/shared/layout/horus_app_shell.dart';
import 'package:horus/shared/widgets/horus_status_chip.dart';
import 'package:horus/shared/widgets/app_button.dart';
import 'package:horus/shared/widgets/horus_icon_button.dart';
import 'package:horus/core/theme/app_animations.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'horus_design_system_showcase.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('motion policy honors reduced animation preference', (
    tester,
  ) async {
    Duration? resolved;
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (context) {
              resolved = AppMotion.duration(context, AppDurations.hero);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(resolved, Duration.zero);
  });

  for (final width in [390.0, 800.0, 1200.0, 1600.0]) {
    testWidgets('test-only lab renders at width $width', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 900);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const HorusDesignSystemShowcase(dark: false));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(HorusAppShell), findsOneWidget);
      expect(find.text('Design system lab'), findsOneWidget);
      expect(find.byType(HorusStatusChip), findsNWidgets(5));
      expect(find.byType(AppButton), findsNWidgets(4));
      expect(find.byType(HorusIconButton), findsOneWidget);
      if (width < 600) {
        expect(find.byType(NavigationBar), findsOneWidget);
      } else if (width < 1024) {
        expect(find.byType(NavigationRail), findsOneWidget);
      } else {
        expect(
          find.bySemanticsLabel(t.ui.welcome.horus_university_egypt),
          findsOneWidget,
        );
      }
      if (width >= 1440) {
        expect(find.text('Context panel'), findsOneWidget);
      }

      await tester.pumpWidget(const HorusDesignSystemShowcase(dark: true));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(HorusAppShell), findsOneWidget);
      expect(find.text('Design system lab'), findsOneWidget);
    });
  }

  testWidgets('lab supports RTL composition', (tester) async {
    await tester.pumpWidget(
      const HorusDesignSystemShowcase(dark: false, rtl: true),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(HorusAppShell), findsOneWidget);
    expect(find.text('Design system lab'), findsOneWidget);
  });

  testWidgets('lab dialog and sheet use their shared presentation frames', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 900);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const HorusDesignSystemShowcase(dark: false));

    await tester.dragUntilVisible(
      find.text('Open dialog'),
      find.byType(ListView),
      const Offset(0, -500),
    );
    await tester.tap(find.text('Open dialog'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Short confirmation workflow.'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pump(const Duration(milliseconds: 350));

    await tester.dragUntilVisible(
      find.text('Open sheet'),
      find.byType(ListView),
      const Offset(0, -500),
    );
    await tester.tap(find.text('Open sheet'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Major contextual workflow content.'), findsOneWidget);
  });

  testWidgets('status chip exposes a semantic label in RTL', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: HorusStatusChip(
              label: 'متاح',
              kind: HorusStatusKind.available,
              semanticLabel: 'الحالة: متاح',
            ),
          ),
        ),
      ),
    );
    expect(find.text('متاح'), findsOneWidget);
    expect(tester.getSemantics(find.byType(HorusStatusChip)), isNotNull);
  });
}
