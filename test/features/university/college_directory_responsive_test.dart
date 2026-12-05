import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/core/auth/roles.dart';
import 'package:horus/features/profiles/data/models/directory_profile_model.dart';
import 'package:horus/features/institutional/institutional.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/colleges/presentation/legacy_college_data.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_artwork.dart';
import 'package:horus/features/onboarding/presentation/screens/college_details_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/colleges_screen.dart';

void main() {
  setUpAll(() async {
    for (final (family, asset) in [
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
      ('Cairo', 'assets/fonts/Cairo-Regular.ttf'),
      ('Inter', 'assets/fonts/Inter-Regular.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });
  testWidgets('college search preserves the official portal key and payload', (
    tester,
  ) async {
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    final college = allColleges.first;
    Object? payload;
    String? key;
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const CollegesScreen()),
        GoRoute(
          path: '/college-portal',
          builder: (_, state) {
            payload = state.extra;
            key = state.uri.queryParameters['collegeKey'];
            return const Scaffold(body: Text('College portal destination'));
          },
        ),
      ],
    );
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('college-search')),
      college.nameAr,
    );
    await tester.pumpAndSettle();
    expect(find.byType(AppCard), findsOneWidget);
    expect(find.byKey(ValueKey('college-${college.id}')), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('college-search')),
      'unmatched-college-query',
    );
    await tester.pumpAndSettle();
    expect(find.text(t.academic.no_data), findsOneWidget);
    expect(find.byType(AppCard), findsNothing);
    await tester.enterText(
      find.byKey(const ValueKey('college-search')),
      '  ${college.nameEn.toUpperCase()}  ',
    );
    await tester.pumpAndSettle();
    expect(find.byType(AppCard), findsOneWidget);
    await tester.ensureVisible(find.byKey(ValueKey('college-${college.id}')));
    await tester.tap(find.byKey(ValueKey('college-${college.id}')));
    await tester.pumpAndSettle();
    expect(find.text('College portal destination'), findsOneWidget);
    expect(key, college.id);
    expect(identical(payload, college), isTrue);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    router.dispose();
  });
  testWidgets(
    'college detail tabs retain staff and department route contracts at large text',
    (tester) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      tester.view.physicalSize = const Size(320, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final source = <String, dynamic>{
        'id': allColleges.first.id,
        'title': _collegeTitle,
        'stats': {'students': 123},
      };
      final resolved = CollegeModel(
        id: 'resolved-college-id',
        nameEn: 'Resolved college',
        nameAr: 'Resolved college',
        createdAt: DateTime(2026),
      );
      final staffMember = DirectoryProfileModel(
        id: 'fixture-staff',
        fullName: 'Visual fixture with a long academic staff name',
        roles: const [UserRole.dean, UserRole.professor],
        createdAt: DateTime(2026),
      );
      Object? payload;
      Uri? destination;
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => CollegeDetailsScreen(collegeData: source),
          ),
          for (final path in ['/academic-staff', '/college-departments'])
            GoRoute(
              path: path,
              builder: (_, state) {
                payload = state.extra;
                destination = state.uri;
                return const Scaffold(body: Text('Verified destination'));
              },
            ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            overrides: [
              legacyCollegeStaffProvider(
                source['id'] as String,
              ).overrideWith((ref) async => [staffMember]),
              legacyCollegeProvider(
                source['id'] as String,
              ).overrideWith((ref) async => resolved),
            ],
            child: MaterialApp.router(
              theme: AppTheme.darkTheme,
              routerConfig: router,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(2)),
                child: child!,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final staffTab = find.byKey(const ValueKey('college-detail-section-1'));
      await tester.ensureVisible(staffTab);
      await tester.tap(staffTab);
      await tester.pumpAndSettle();
      final member = find.text(staffMember.fullName);
      await tester.ensureVisible(member);
      expect(member, findsOneWidget);
      expect(tester.takeException(), isNull);
      final allStaff = find.byKey(const ValueKey('college-detail-all-staff'));
      await tester.ensureVisible(allStaff);
      await tester.tap(allStaff);
      await tester.pumpAndSettle();
      expect(destination?.path, '/academic-staff');
      expect(destination?.queryParameters['collegeKey'], source['id']);
      expect(identical(payload, source), isTrue);
      router.pop();
      await tester.pumpAndSettle();
      final departmentsTab = find.byKey(
        const ValueKey('college-detail-section-2'),
      );
      await tester.ensureVisible(departmentsTab);
      await tester.tap(departmentsTab);
      await tester.pumpAndSettle();
      final explore = find.text(t.colleges.details.explore_majors).last;
      await tester.ensureVisible(explore);
      await tester.tap(explore);
      await tester.pumpAndSettle();
      expect(destination?.path, '/college-departments');
      expect(destination?.queryParameters['collegeId'], resolved.id);
      expect((payload as Map)['college'], same(resolved));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'college artwork retains its full image and separate readable title',
    (tester) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const RepaintBoundary(
              key: ValueKey('compact-college-capture'),
              child: CollegesScreen(isOnboarding: false),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      const output = String.fromEnvironment('HORUS_VISUAL_OUTPUT');
      if (output.isNotEmpty) {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('compact-college-capture')),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage();
          try {
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final file = File('$output/college-artwork-cards.png');
            await file.parent.create(recursive: true);
            await file.writeAsBytes(bytes!.buffer.asUint8List());
          } finally {
            image.dispose();
          }
        });
      }
      final card = find.byKey(ValueKey('college-${allColleges.first.id}'));
      final image = find.descendant(
        of: card,
        matching: find.byType(AcademicArtwork),
      );
      final label = find.descendant(
        of: card,
        matching: find.text(allColleges.first.nameEn),
      );
      final cardRect = tester.getRect(card);
      final imageRect = tester.getRect(image);
      final labelRect = tester.getRect(label);
      expect(imageRect.width / cardRect.width, greaterThan(.98));
      expect(imageRect.height, lessThan(cardRect.height));
      expect(labelRect.top, greaterThanOrEqualTo(imageRect.bottom));
      expect(labelRect.bottom, lessThanOrEqualTo(cardRect.bottom));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('phone directory uses a compact intro and two faculty columns', (
    tester,
  ) async {
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const CollegesScreen(isOnboarding: false, showSpotlight: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final intro = find.byKey(const ValueKey('college-directory-intro'));
    expect(intro, findsOneWidget);
    expect(find.text(t.academic_catalog.placeholder), findsNothing);
    expect(tester.getSize(intro).height, lessThan(200));
    final grid = tester.widget<SliverGrid>(find.byType(SliverGrid));
    expect(
      (grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount)
          .crossAxisCount,
      2,
    );
    final first = find.byKey(ValueKey('college-${allColleges.first.id}'));
    final second = find.byKey(ValueKey('college-${allColleges[1].id}'));
    expect(tester.getRect(first).top, tester.getRect(second).top);
    expect(tester.getSize(first).height, lessThan(300));
    final count = find.byKey(const ValueKey('college-result-count'));
    expect(
      find.descendant(of: count, matching: find.text('11')),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey('college-search')),
      allColleges.first.nameAr,
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: count, matching: find.text('1')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'college grid adapts to available width and retains every entry',
    (tester) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final (width, columns) in [(320.0, 1), (768.0, 2), (1440.0, 4)]) {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;
        await tester.pumpWidget(
          TranslationProvider(
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: MediaQuery(
                data: MediaQueryData(
                  size: Size(width, 1000),
                  textScaler: const TextScaler.linear(2),
                ),
                child: const RepaintBoundary(
                  key: ValueKey('college-directory-capture'),
                  child: CollegesScreen(isOnboarding: false),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        const output = String.fromEnvironment('HORUS_VISUAL_OUTPUT');
        if (output.isNotEmpty) {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey('college-directory-capture')),
          );
          await tester.runAsync(() async {
            final image = await boundary.toImage();
            try {
              final bytes = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              final file = File(
                '$output/college-directory-${width.toInt()}.png',
              );
              await file.parent.create(recursive: true);
              await file.writeAsBytes(bytes!.buffer.asUint8List());
            } finally {
              image.dispose();
            }
          });
        }
        final grid = tester.widget<SliverGrid>(find.byType(SliverGrid));
        expect(grid.delegate.estimatedChildCount, 11);
        expect(
          (grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount)
              .crossAxisCount,
          columns,
        );
        expect(tester.takeException(), isNull, reason: '$width px');
      }
    },
  );

  testWidgets(
    'institutional directory remains usable across widths, themes, and directions',
    (tester) async {
      for (final width in <double>[320, 390, 600, 768, 1024, 1440, 1920]) {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;

        for (final isDark in [false, true]) {
          for (final direction in [TextDirection.ltr, TextDirection.rtl]) {
            await tester.pumpWidget(
              ProviderScope(
                child: MaterialApp(
                  theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
                  home: Directionality(
                    textDirection: direction,
                    child: const CollegesScreen(isOnboarding: false),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(find.byType(CollegesScreen), findsOneWidget);
            expect(
              tester.takeException(),
              isNull,
              reason: '$width px, $direction',
            );
          }
        }
      }

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    },
  );

  testWidgets(
    'college detail content adapts across widths, themes, and directions',
    (tester) async {
      const college = <String, dynamic>{
        'id': 'test-college',
        'title': _collegeTitle,
        'image': 'assets/not-present.png',
      };
      for (final width in <double>[320, 390, 600, 768, 1024, 1440, 1920]) {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;

        for (final isDark in [false, true]) {
          for (final direction in [TextDirection.ltr, TextDirection.rtl]) {
            await tester.pumpWidget(
              ProviderScope(
                overrides: [
                  legacyCollegeStaffProvider(
                    'test-college',
                  ).overrideWith((ref) async => const []),
                ],
                child: MaterialApp(
                  theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
                  home: Directionality(
                    textDirection: direction,
                    child: const CollegeDetailsScreen(collegeData: college),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(find.byType(CollegeDetailsScreen), findsOneWidget);
            expect(
              tester.takeException(),
              isNull,
              reason: '$width px, $direction',
            );
          }
        }
      }

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    },
  );
}

String _collegeTitle(Translations translations) => 'Test College';
