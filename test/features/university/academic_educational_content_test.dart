import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/colleges/colleges.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_artwork.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_catalog_screens.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_catalog_widgets.dart';

void main() {
  setUpAll(() async {
    for (final (family, asset) in [
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
      ('Inter', 'assets/fonts/Inter-Regular.ttf'),
      ('Cairo', 'assets/fonts/Cairo-Regular.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });
  final raw = File('assets/academic_catalog.json').readAsStringSync();
  final catalog = AcademicCatalog.parse(raw);

  test(
    'every documented entity has versioned bilingual native educational content',
    () {
      expect(catalog.entries, hasLength(160));
      expect(
        catalog.facultyContent.keys.toSet(),
        allColleges.map((c) => c.id).toSet(),
      );
      final content = {
        ...catalog.facultyContent,
        for (final entry in catalog.entries) entry.id: entry.educationalContent,
      };
      expect(content, hasLength(171));
      for (final entity in content.entries) {
        expect(entity.value, isNotNull, reason: entity.key);
        expect(entity.value!.revision, greaterThan(0), reason: entity.key);
        for (final copy in [entity.value!.en, entity.value!.ar]) {
          expect(copy.introduction.trim(), isNotEmpty, reason: entity.key);
          expect(
            copy.knowledgeAreas.length,
            greaterThanOrEqualTo(2),
            reason: entity.key,
          );
          expect(
            copy.skills.length,
            greaterThanOrEqualTo(2),
            reason: entity.key,
          );
          expect(copy.activities, isNotEmpty, reason: entity.key);
          expect(
            copy.careerDirections.length,
            greaterThanOrEqualTo(2),
            reason: entity.key,
          );
          expect(
            copy.introduction,
            isNot(contains('http')),
            reason: entity.key,
          );
        }
        expect(
          entity.value!.ar.introduction,
          matches(RegExp(r'[\u0600-\u06FF]')),
          reason: entity.key,
        );
      }
      final departments = catalog.entries.where(
        (e) => e.kind == AcademicEntryKind.department,
      );
      expect(
        departments.map((e) => e.educationalContent!.en.introduction).toSet(),
        hasLength(69),
        reason:
            'Different departments must not receive one generic introduction.',
      );
      final cyber = catalog.entry('ai-security', facultyId: 'ai')!;
      expect(cyber.parentId, 'ai-computer');
      expect(
        cyber.educationalContent!.en.knowledgeAreas,
        containsAll(['Network security', 'Digital forensics']),
      );
      expect(
        cyber.sourceIds,
        contains('ai-regulation'),
        reason: 'Provenance remains in metadata.',
      );
      expect(catalog.departments('nursing'), isEmpty);
      expect(
        catalog.offerings('nursing'),
        isEmpty,
        reason: 'Educational copy must not invent operational offerings.',
      );
    },
  );

  test(
    'legacy assets without editorial content retain existing identity and provenance',
    () {
      final document = jsonDecode(raw) as Map<String, dynamic>;
      for (final entry in document['entries'] as List) {
        (entry as Map).remove('educationalContent');
      }
      for (final entry in document['faculties'] as List) {
        (entry as Map).remove('educationalContent');
      }
      final legacy = AcademicCatalog.parse(jsonEncode(document));
      expect(legacy.entries.map((e) => e.id), catalog.entries.map((e) => e.id));
      expect(
        legacy.entry('ai-security', facultyId: 'ai')!.educationalContent,
        isNull,
      );
      expect(
        legacy.entry('ai-security', facultyId: 'ai')!.sourceIds,
        contains('ai-regulation'),
      );
    },
  );

  for (final (size, locale, scale, dark) in [
    (const Size(320, 900), AppLocale.ar, 2.0, true),
    (const Size(390, 844), AppLocale.en, 1.0, false),
    (const Size(768, 1024), AppLocale.ar, 1.0, false),
    (const Size(1440, 1000), AppLocale.en, 1.0, true),
  ]) {
    testWidgets(
      'native cyber-security detail renders offline at $size, $locale, scale $scale',
      (tester) async {
        await tester.runAsync(() => LocaleSettings.setLocale(locale));
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final entry = catalog.entry('ai-security', facultyId: 'ai')!;
        final copy = entry.educationalContent!.text(locale == AppLocale.ar);
        await tester.pumpWidget(
          TranslationProvider(
            child: MaterialApp(
              theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
              locale: locale.flutterLocale,
              supportedLocales: AppLocaleUtils.supportedLocales,
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: RepaintBoundary(
                key: const ValueKey('native-content-capture'),
                child: AcademicProgramDetailScreen(
                  college: allColleges.firstWhere((c) => c.id == 'ai'),
                  entry: entry,
                  catalog: catalog,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(copy.introduction), findsOneWidget);
        expect(find.byType(AcademicCatalogNotice), findsNothing);
        expect(find.text(t.academic_catalog.sources), findsNothing);
        expect(find.text(academicStatusLabel(entry.status)), findsNothing);
        expect(
          find.byWidgetPredicate(
            (w) => w is SelectableText && (w.data ?? '').contains('http'),
          ),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
        const output = String.fromEnvironment(
          'HORUS_ACADEMIC_NATIVE_VISUAL_OUTPUT',
        );
        if (output.isNotEmpty) {
          await tester.runAsync(
            () => precacheImage(
              AssetImage(academicImageAssets['ai-security']!),
              tester.element(find.byType(AcademicProgramDetailScreen)),
            ),
          );
          await tester.pumpAndSettle();
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey('native-content-capture')),
          );
          await tester.runAsync(() async {
            final image = await boundary.toImage();
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final file = File('$output/cyber-${size.width.toInt()}.png');
            await file.parent.create(recursive: true);
            await file.writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }
        await tester.scrollUntilVisible(
          find.text(t.academic_catalog.career_directions),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text(t.academic_catalog.career_directions), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('empty optional editorial sections do not create empty cards', (
    tester,
  ) async {
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    const copy = AcademicEducationalText(
      introduction: 'A concise educational overview.',
      knowledgeAreas: [],
      skills: [],
      activities: [],
      careerDirections: [],
    );
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: AcademicEducationalSection(
              content: AcademicEducationalContent(
                revision: 1,
                en: copy,
                ar: copy,
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text(copy.introduction), findsOneWidget);
    expect(find.text(t.academic_catalog.knowledge_areas), findsNothing);
    expect(find.text(t.academic_catalog.practical_skills), findsNothing);
    expect(find.text(t.academic_catalog.learning_activities), findsNothing);
    expect(find.text(t.academic_catalog.career_directions), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
