import 'package:horus/features/academic/presentation/providers/academic_summary_provider.dart';
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/providers/student_grades_provider.dart';
import 'package:horus/features/academic/presentation/screens/academic_progress_screen.dart';
import 'package:horus/features/academic/presentation/screens/grades_screen.dart';
import 'package:horus/features/academic/presentation/screens/transcript_screen.dart';

GradeRecord _record(
  String semester, {
  bool unknown = false,
  String letter = 'A',
}) => GradeRecord(
  id: semester,
  studentId: 'visual-fixture',
  courseId: semester,
  semester: semester,
  isPublished: true,
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
  gradeLetter: unknown ? null : letter,
  gpaPoints: unknown ? null : 4,
  course: GradeCourseSummary(
    code: semester == '2026-Fall' ? 'KNOWN' : 'UNKNOWN',
    nameEn: 'Visual fixture: extended academic course title for $semester',
    nameAr: 'Visual fixture: extended academic course title for $semester',
    creditHours: 3,
  ),
);

Widget _host({
  required Widget screen,
  required Future<List<GradeRecord>> Function() load,
  double scale = 1,
  bool dark = true,
}) => TranslationProvider(
  child: ProviderScope(
    overrides: [
      studentGradesProvider.overrideWith((ref) => load()),
      academicSummaryProvider.overrideWith(
        (ref) async => AcademicSummary.fromGrades(await load()),
      ),
    ],
    child: MaterialApp(
      theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
      locale: Locale(t.$meta.locale.languageCode),
      supportedLocales: AppLocaleUtils.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: RepaintBoundary(
        key: const ValueKey('history-capture'),
        child: screen,
      ),
    ),
  ),
);

Future<void> _capture(WidgetTester tester, String name) async {
  const output = String.fromEnvironment('HORUS_VISUAL_OUTPUT');
  if (output.isEmpty) return;
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('history-capture')),
  );
  await tester.runAsync(() async {
    final capture = await boundary.toImage();
    final bytes = await capture.toByteData(format: ui.ImageByteFormat.png);
    final file = File('$output/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
    capture.dispose();
  });
}

void main() {
  setUpAll(() async {
    for (final (family, asset) in [
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
      (
        'packages/lucide_icons_flutter/Lucide',
        'packages/lucide_icons_flutter/assets/lucide.ttf',
      ),
      ('Cairo', 'assets/fonts/Cairo-Regular.ttf'),
      ('Inter', 'assets/fonts/Inter-Regular.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });
  for (final screen in [const GradesScreen(), const TranscriptScreen()]) {
    testWidgets('${screen.runtimeType} keeps the grade symbol order in RTL', (
      tester,
    ) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.ar));
      tester.view.physicalSize = const Size(390, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        _host(
          screen: screen,
          load: () async => [_record('2026-Fall', letter: 'B+')],
          scale: 2,
        ),
      );
      await tester.pumpAndSettle();

      final grade = find.text('B+');
      expect(Directionality.of(tester.element(grade)), TextDirection.rtl);
      expect(tester.widget<Text>(grade).textDirection, TextDirection.ltr);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (width, locale, scale, dark) in [
    (320.0, AppLocale.ar, 2.0, true),
    (390.0, AppLocale.en, 1.0, false),
    (600.0, AppLocale.en, 2.0, true),
    (768.0, AppLocale.en, 1.0, true),
    (1440.0, AppLocale.en, 1.0, true),
  ]) {
    testWidgets(
      'history preserves recorded values and semester filtering at $width',
      (tester) async {
        await tester.runAsync(() => LocaleSettings.setLocale(locale));
        tester.view.physicalSize = Size(width, width == 600 ? 320 : 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          _host(
            screen: const TranscriptScreen(),
            load: () async => [
              _record('2026-Fall'),
              _record('2025-Spring', unknown: true),
            ],
            scale: scale,
            dark: dark,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(BackButton), findsOneWidget);
        expect(find.text('4.00'), findsWidgets);
        expect(tester.takeException(), isNull);
        await _capture(tester, 'transcript-${width.toInt()}');
        final semester = find.byKey(
          const ValueKey('transcript-semester-2025-Spring'),
        );
        await tester.ensureVisible(semester);
        await tester.tap(semester);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('UNKNOWN'),
          160,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('KNOWN'), findsNothing);
        expect(find.text('UNKNOWN'), findsOneWidget);
        expect(find.text('0.00'), findsNothing);
        expect(tester.widget<ChoiceChip>(semester).selected, isTrue);
        expect(tester.takeException(), isNull);
      },
    );
    testWidgets('degree requirements keep unknown totals readable at $width', (
      tester,
    ) async {
      await tester.runAsync(() => LocaleSettings.setLocale(locale));
      tester.view.physicalSize = Size(width, width == 600 ? 320 : 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        _host(
          screen: const AcademicProgressScreen(),
          load: () async => [_record('2026-Fall')],
          scale: scale,
          dark: dark,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('3'), findsOneWidget);
      expect(find.text('4.00'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(tester.takeException(), isNull);
      await _capture(tester, 'progress-${width.toInt()}');
      await tester.scrollUntilVisible(find.text(t.academic.electives), 200);
      expect(find.text(t.academic.electives), findsOneWidget);
      expect(find.text('— / —'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
  for (final screen in [
    const TranscriptScreen(),
    const AcademicProgressScreen(),
  ]) {
    testWidgets(
      '${screen.runtimeType} retains Back through loading error and retry',
      (tester) async {
        await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
        final pending = Completer<List<GradeRecord>>();
        var attempts = 0;
        await tester.pumpWidget(
          _host(
            screen: screen,
            load: () {
              attempts++;
              return attempts == 1
                  ? pending.future
                  : Future.value([_record('2026-Fall')]);
            },
          ),
        );
        await tester.pump();
        expect(find.byType(BackButton), findsOneWidget);
        pending.completeError(StateError('private academic failure'));
        await tester.pumpAndSettle();
        expect(find.textContaining('private academic failure'), findsNothing);
        expect(find.byType(BackButton), findsOneWidget);
        await tester.tap(find.text(t.shared.retry));
        await tester.pumpAndSettle();
        expect(find.text('4.00'), findsWidgets);
        expect(attempts, 2);
        expect(tester.takeException(), isNull);
      },
    );
    testWidgets('${screen.runtimeType} preserves truthful no-record state', (
      tester,
    ) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      await tester.pumpWidget(_host(screen: screen, load: () async => []));
      await tester.pumpAndSettle();
      expect(find.byType(BackButton), findsOneWidget);
      if (screen is TranscriptScreen) {
        expect(find.text(t.academic.no_data), findsOneWidget);
      } else {
        expect(find.text('0'), findsOneWidget);
        expect(find.text('— / —'), findsNWidgets(4));
        expect(find.byType(LinearProgressIndicator), findsNothing);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
