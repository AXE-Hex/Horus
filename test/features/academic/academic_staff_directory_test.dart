import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/roles.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/colleges/presentation/legacy_college_data.dart';
import 'package:horus/features/onboarding/presentation/screens/academic_staff_screen.dart';
import 'package:horus/features/profiles/data/models/directory_profile_model.dart';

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
  for (final width in [375.0, 800.0, 1200.0]) {
    testWidgets('staff cards and search work at $width pixels', (tester) async {
      await LocaleSettings.setLocale(AppLocale.en, listenToDeviceLocale: false);
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final members = List.generate(
        3,
        (index) => DirectoryProfileModel(
          id: '$index',
          fullName: 'Staff Member $index',
          roles: [UserRole.professor],
          createdAt: DateTime(2020),
        ),
      );
      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            overrides: [
              legacyCollegeStaffProvider.overrideWith(
                (ref, id) async => members,
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              supportedLocales: AppLocaleUtils.supportedLocales,
              home: RepaintBoundary(
                key: const ValueKey('staff-capture'),
                child: AcademicStaffScreen(
                  collegeData: {
                    'id': 'ai',
                    'title': (Translations t) => 'Faculty',
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Staff Member 0'), findsOneWidget);
      expect(find.byKey(const ValueKey('academic-staff-0')), findsOneWidget);
      expect(tester.takeException(), isNull);
      const output = String.fromEnvironment('HORUS_VISUAL_OUTPUT');
      if (output.isNotEmpty) {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('staff-capture')),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final file = File('$output/staff-${width.toInt()}.png');
          await file.parent.create(recursive: true);
          await file.writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
      await tester.enterText(
        find.byKey(const ValueKey('academic-staff-search')),
        'Member 1',
      );
      await tester.pumpAndSettle();
      expect(find.text('Staff Member 1'), findsOneWidget);
      expect(find.text('Staff Member 0'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
