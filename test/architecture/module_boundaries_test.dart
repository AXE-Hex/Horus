import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Iterable<File> _dartFiles(String root) => Directory(root)
    .listSync(recursive: true)
    .whereType<File>()
    .where(
      (file) => file.path.endsWith('.dart') && !file.path.endsWith('.g.dart'),
    );

void main() {
  test('domain code is independent of widgets, state, and persistence', () {
    final forbidden = RegExp(
      r"(?:import|export)\s+'[^']*(?:/data/|/presentation/|package:flutter/|riverpod|supabase|core/i18n|core/theme)",
    );
    final violations = [
      for (final file in _dartFiles('lib/features'))
        if (file.path.contains('/domain/') &&
            forbidden.hasMatch(file.readAsStringSync()))
          file.path,
    ];
    expect(
      violations,
      isEmpty,
      reason:
          'Move serialization and presentation dependencies to their owning layers.',
    );
  });

  test('data infrastructure does not import presentation state', () {
    final forbidden = RegExp(r"(?:import|export)\s+'[^']*/presentation/");
    expect([
      for (final file in _dartFiles('lib/features'))
        if (file.path.contains('/data/') &&
            forbidden.hasMatch(file.readAsStringSync()))
          file.path,
    ], isEmpty);
  });

  test('feature query and notifier state is owned outside data infrastructure', () {
    final stateDeclaration = RegExp(
      r'\b(?:FutureProvider|StreamProvider|AsyncNotifierProvider|NotifierProvider)\b|@riverpod\b',
    );
    expect(
      [
        for (final file in _dartFiles('lib/features'))
          if (file.path.contains('/data/') &&
              stateDeclaration.hasMatch(file.readAsStringSync()))
            file.path,
      ],
      isEmpty,
      reason:
          'Data repositories may wire dependencies, but query state belongs to the feature provider layer.',
    );
  });

  test(
    'Supabase singleton access is owned only by the injected client provider',
    () {
      expect([
        for (final file in _dartFiles('lib'))
          if (file.path != 'lib/core/config/supabase_client.dart' &&
              file.readAsStringSync().contains('Supabase.instance.client'))
            file.path,
      ], isEmpty);
    },
  );

  test('screens and widgets delegate database and storage access', () {
    expect([
      for (final file in _dartFiles('lib/features'))
        if (file.path.contains('/presentation/') &&
            !file.path.contains('/providers/') &&
            file.readAsStringSync().contains('supabaseClientProvider'))
          file.path,
    ], isEmpty);
  });
}
