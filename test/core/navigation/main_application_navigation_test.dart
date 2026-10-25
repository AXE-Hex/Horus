import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/app_router.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/presentation/providers/course_catalog_provider.dart';
import 'package:horus/features/navigation/presentation/screens/domain_landing_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/colleges_screen.dart';
import '../../design_system/glass_preview_fixtures.dart';

void main() {
  testWidgets(
    'production router keeps course search through account, workspace and colleges',
    (tester) async {
      tester.view.physicalSize = const Size(430, 960);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(GlassPreviewAuth.new),
          courseCatalogProvider(
            'visual-user',
          ).overrideWith((ref) async => glassPreviewCatalog),
        ],
      );
      addTearDown(container.dispose);
      final router = container.read(routerProvider);
      router.go('/courses');
      await tester.pumpWidget(
        TranslationProvider(
          child: UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              theme: AppTheme.lightTheme,
              routerConfig: router,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('course-search')),
        'CS301',
      );
      await tester.pumpAndSettle();
      expect(find.text('CS301'), findsWidgets);
      await tester.tap(find.byTooltip(t.navigation.account));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is PopupMenuItem<String> && widget.value == '/more',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ProfileMoreLandingScreen), findsOneWidget);
      expect(
        tester
            .widget<NavigationBar>(find.byType(NavigationBar))
            .destinations
            .map((widget) => (widget as NavigationDestination).label),
        ['Home', 'My workspace', 'Courses', 'Colleges', 'Messages'],
      );
      await tester.tap(find.byType(NavigationDestination).at(1));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('university-workspace')),
        findsOneWidget,
      );
      await tester.tap(find.byType(NavigationDestination).at(3));
      await tester.pumpAndSettle();
      expect(find.byType(CollegesScreen), findsOneWidget);
      await tester.tap(find.byType(NavigationDestination).at(2));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<EditableText>(
              find.descendant(
                of: find.byKey(const ValueKey('course-search')),
                matching: find.byType(EditableText),
              ),
            )
            .controller
            .text,
        'CS301',
      );
      expect(find.text('CS305'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
