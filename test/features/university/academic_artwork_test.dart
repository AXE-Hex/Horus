import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_artwork.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_catalog.dart';
import 'package:horus/features/institutional/institutional.dart';
import 'package:horus/features/onboarding/presentation/screens/college_departments_screen.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_catalog_widgets.dart';

void main() {
  test('every mapped asset exists in the Flutter bundle', () async {
    for (final asset in academicImageAssets.values.toSet()) {
      expect(
        (await rootBundle.load(asset)).lengthInBytes,
        greaterThan(0),
        reason: asset,
      );
    }
  });

  testWidgets(
    'faculty and independently assigned program artwork is bundled and contained',
    (tester) async {
      for (final id in [
        'engineering',
        'ai-robotics',
        'ai-systems',
        'ai-biomedical',
        'ai-data-program',
        'ai-security',
      ]) {
        final path = academicImageAssets[id]!;
        expect((await rootBundle.load(path)).lengthInBytes, greaterThan(0));
        await tester.pumpWidget(
          TranslationProvider(
            child: MaterialApp(
              home: AcademicArtwork(
                entityId: id,
                facultyId: id.startsWith('ai-') ? 'ai' : id,
              ),
            ),
          ),
        );
        final picture = tester.widget<Image>(find.byType(Image));
        expect(picture.fit, BoxFit.contain);
        expect((picture.image as AssetImage).assetName, path);
      }
    },
  );

  testWidgets('missing entity artwork does not borrow faculty artwork', (
    tester,
  ) async {
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: const AcademicArtwork(entityId: 'ai-unknown', facultyId: 'ai'),
        ),
      ),
    );
    expect(find.byType(Image), findsNothing);
    expect(find.byIcon(Icons.account_tree_outlined), findsOneWidget);
    expect(find.text(t.academic_catalog.placeholder), findsOneWidget);
  });
  test(
    'existing engineering artwork is associated with the matching departments',
    () {
      for (final id in [
        'civil',
        'architecture',
        'computer',
        'ai-engineering',
        'biomedical',
        'sustainable',
      ]) {
        expect(academicImageAssets['engineering-$id'], isNotNull);
      }
    },
  );

  test('backend department artwork requires a matching faculty and name', () {
    final catalog = AcademicCatalog.parse(
      File('assets/academic_catalog.json').readAsStringSync(),
    );
    final college = CollegeModel(
      id: 'college-uuid',
      code: 'ai',
      nameEn: 'Faculty of Artificial Intelligence and Informatics',
      nameAr: '',
      createdAt: DateTime.utc(2026),
    );
    DepartmentModel department(String collegeId, String name) =>
        DepartmentModel(
          id: 'department-uuid',
          collegeId: collegeId,
          nameEn: name,
          nameAr: '',
          createdAt: DateTime.utc(2026),
        );
    expect(
      departmentArtworkId(
        catalog,
        college,
        department(college.id, 'Computer Science'),
      ),
      'ai-computer',
    );
    expect(
      departmentArtworkId(
        catalog,
        college,
        department('other-college', 'Computer Science'),
      ),
      isNull,
    );
    expect(
      departmentArtworkId(catalog, college, department(college.id, 'Unknown')),
      isNull,
    );
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'entity cards display full artwork and readable labels at $scale',
      (tester) async {
        var tapped = false;
        await tester.pumpWidget(
          TranslationProvider(
            child: MaterialApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: Scaffold(
                body: Center(
                  child: SizedBox(
                    width: 300,
                    child: AcademicEntityCard(
                      entityId: 'ai-computer',
                      facultyId: 'ai',
                      title: 'Computer Science',
                      subtitle: 'Department',
                      onTap: () => tapped = true,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final artwork = tester.widget<AcademicArtwork>(
          find.byType(AcademicArtwork),
        );
        expect(artwork.aspectRatio, 1);
        expect(tester.widget<Image>(find.byType(Image)).fit, BoxFit.contain);
        final image = tester.getRect(find.byType(AcademicArtwork));
        final label = tester.getRect(find.text('Computer Science'));
        if (scale == 1) {
          expect(label.bottom, lessThanOrEqualTo(image.bottom));
        } else {
          expect(label.top, greaterThanOrEqualTo(image.bottom));
        }
        await tester.tap(find.text('Computer Science'));
        expect(tapped, isTrue);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
