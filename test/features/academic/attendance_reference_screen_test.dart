import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/router/routes/academic_routes.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/providers/student_attendance_provider.dart';
import 'package:horus/features/academic/presentation/screens/attendance_reference_screen.dart';

class _StudentAuth extends AuthController {
  @override
  AuthState build() => AuthState();
}

AttendanceRecord _record(int index) => AttendanceRecord(
  id: 'record-$index',
  studentId: 'fixture-student',
  courseId: index < 50 ? 'course-a' : 'course-b',
  date: DateTime.utc(2026, 1, 1),
  status: index.isEven ? AttendanceStatus.present : AttendanceStatus.absent,
  createdAt: DateTime.utc(2026, 1, 1),
  course: GradeCourseSummary(
    creditHours: 3,
    nameEn: index < 50 ? 'Course A' : 'Course B',
    nameAr: index < 50 ? 'Course A' : 'Course B',
  ),
);

void main() {
  setUpAll(() async {
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    await (FontLoader('Cairo')
          ..addFont(rootBundle.load('assets/fonts/Cairo-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Cairo-Bold.ttf')))
        .load();
    await (FontLoader(
      'Inter',
    )..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))).load();
  });

  testWidgets('attendance route retries a failed request', (tester) async {
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    var fail = true;
    final router = GoRouter(
      initialLocation: '/attendance',
      routes: academicRoutes,
    );
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_StudentAuth.new),
            studentAttendanceProvider.overrideWith((ref, query) async {
              if (fail) throw StateError('fixture error');
              return [_record(0)];
            }),
          ],
          child: MaterialApp.router(
            theme: AppTheme.lightTheme,
            routerConfig: router,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            supportedLocales: AppLocaleUtils.supportedLocales,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AttendanceReferenceScreen), findsOneWidget);
    expect(find.text(t.academic.error), findsOneWidget);
    fail = false;
    await tester.tap(find.text(t.shared.retry));
    await tester.pumpAndSettle();
    expect(find.text('Course A'), findsOneWidget);
    expect(find.text(t.attendance.page_scope), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    router.dispose();
  });

  for (final (width, locale, scale) in [
    (320.0, AppLocale.ar, 2.0),
    (430.0, AppLocale.en, 1.0),
    (768.0, AppLocale.en, 1.0),
    (1366.0, AppLocale.en, 1.0),
  ]) {
    testWidgets('attendance preserves pagination at $width and scale $scale', (
      tester,
    ) async {
      await tester.runAsync(
        () => LocaleSettings.setLocale(locale, listenToDeviceLocale: false),
      );
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(_StudentAuth.new),
              studentAttendanceProvider.overrideWith(
                (ref, query) async => [
                  for (
                    var i = query.page * 50;
                    i < (query.page == 0 ? 50 : 51);
                    i++
                  )
                    _record(i),
                ],
              ),
            ],
            child: MaterialApp(
              theme: width == 430
                  ? AppTheme.lightThemeFor(Locale(locale.languageCode))
                  : AppTheme.darkThemeFor(Locale(locale.languageCode)),
              locale: Locale(locale.languageCode),
              supportedLocales: AppLocaleUtils.supportedLocales,
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: const RepaintBoundary(
                key: ValueKey('attendance-capture'),
                child: AttendanceReferenceScreen(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Course A'), findsOneWidget);
      expect(find.text(t.attendance.page_scope), findsOneWidget);
      expect(find.text('50%'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
      const output = String.fromEnvironment('HORUS_ATTENDANCE_VISUAL_OUTPUT');
      if (output.isNotEmpty) {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('attendance-capture')),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final file = File('$output/attendance-${width.toInt()}.png');
          await file.parent.create(recursive: true);
          await file.writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
      final labels = MaterialLocalizations.of(
        tester.element(find.byType(AttendanceReferenceScreen)),
      );
      await tester.tap(find.byTooltip(labels.nextPageTooltip));
      await tester.pumpAndSettle();
      expect(find.text('Course B'), findsOneWidget);
      expect(find.text('Course A'), findsNothing);
      await tester.tap(find.byTooltip(labels.previousPageTooltip));
      await tester.pumpAndSettle();
      expect(find.text('Course A'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
