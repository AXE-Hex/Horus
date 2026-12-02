import 'package:horus/features/academic/presentation/providers/exam_schedule_provider.dart';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/providers/semester_provider.dart';
import 'package:horus/features/academic/presentation/screens/exam_schedule_screen.dart';

const _semester = AcademicSemester(
  id: 'visual-semester',
  code: 'VISUAL',
  nameEn: 'Visual fixture semester',
);
ExamScheduleRecord _exam(String id, int day, String start) =>
    ExamScheduleRecord(
      id: id,
      courseId: 'visual-$id',
      examType: ExamType.finalExam,
      examDate: DateTime(2028, 1, day),
      startTime: start,
      endTime: '12:30:00',
      semester: _semester.code,
      createdAt: DateTime(2026),
      courseName: 'Visual fixture $id',
      courseCode: 'VIS-$id',
      room: 'Visual fixture room with an extended location name',
      building: 'Visual fixture building',
      notes: 'Visual fixture examination notes.',
    );

Widget _host({
  required List<ExamScheduleRecord> records,
  double scale = 1,
  bool dark = true,
  Future<List<ExamScheduleRecord>> Function()? load,
}) => TranslationProvider(
  child: ProviderScope(
    overrides: [
      currentSemesterProvider.overrideWith((ref) async => _semester),
      examScheduleProvider(
        _semester.code,
      ).overrideWith((ref) async => load == null ? records : await load()),
    ],
    child: MaterialApp(
      theme: dark
          ? AppTheme.darkThemeFor(Locale(t.$meta.locale.languageCode))
          : AppTheme.lightThemeFor(Locale(t.$meta.locale.languageCode)),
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
        key: ValueKey('exam-capture'),
        child: Banner(
          message: 'VISUAL FIXTURE',
          location: BannerLocation.topEnd,
          color: AppColors.navy900,
          textStyle: TextStyle(
            fontFamily: 'Inter',
            fontSize: 10,
            color: AppColors.white,
          ),
          child: ExamScheduleScreen(),
        ),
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

  testWidgets('empty exam agenda explains the semester scope', (tester) async {
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    await tester.pumpWidget(_host(records: [], dark: false, scale: 1));
    await tester.pumpAndSettle();

    expect(
      find.text('No exams are scheduled for the current semester.'),
      findsOneWidget,
    );
    expect(find.byType(ChoiceChip), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  for (final (width, locale, scale, dark) in [
    (320.0, AppLocale.ar, 2.0, true),
    (390.0, AppLocale.en, 1.0, false),
    (768.0, AppLocale.en, 1.0, true),
    (1440.0, AppLocale.en, 1.0, true),
  ]) {
    testWidgets(
      'exam agenda filters real records at $width with scale $scale',
      (tester) async {
        await tester.runAsync(
          () => LocaleSettings.setLocale(locale, listenToDeviceLocale: false),
        );
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          _host(
            records: [
              _exam('later', 2, '11:00:00'),
              _exam('first', 1, '09:00:00'),
            ],
            scale: scale,
            dark: dark,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final date = find.byKey(
          ValueKey('exam-date-${DateTime(2028, 1, 2).toIso8601String()}'),
        );
        await tester.ensureVisible(date);
        await tester.tap(date);
        await tester.pumpAndSettle();
        final card = find.byKey(const ValueKey('exam-later'));
        await tester.scrollUntilVisible(
          card,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(card, findsOneWidget);
        expect(find.byKey(const ValueKey('exam-first')), findsNothing);
        expect(
          find.textContaining('11:00 – 12:30', findRichText: true),
          findsOneWidget,
        );
        expect(find.text('Visual fixture examination notes.'), findsOneWidget);
        expect(tester.takeException(), isNull);
        const output = String.fromEnvironment('HORUS_VISUAL_OUTPUT');
        if (output.isNotEmpty) {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey('exam-capture')),
          );
          await tester.runAsync(() async {
            final image = await boundary.toImage();
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final file = File('$output/exams-${width.toInt()}.png');
            await file.parent.create(recursive: true);
            await file.writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }
        final all = find.byKey(const ValueKey('exam-date-all'));
        await tester.ensureVisible(all);
        await tester.tap(all);
        await tester.pumpAndSettle();
        final first = find.byKey(const ValueKey('exam-first'));
        await tester.scrollUntilVisible(
          first,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(first, findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets('exam errors retry through the existing semester provider', (
    tester,
  ) async {
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    var attempts = 0;
    await tester.pumpWidget(
      _host(
        records: const [],
        load: () async {
          attempts++;
          if (attempts == 1) throw StateError('Local fixture failure');
          return [_exam('recovered', 1, '09:00:00')];
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(t.enrollment.error_loading), findsOneWidget);
    await tester.tap(find.text(t.shared.retry));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(find.byKey(const ValueKey('exam-recovered')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
