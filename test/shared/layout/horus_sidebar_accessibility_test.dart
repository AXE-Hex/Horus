import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/shared/layout/horus_destination.dart';
import 'package:horus/shared/layout/horus_sidebar.dart';

const _destinations = [
  HorusDestination(
    route: '/feed',
    label: 'Home',
    semanticLabel: 'Home workspace',
    icon: Icons.home,
  ),
  HorusDestination(
    route: '/conversations',
    label: 'Messages',
    semanticLabel: 'Messages workspace',
    icon: Icons.forum,
  ),
];

Future<void> _pumpSidebar(
  WidgetTester tester, {
  required TextDirection direction,
  Brightness brightness = Brightness.light,
  ValueChanged<int>? onSelected,
}) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
  var selected = 0;
  await tester.pumpWidget(
    MaterialApp(
      theme: brightness == Brightness.dark
          ? AppTheme.darkTheme
          : AppTheme.lightTheme,
      home: Directionality(
        textDirection: direction,
        child: StatefulBuilder(
          builder: (context, setState) => Row(
            children: [
              HorusSidebar(
                destinations: _destinations,
                selectedIndex: selected,
                onSelected: (index) {
                  setState(() => selected = index);
                  onSelected?.call(index);
                },
                navigationLabel: 'Primary navigation',
              ),
              const Expanded(child: SizedBox()),
            ],
          ),
        ),
      ),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(2)),
        child: child!,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('profile remains a bottom anchored direct action: $direction', (
      tester,
    ) async {
      var selected = -1;
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: direction,
            child: Row(
              children: [
                HorusSidebar(
                  showBrand: false,
                  initiallyExpanded: true,
                  navigationLabel: 'Navigation',
                  selectedIndex: 1,
                  destinations: const [
                    HorusDestination(
                      route: '/feed',
                      label: 'Home',
                      icon: Icons.home,
                    ),
                    HorusDestination(
                      route: '/profile',
                      label: 'Profile',
                      icon: Icons.person,
                    ),
                    HorusDestination(
                      route: '/schedule',
                      label: 'Schedule',
                      icon: Icons.calendar_month,
                    ),
                    HorusDestination(
                      route: '/settings',
                      label: 'Settings',
                      icon: Icons.settings,
                    ),
                  ],
                  onSelected: (index) => selected = index,
                ),
                const Expanded(child: SizedBox()),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byTooltip('Profile')).dy,
        greaterThan(tester.getBottomLeft(find.byTooltip('Settings')).dy),
      );
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Profile'))
            .flagsCollection
            .isSelected,
        Tristate.isTrue,
      );
      tester.semantics.tap(find.semantics.byLabel('Profile'));
      await tester.pump();
      expect(selected, 1);
      expect(tester.takeException(), isNull);
    }, semanticsEnabled: true);
  }
  for (final direction in TextDirection.values) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'sidebar exposes selected named actions collapsed and expanded: $direction $brightness',
        (tester) async {
          await _pumpSidebar(
            tester,
            direction: direction,
            brightness: brightness,
          );
          final home = tester.getSemantics(
            find.bySemanticsLabel('Home workspace'),
          );
          final messages = tester.getSemantics(
            find.bySemanticsLabel('Messages workspace'),
          );
          expect(home.flagsCollection.isButton, isTrue);
          expect(home.flagsCollection.isSelected == Tristate.isTrue, isTrue);
          expect(messages.flagsCollection.isButton, isTrue);
          expect(
            messages.flagsCollection.isSelected == Tristate.isTrue,
            isFalse,
          );
          expect(
            messages.getSemanticsData().hasAction(SemanticsAction.tap),
            isTrue,
          );
          tester.semantics.tap(find.semantics.byLabel('Messages workspace'));
          await tester.pumpAndSettle();
          expect(
            tester
                    .getSemantics(find.bySemanticsLabel('Messages workspace'))
                    .flagsCollection
                    .isSelected ==
                Tristate.isTrue,
            isTrue,
          );
          expect(
            tester
                    .getSemantics(find.bySemanticsLabel('Home workspace'))
                    .flagsCollection
                    .isSelected ==
                Tristate.isTrue,
            isFalse,
          );
          await tester.tap(find.byTooltip(t.navigation.expand));
          await tester.pumpAndSettle();
          expect(find.text('Home'), findsOneWidget);
          expect(find.text('Messages'), findsOneWidget);
          expect(find.bySemanticsLabel('Messages workspace'), findsOneWidget);
          expect(
            tester
                    .getSemantics(find.bySemanticsLabel('Messages workspace'))
                    .flagsCollection
                    .isSelected ==
                Tristate.isTrue,
            isTrue,
          );
          expect(tester.takeException(), isNull);
        },
        semanticsEnabled: true,
      );
    }
    testWidgets(
      'sidebar keyboard selection follows visual actions: $direction',
      (tester) async {
        final selected = <int>[];
        await _pumpSidebar(
          tester,
          direction: direction,
          onSelected: selected.add,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.byTooltip(t.navigation.collapse), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(selected, [1]);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
