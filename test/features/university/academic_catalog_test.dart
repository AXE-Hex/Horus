import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_catalog.dart';

void main() {
  final text = File('assets/academic_catalog.json').readAsStringSync();
  final catalog = AcademicCatalog.parse(text);
  test(
    'all eleven requested faculties exist exactly once with stable identifiers',
    () {
      const expected = {
        'medicine': 'Faculty of Medicine',
        'dentistry': 'Faculty of Oral and Dental Medicine',
        'pharmacy': 'Faculty of Pharmacy',
        'pt': 'Faculty of Physical Therapy',
        'engineering': 'Faculty of Engineering',
        'business': 'Faculty of Business Administration',
        'ai': 'Faculty of Artificial Intelligence and Informatics',
        'health': 'Faculty of Applied Health Sciences Technology',
        'arts': 'Faculty of Fine Arts and Design',
        'linguistics': 'Faculty of Al-Alsun and Translation',
        'nursing': 'Faculty of Nursing',
      };
      expect(allColleges.length, 11);
      expect({
        for (final faculty in allColleges) faculty.id: faculty.nameEn,
      }, expected);
      final data = jsonDecode(text) as Map<String, dynamic>;
      expect((data['faculties'] as List).length, 11);
      expect({
        for (final row in data['faculties'] as List) row['id']: row['nameEn'],
      }, expected);
    },
  );
  test(
    'documented inventory preserves departments, programs and specializations separately',
    () {
      expect(catalog.entries.length, 160);
      expect(
        catalog.entries
            .where((entry) => entry.kind == AcademicEntryKind.department)
            .length,
        69,
      );
      expect(
        catalog.entries
            .where((entry) => entry.kind == AcademicEntryKind.program)
            .length,
        35,
      );
      expect(
        catalog.entries
            .where((entry) => entry.kind == AcademicEntryKind.specialization)
            .length,
        56,
      );
      expect(catalog.departments('nursing'), isEmpty);
      expect(catalog.offerings('nursing'), isEmpty);
      expect(catalog.departments('medicine').length, 17);
      expect(catalog.departments('dentistry').length, 7);
      expect(
        catalog
            .offerings('dentistry', parentId: 'dentistry-restorative')
            .map((entry) => entry.nameEn),
        ['Operative and Restorative Dentistry', 'Endodontics'],
      );
    },
  );
  test(
    'AI supervision comes from the uploaded regulation; other faculty programs have no invented parents',
    () {
      const supervised = {
        'ai-robotics': 'ai-intelligence',
        'ai-systems': 'ai-intelligence',
        'ai-biomedical': 'ai-data',
        'ai-data-program': 'ai-data',
        'ai-security': 'ai-computer',
      };
      for (final relation in supervised.entries) {
        final entry = catalog.entry(relation.key, facultyId: 'ai')!;
        expect(entry.parentId, relation.value);
        expect(entry.sourceIds, contains('ai-regulation'));
      }
      for (final faculty in [
        'health',
        'pharmacy',
        'engineering',
        'business',
        'linguistics',
      ]) {
        expect(
          catalog
              .offerings(faculty)
              .where((entry) => entry.kind == AcademicEntryKind.program)
              .every((entry) => entry.parentId == null),
          isTrue,
          reason: faculty,
        );
      }
      expect(catalog.entry('ai-security', facultyId: 'medicine'), isNull);
    },
  );
  test(
    'Arabic and English search handles case, spaces and Arabic diacritics',
    () {
      final entry = catalog.entry('ai-systems', facultyId: 'ai')!;
      expect(entry.matches(' INTELLIGENT SYSTEMS '), isTrue);
      expect(entry.matches('النُّظُم'), isTrue);
      expect(entry.matches('unrelated search'), isFalse);
      expect(
        catalog
            .entry('linguistics-spanish-program', facultyId: 'linguistics')!
            .status,
        'admissionListed',
      );
      expect(
        catalog.entry('linguistics-arabic', facultyId: 'linguistics')!.status,
        'structureUnconfirmed',
      );
    },
  );
  test(
    'verified study facts retain their supporting source and Arabic display copy',
    () {
      final health = catalog.entry(
        'health-laboratory-program',
        facultyId: 'health',
      )!;
      expect(health.detailsEn.join(' '), contains('128 credit hours'));
      expect(health.detailsAr, hasLength(health.detailsEn.length));
      expect(health.sourceIds, contains('health-study-system'));
      final medicine = catalog.entry(
        'medicine-medical-degree',
        facultyId: 'medicine',
      )!;
      expect(medicine.nameEn, 'Bachelor of Medicine and Surgery');
      expect(medicine.sourceIds, contains('medicine-degree'));
      expect(
        catalog
            .entry('engineering-civil-program', facultyId: 'engineering')!
            .detailsEn,
        isEmpty,
      );
    },
  );

  test(
    'catalog rejects duplicate IDs, invalid parents and cross-faculty parenting',
    () {
      Map<String, dynamic> fresh() => jsonDecode(text) as Map<String, dynamic>;
      final duplicate = fresh();
      (duplicate['entries'] as List).add((duplicate['entries'] as List).first);
      expect(
        () => AcademicCatalog.parse(jsonEncode(duplicate)),
        throwsFormatException,
      );
      for (final parent in ['missing-parent', 'medicine-anatomy']) {
        final broken = fresh();
        final entry =
            (broken['entries'] as List).firstWhere(
                  (row) => row['id'] == 'ai-robotics',
                )
                as Map;
        entry['parentId'] = parent;
        expect(
          () => AcademicCatalog.parse(jsonEncode(broken)),
          throwsFormatException,
        );
      }
    },
  );
}
