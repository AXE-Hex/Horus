import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/academic_catalog.dart';

final academicCatalogBundleProvider = Provider<AssetBundle>(
  (ref) => rootBundle,
);

final academicCatalogProvider = FutureProvider<AcademicCatalog>((ref) async {
  final data = await ref
      .watch(academicCatalogBundleProvider)
      .load('assets/academic_catalog.json');
  final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  return AcademicCatalog.parse(utf8.decode(bytes));
});
