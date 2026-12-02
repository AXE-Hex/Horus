import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/colleges/colleges.dart';

class _CatalogBundle extends CachingAssetBundle {
  _CatalogBundle(this.bytes);
  Uint8List bytes;
  int reads = 0;

  @override
  Future<ByteData> load(String key) async {
    expect(key, 'assets/academic_catalog.json');
    reads++;
    // Sentinel bytes outside the slice must never reach the UTF-8 parser.
    final backing = Uint8List.fromList([0xff, ...bytes, 0xff]);
    return ByteData.sublistView(backing, 1, backing.length - 1);
  }
}

void main() {
  test(
    'concurrent catalog readers share one typed asset load with correct byte bounds',
    () async {
      final bundle = _CatalogBundle(
        await File('assets/academic_catalog.json').readAsBytes(),
      );
      final container = ProviderContainer(
        overrides: [academicCatalogBundleProvider.overrideWithValue(bundle)],
      );
      addTearDown(container.dispose);
      final catalogs = await Future.wait([
        container.read(academicCatalogProvider.future),
        container.read(academicCatalogProvider.future),
      ]);
      expect(bundle.reads, 1);
      expect(identical(catalogs.first, catalogs.last), isTrue);
      expect(catalogs.first.entries, hasLength(160));
      expect(
        catalogs.first.entry('ai-security', facultyId: 'ai')?.parentId,
        'ai-computer',
      );
      expect(catalogs.first.departments('nursing'), isEmpty);
    },
  );

  test(
    'invalid asset bytes remain an error until an explicit reload succeeds',
    () async {
      final bundle = _CatalogBundle(Uint8List.fromList([0xff]));
      final container = ProviderContainer(
        retry: (_, _) => null,
        overrides: [academicCatalogBundleProvider.overrideWithValue(bundle)],
      );
      addTearDown(container.dispose);
      await expectLater(
        container.read(academicCatalogProvider.future),
        throwsFormatException,
      );
      expect(container.read(academicCatalogProvider).hasError, isTrue);
      bundle.bytes = await File('assets/academic_catalog.json').readAsBytes();
      container.invalidate(academicCatalogProvider);
      final catalog = await container.read(academicCatalogProvider.future);
      expect(bundle.reads, 2);
      expect(catalog.facultyContent, hasLength(11));
      expect(container.read(academicCatalogProvider).hasError, isFalse);
    },
  );
}
