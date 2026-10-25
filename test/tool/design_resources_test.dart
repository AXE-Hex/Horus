import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import '../../tool/check_design_resources.dart';

void main() {
  test(
    'production UI uses central copy and color resources with locale parity',
    () {
      expect(checkDesignResources(Directory.current), isEmpty);
    },
  );

  test(
    'resource guard rejects inline UI copy and colors, while allowing technical strings',
    () {
      final root = Directory.systemTemp.createTempSync('horus-resources-');
      addTearDown(() => root.deleteSync(recursive: true));
      Directory('${root.path}/lib').createSync();
      Directory('${root.path}/assets/translations').createSync(recursive: true);
      File(
        '${root.path}/assets/translations/en.i18n.json',
      ).writeAsStringSync('{}');
      final source = File('${root.path}/lib/screen.dart');
      source.writeAsStringSync('''
const route = '/courses';
const column = 'name_en';
// Text('A comment is not interface copy');
final heading = Text('Welcome');
final button = IconButton(tooltip: 'Open', color: Colors.white);
final border = Color(0xFF10375F);
final record = {t.ui.departments: []};
''');
      final violations = checkDesignResources(root);
      expect(violations.where((v) => v.contains('Move UI copy')), hasLength(2));
      expect(violations.where((v) => v.contains('Colors.')), hasLength(1));
      expect(violations.where((v) => v.contains('Define color')), hasLength(1));
      expect(violations.where((v) => v.contains('map keys')), hasLength(1));
      expect(violations, hasLength(5));
    },
  );
}
