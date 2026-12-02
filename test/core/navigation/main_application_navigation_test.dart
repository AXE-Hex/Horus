import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/app_router.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/presentation/providers/course_catalog_provider.dart';
import 'package:horus/features/settings/presentation/screens/profile_screen.dart';
import 'package:horus/features/settings/presentation/screens/my_access_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/colleges_screen.dart';
import '../../design_system/glass_preview_fixtures.dart';

class _NavigationAuth extends GlassPreviewAuth {
  void replace(AuthState next) => state = next;
  @override
  AuthState build() => super.build().copyWith(
    permissionCodes: {
      RolePermission.viewProfile.code,
      RolePermission.enrollCourses.code,
      RolePermission.editOwnProfile.code,
      RolePermission.viewSchedule.code,
    },
  );
}

void main() {
  test(
    'production router replaces navigator keys only when the authenticated identity changes',
    () {
      final controller = _NavigationAuth();
      final container = ProviderContainer(
        overrides: [authControllerProvider.overrideWith(() => controller)],
      );
      addTearDown(container.dispose);
      final first = container.read(routerProvider);
      final original = container.read(authControllerProvider);
      controller.replace(original.copyWith(permissionCodes: {}));
      expect(container.read(routerProvider), same(first));
      controller.replace(AuthState());
      final signedOut = container.read(routerProvider);
      expect(signedOut, isNot(same(first)));
      final firstShell = first.configuration.routes
          .expand((route) => route.routes)
          .whereType<StatefulShellRoute>()
          .single;
      final signedOutShell = signedOut.configuration.routes
          .expand((route) => route.routes)
          .whereType<StatefulShellRoute>()
          .single;
      for (var index = 0; index < firstShell.branches.length; index++) {
        expect(
          signedOutShell.branches[index].navigatorKey,
          isNot(same(firstShell.branches[index].navigatorKey)),
        );
      }
    },
  );

  testWidgets(
    'production router keeps course search through direct profile, workspace and colleges',
    (tester) async {
      tester.view.physicalSize = const Size(430, 960);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(_NavigationAuth.new),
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
      expect(find.byType(PopupMenuButton<String>), findsNothing);
      final profileDestination = find.byKey(
        const ValueKey('mobile-nav-/settings'),
      );
      await tester.ensureVisible(profileDestination);
      await tester.tap(profileDestination);
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.extracted.account));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.access.title));
      await tester.pumpAndSettle();
      expect(find.byType(MyAccessScreen), findsOneWidget);
      await tester.tap(find.byTooltip(t.common.back));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.extracted.edit_profile));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(
        tester
            .widget<NavigationBar>(find.byType(NavigationBar))
            .destinations
            .map((widget) => (widget as NavigationDestination).label),
        ['Home', 'Dashboard', 'Colleges', t.settings.title],
      );
      await tester.ensureVisible(find.byType(NavigationDestination).at(1));
      await tester.tap(find.byType(NavigationDestination).at(1));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('university-workspace')),
        findsOneWidget,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('mobile-nav-/colleges-selection')),
      );
      await tester.tap(
        find.byKey(const ValueKey('mobile-nav-/colleges-selection')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CollegesScreen), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('mobile-nav-/university')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(t.navigation.courses));
      await tester.tap(find.text(t.navigation.courses));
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
  testWidgets(
    'same-account authorization refresh keeps the protected route behind an opaque gate',
    (tester) async {
      final controller = _NavigationAuth();
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => controller),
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
      final original = container.read(authControllerProvider);
      controller.replace(AuthState(user: original.user, isLoading: true));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(router.routeInformationProvider.value.uri.path, '/courses');
      expect(
        find.byKey(const ValueKey('horus-authorization-pending')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('course-search')).hitTestable(),
        findsNothing,
      );
      expect(container.read(authControllerProvider).permissionCodes, isEmpty);
      controller.replace(original);
      await tester.pumpAndSettle();
      expect(container.read(routerProvider), same(router));
      expect(router.routeInformationProvider.value.uri.path, '/courses');
      expect(
        find.byKey(const ValueKey('horus-authorization-pending')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('course-search')).hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
