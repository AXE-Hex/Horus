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
import 'package:horus/features/academic/presentation/screens/subject_results_screen.dart';

GradeRecord _record(String id, {bool unknown = false}) => GradeRecord(
  id: id,
  studentId: 'fixture',
  courseId: id,
  semester: '2026-Fall',
  isPublished: true,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  total: unknown ? null : 87,
  gradeLetter: unknown ? null : 'A',
  coursework: unknown ? null : 17,
  midterm: unknown ? null : 20,
  finalExam: unknown ? null : 50,
  course: GradeCourseSummary(
    creditHours: 3,
    code: id,
    nameEn: 'Visual fixture $id with an extended academic course name',
    nameAr: 'Visual fixture $id with an extended academic course name',
  ),
);

Widget _host(
  Future<List<GradeRecord>> Function() load, {
  double scale = 1,
  bool dark = true,
}) => TranslationProvider(
  child: ProviderScope(
    overrides: [studentGradesProvider.overrideWith((ref) => load())],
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
      home: const RepaintBoundary(
        key: ValueKey('result-capture'),
        child: SubjectResultsScreen(),
      ),
    ),
  ),
);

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
  for (final (width, locale, scale, dark) in [
    (320.0, AppLocale.ar, 2.0, true),
    (390.0, AppLocale.en, 1.0, false),
    (600.0, AppLocale.en, 2.0, true),
    (768.0, AppLocale.en, 1.0, true),
    (1440.0, AppLocale.en, 1.0, true),
  ]) {
    testWidgets(
      'recorded subject detail switches safely at $width and $scale',
      (tester) async {
        await tester.runAsync(
          () => LocaleSettings.setLocale(locale, listenToDeviceLocale: false),
        );
        tester.view.physicalSize = Size(width, width == 600 ? 320 : 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          _host(
            () async => [_record('KNOWN'), _record('UNKNOWN', unknown: true)],
            scale: scale,
            dark: dark,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Visual fixture KNOWN with an extended academic course name',
          ),
          findsOneWidget,
        );
        expect(find.text('87.0%'), findsOneWidget);
        expect(tester.takeException(), isNull);
        const output = String.fromEnvironment('HORUS_VISUAL_OUTPUT');
        if (output.isNotEmpty) {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey('result-capture')),
          );
          await tester.runAsync(() async {
            final image = await boundary.toImage();
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final file = File('$output/subject-result-${width.toInt()}.png');
            await file.parent.create(recursive: true);
            await file.writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }
        final unknown = find.byKey(const ValueKey('subject-UNKNOWN'));
        await tester.ensureVisible(unknown);
        await tester.tap(unknown);
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Visual fixture UNKNOWN with an extended academic course name',
          ),
          findsOneWidget,
        );
        expect(find.text('87.0%'), findsNothing);
        expect(find.byType(LinearProgressIndicator), findsNothing);
        final finalExam = find.text(t.academic.final_exam);
        await tester.scrollUntilVisible(
          finalExam,
          150,
          scrollable: find.byType(Scrollable).first,
        );
        expect(finalExam, findsOneWidget);
        expect(find.textContaining('/null'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('selecting a later course preserves the selector position', (
    tester,
  ) async {
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _host(() async => [for (var i = 0; i < 12; i++) _record('COURSE-$i')]),
    );
    await tester.pumpAndSettle();
    final last = find.byKey(const ValueKey('subject-COURSE-11'));
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    final horizontal = find.descendant(
      of: find.byType(SingleChildScrollView),
      matching: find.byType(Scrollable),
    );
    final previousOffset = tester
        .state<ScrollableState>(horizontal)
        .position
        .pixels;
    expect(previousOffset, greaterThan(0));
    await tester.tap(last);
    await tester.pumpAndSettle();
    expect(tester.widget<ChoiceChip>(last).selected, isTrue);
    expect(
      tester.state<ScrollableState>(horizontal).position.pixels,
      previousOffset,
    );
    expect(
      tester.getRect(last).overlaps(const Rect.fromLTWH(0, 0, 390, 844)),
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'subject detail preserves navigation while loading and retries safely',
    (tester) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final gate = Completer<List<GradeRecord>>();
      var attempts = 0;
      await tester.pumpWidget(
        _host(() {
          attempts++;
          return attempts == 1
              ? gate.future
              : Future.value([_record('RECOVERED')]);
        }),
      );
      await tester.pump();
      expect(find.byType(BackButton), findsOneWidget);
      gate.completeError(StateError('private fixture failure'));
      await tester.pumpAndSettle();
      expect(find.textContaining('private fixture failure'), findsNothing);
      expect(find.byType(BackButton), findsOneWidget);
      await tester.tap(find.text(t.shared.retry));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(
        find.text(
          'Visual fixture RECOVERED with an extended academic course name',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('empty subject detail keeps a back destination', (tester) async {
    await tester.pumpWidget(_host(() async => []));
    await tester.pumpAndSettle();
    expect(find.text(t.academic.no_data), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
