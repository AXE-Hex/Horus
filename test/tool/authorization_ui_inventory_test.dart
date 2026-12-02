import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/verification/authorization_ui_inventory.dart';

void main() {
  test(
    'discovery covers nested routes, overlays and controls without certifying access',
    () {
      final entries = discoverAuthorizationUi('''
class FacultyScreen extends ConsumerWidget {
  Widget build() => Button(onPressed: grantAccess);
}
final routes = [GoRoute(path: '/faculty/:id', builder: (_, __) => FacultyScreen(),
 routes: [GoRoute(path: 'access', builder: (_, __) => const AccessScreen())])];
void edit() => showDialog(builder: (_) => Button(onPressed: () => submit()));
''', 'lib/faculty.dart');
      expect(
        entries
            .where((row) => row['entry_kind'] == 'route_declaration')
            .map((row) => row['symbol']),
        ['/faculty/:id', 'access'],
      );
      expect(
        entries
            .where((row) => row['entry_kind'] == 'screen_candidate')
            .single['symbol'],
        'FacultyScreen',
      );
      expect(
        entries
            .where((row) => row['entry_kind'] == 'overlay_entry')
            .single['symbol'],
        'showDialog',
      );
      expect(
        entries
            .where((row) => row['entry_kind'] == 'control_candidate')
            .map((row) => row['binding_candidate']),
        ['grantAccess', 'INLINE_CALLBACK'],
      );
      expect(
        entries.every(
          (row) =>
              row['inspection'] == 'NOT_INSPECTED' &&
              row['backend_enforcement'] == 'NOT_VERIFIED',
        ),
        isTrue,
      );
      expect(
        entries.map((row) => row['entry_id']).toSet(),
        hasLength(entries.length),
      );
    },
  );

  test(
    'comments and text do not invent routes; disabled callbacks remain discoverable',
    () {
      final entries = discoverAuthorizationUi('''
// GoRoute(path: '/fake', onPressed: grantAll)
final text = "onPressed: grantAll";
final control = Button(onPressed: null, onPanUpdate: recordGesture, validator: validate);
''', 'lib/control.dart');
      expect(entries, hasLength(3));
      expect(entries.first['binding_candidate'], 'DISABLED_LITERAL');
      expect(entries.first['source_line'], '3');
      expect(entries.map((entry) => entry['symbol']), [
        'onPressed',
        'onPanUpdate',
        'validator',
      ]);
    },
  );

  test(
    'invalid Dart fails rather than returning deceptively complete evidence',
    () {
      expect(
        () => discoverAuthorizationUi('class Broken {', 'lib/broken.dart'),
        throwsFormatException,
      );
    },
  );
  test('refresh cannot overwrite existing manually reviewed evidence', () {
    final directory = Directory.systemTemp.createTempSync('horus-ui-intake-');
    addTearDown(() => directory.deleteSync(recursive: true));
    final output = File('${directory.path}/evidence.csv');
    output.writeAsStringSync('protected existing review');
    expect(
      () => writeAuthorizationUiEvidence(output, [
        {'id': 'new'},
      ]),
      throwsA(isA<FileSystemException>()),
    );
    expect(output.readAsStringSync(), 'protected existing review');
    final fresh = File('${directory.path}/new.csv');
    writeAuthorizationUiEvidence(fresh, [
      {'id': 'route,"quoted"'},
    ]);
    expect(fresh.readAsStringSync(), contains('"route,""quoted"""'));
  });
}
