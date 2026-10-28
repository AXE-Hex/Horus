import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/features/colleges/presentation/legacy_college_data.dart';
import 'package:horus/features/colleges/presentation/screens/college_portal_screen.dart';
import 'package:horus/features/academic/presentation/providers/course_catalog_provider.dart';
import 'package:horus/features/academic/presentation/screens/courses_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/colleges_screen.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import '../../design_system/glass_preview_fixtures.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget page,
  double width, {
  double scale = 1,
}) async {
  tester.view.physicalSize = Size(width, 1100);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    TranslationProvider(
      child: ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(GlassPreviewAuth.new),
          legacyCollegeStaffProvider.overrideWith((ref, key) async => const []),
          legacyCollegeStatsProvider.overrideWith((ref, key) async => const {}),
          legacyCollegeDepartmentsProvider.overrideWith(
            (ref, key) async => const [],
          ),
          courseCatalogProvider(
            'visual-user',
          ).overrideWith((ref) async => glassPreviewCatalog),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark,
          builder: (context, child) => Directionality(
            textDirection: TextDirection.rtl,
            child: MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
          ),
          home: page,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final width in [
    320.0,
    390.0,
    600.0,
    768.0,
    1024.0,
    1366.0,
    1920.0,
    2560.0,
    3440.0,
  ]) {
    testWidgets(
      'course cards use available width at ${width}px without overflow',
      (tester) async {
        await _pump(tester, const CoursesScreen(), width);
        final first = find.byKey(const ValueKey('course-card-software'));
        final second = find.byKey(const ValueKey('course-card-databases'));
        final a = tester.getRect(first);
        final b = tester.getRect(second);
        final expectedAvailable = width.clamp(0.0, 1600.0);
        expect(
          tester.getSize(find.byKey(const ValueKey('course-search'))).width,
          greaterThan(expectedAvailable * .85),
        );
        // The approved reference uses a chronological single-column course list.
        expect(b.top, greaterThan(a.bottom));
        expect((a.left - b.left).abs(), lessThan(1));
        expect(a.width, greaterThan(expectedAvailable * .80));
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'large text keeps course cards in a readable intrinsic-height list',
    (tester) async {
      await _pump(tester, const CoursesScreen(), 1366, scale: 2);
      final first = tester.getRect(
        find.byKey(const ValueKey('course-card-software')),
      );
      final second = tester.getRect(
        find.byKey(const ValueKey('course-card-databases')),
      );
      expect(second.top, greaterThan(first.bottom));
      expect(tester.takeException(), isNull);
    },
  );
  for (final width in [1366.0, 1920.0, 2560.0, 3440.0]) {
    testWidgets('directory fills its desktop workspace at ${width}px', (
      tester,
    ) async {
      await _pump(tester, const CollegesScreen(isOnboarding: false), width);
      final cards = find.byType(AppCard);
      final rects = [
        for (final element in cards.evaluate())
          tester.getRect(find.byWidget(element.widget)),
      ];
      final firstTop = rects.first.top;
      final firstRow = rects
          .where((rect) => (rect.top - firstTop).abs() < 1)
          .toList();
      final left = firstRow.map((r) => r.left).reduce((a, b) => a < b ? a : b);
      final right = firstRow
          .map((r) => r.right)
          .reduce((a, b) => a > b ? a : b);
      expect(right - left, greaterThan(width * .9));
      final expectedColumns = ((width - 24) / 320).floor().clamp(1, 6);
      expect(firstRow.length, expectedColumns);
      expect(rects[expectedColumns].top, greaterThan(rects.first.bottom));
      expect(
        (rects[expectedColumns].left - rects.first.left).abs(),
        lessThan(1),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('college-search'))).width,
        greaterThan(width * .9),
      );
      expect(tester.takeException(), isNull);
    });
  }
  for (final width in [320.0, 768.0, 1366.0, 1920.0, 3440.0]) {
    testWidgets('college portal adapts its content regions at ${width}px', (
      tester,
    ) async {
      await _pump(
        tester,
        CollegePortalScreen(college: allColleges.first),
        width,
        scale: width == 1366 ? 1.4 : 1,
      );
      expect(find.text(t.extracted.about_college), findsOneWidget);
      expect(find.text(t.extracted.faculty_management), findsNothing);
      final about = tester.getRect(find.text(t.extracted.about_college));
      final tab = find.byKey(const ValueKey('college-section-1'));
      await tester.ensureVisible(tab);
      await tester.tap(tab);
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(tab).selected, isTrue);
      expect(find.text(t.extracted.about_college), findsNothing);
      expect(find.text(t.extracted.faculty_management), findsOneWidget);
      final staff = tester.getRect(find.text(t.extracted.faculty_management));
      // Sections share the same content frame; staff is a first-class tab now.
      expect((about.left - staff.left).abs(), lessThan(1));
      expect(staff.right, lessThanOrEqualTo(width));
      final overview = find.byKey(const ValueKey('college-section-0'));
      await tester.ensureVisible(overview);
      await tester.tap(overview);
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(overview).selected, isTrue);
      expect(find.text(t.extracted.about_college), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'page frames expand data workspaces and preserve explicit reading widths',
    (tester) async {
      const contentKey = ValueKey('workspace-extent');
      await _pump(
        tester,
        const HorusPageScaffold(
          body: SizedBox(key: contentKey, width: double.infinity, height: 100),
        ),
        2560,
      );
      expect(tester.getSize(find.byKey(contentKey)).width, greaterThan(2400));
      await _pump(
        tester,
        const HorusPageScaffold(
          maxContentWidth: 760,
          body: SizedBox(key: contentKey, width: double.infinity, height: 100),
        ),
        2560,
      );
      expect(
        tester.getSize(find.byKey(contentKey)).width,
        lessThanOrEqualTo(760),
      );
      expect(tester.takeException(), isNull);
    },
  );
}
