import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/roles.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/colleges/presentation/legacy_college_data.dart';
import 'package:horus/features/colleges/presentation/screens/college_portal_screen.dart';
import 'package:horus/features/institutional/institutional.dart';
import 'package:horus/features/profiles/data/models/directory_profile_model.dart';

void main() {
  testWidgets('department heads appear below dean without duplicate staff', (
    tester,
  ) async {
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final college = allColleges.first;
    DirectoryProfileModel member(String id, String name, List<UserRole> roles) =>
        DirectoryProfileModel(
          id: id,
          fullName: name,
          collegeId: 'college',
          roles: roles,
          createdAt: DateTime(2026),
        );
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            legacyCollegeStatsProvider(college.id)
                .overrideWith((ref) async => const {}),
            legacyCollegeStaffProvider(college.id).overrideWith((ref) async => [
              member('prof', 'Professor fixture', [UserRole.professor]),
              member('head', 'Head fixture', [
                UserRole.departmentHead,
                UserRole.professor,
              ]),
              member('dean', 'Dean fixture', [UserRole.dean]),
            ]),
            legacyCollegeDepartmentsProvider(college.id)
                .overrideWith((ref) async => [
              DepartmentModel(
                id: 'department',
                collegeId: 'college',
                nameEn: 'Cybersecurity fixture',
                nameAr: 'الأمن السيبراني',
                headId: 'head',
                createdAt: DateTime(2026),
              ),
            ]),
          ],
          child: MaterialApp(home: CollegePortalScreen(college: college)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('college-section-1')));
    await tester.pumpAndSettle();
    final dean = find.text('Dean fixture');
    final head = find.text('Head fixture');
    final professor = find.text('Professor fixture');
    expect(dean, findsOneWidget);
    expect(head, findsOneWidget);
    expect(professor, findsOneWidget);
    expect(find.textContaining('Cybersecurity fixture'), findsOneWidget);
    expect(tester.getTopLeft(dean).dy, lessThan(tester.getTopLeft(head).dy));
    expect(tester.getTopLeft(head).dy, lessThan(tester.getTopLeft(professor).dy));
    expect(tester.takeException(), isNull);
  });
}
