import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/core/i18n/schedule_labels.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/route_arguments.dart';
import 'package:horus/features/students/presentation/themes/digital_id_theme_catalog.dart';

void main() {
  tearDown(() async => LocaleSettings.setLocale(AppLocale.en));

  test(
    'Chinese academic credit labels consistently describe course units',
    () async {
      await LocaleSettings.setLocale(AppLocale.zh);
      expect([
        t.grades.credits,
        t.academic.credits,
        t.academic.credits_1,
        t.enrollment.credits,
        t.students.credits,
        t.students.credits_label,
      ], everyElement('学分'));
    },
  );

  for (final scenario in [
    (AppLocale.en, 'Return to Horus', TextDirection.ltr),
    (AppLocale.ar, 'العودة إلى حورس', TextDirection.rtl),
    (AppLocale.de, 'Zurück zu Horus', TextDirection.ltr),
    (AppLocale.zh, '返回 Horus', TextDirection.ltr),
  ]) {
    testWidgets('route recovery uses ${scenario.$1.name} copy and direction', (
      tester,
    ) async {
      await tester.runAsync(() => LocaleSettings.setLocale(scenario.$1));
      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            locale: scenario.$1.flutterLocale,
            supportedLocales: AppLocaleUtils.supportedLocales,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const RouteArgumentRecoveryScreen(),
          ),
        ),
      );
      expect(find.text(scenario.$2), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.text(scenario.$2))),
        scenario.$3,
      );
    });
  }

  test(
    'switching locale refreshes theme labels while preserving identity and bilingual records',
    () async {
      await LocaleSettings.setLocale(AppLocale.en);
      final english = DigitalIDThemeCatalog.getTheme(collegeId: 'engineering');
      final college = allColleges.firstWhere(
        (college) => college.id == 'engineering',
      );
      final originalNames = (college.nameEn, college.nameAr);
      await LocaleSettings.setLocale(AppLocale.ar);
      final arabic = DigitalIDThemeCatalog.getTheme(collegeId: 'engineering');
      expect(arabic.name, 'الهندسة');
      expect(arabic.name, isNot(english.name));
      expect(arabic.id, english.id);
      expect(arabic.primaryColor, english.primaryColor);
      expect((college.nameEn, college.nameAr), originalNames);
      expect(scheduleDayLabel('monday'), 'الاثنين');
      expect(scheduleActivityLabel('lecture'), t.academic.lecture);
    },
  );
}
