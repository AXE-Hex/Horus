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

  test('resource guard finds wrapped UI copy without flagging diagnostics', () {
    final root = Directory.systemTemp.createTempSync('horus-resources-');
    addTearDown(() => root.deleteSync(recursive: true));
    Directory('${root.path}/lib').createSync();
    Directory('${root.path}/assets/translations').createSync(recursive: true);
    File(
      '${root.path}/assets/translations/en.i18n.json',
    ).writeAsStringSync('{}');
    final cases = <String, int>{
      "final widget = Tooltip(message: 'Open course');": 1,
      "final widget = const Tooltip(message: 'Open course');": 1,
      "final span = TextSpan(text: 'Course');": 1,
      "final widget = Text(value, semanticsLabel: 'Course title');": 1,
      "final widget = Text(('Welcome'));": 1,
      "final widget = Text('Welcome ' + name);": 1,
      "final widget = Text(name + ' enrolled');": 1,
      "final widget = Text(('Welcome ' + 'back'));": 2,
      "final widget = Text(value ?? ('Unavailable'));": 1,
      "final widget = Text(active ? ('Active') : ('Inactive'));": 2,
      "final error = RepositoryException(message: 'Invalid result limit.');": 0,
      "const route = '/courses'; const column = 'name_en';": 0,
      "final widget = Tooltip(message: t.courses.title);": 0,
      "final widget = TextSpan(text: record.nameEn);": 0,
      "final widget = Text(value, semanticsLabel: t.courses.title);": 0,
      "final widget = Text(' · ' + value);": 0,
      "final widget = Text(value ?? ('—'));": 0,
      "final color = Color.fromARGB(255, 16, 55, 95);": 1,
      "final color = const Color.fromRGBO(16, 55, 95, 1);": 1,
      "final color = const Color.fromARGB(255, 16, 55, 95);": 1,
      "final color = const Color.from(alpha: 1, red: .1, green: .2, blue: .3);":
          1,
      "final color = const ui.Color.fromRGBO(16, 55, 95, 1);": 1,
      "final color = Color.from(alpha: 1, red: .1, green: .2, blue: .3);": 1,
      "final color = Color.alphaBlend(foreground, background);": 0,
      "final color = Color.lerp(start, end, .5);": 0,
    };
    final source = File('${root.path}/lib/screen.dart');
    for (final entry in cases.entries) {
      source.writeAsStringSync(entry.key);
      expect(
        checkDesignResources(root),
        hasLength(entry.value),
        reason: entry.key,
      );
    }
  });
}
