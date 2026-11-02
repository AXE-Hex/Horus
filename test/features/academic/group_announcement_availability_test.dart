import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/data/models/professor_profile_models.dart';
import 'package:horus/features/academic/presentation/screens/manage_groups_screen.dart';

void main() {
  testWidgets(
    'group selection does not pretend an announcement is being prepared',
    (tester) async {
      GoogleFonts.config.allowRuntimeFetching = false;
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final profile = ProfessorProfile(
        id: 'professor-fixture',
        name: 'Professor Fixture',
        role: 'professor',
        department: 'Department Fixture',
        generalRating: 0,
        curriculumRating: 0,
        email: 'professor@example.invalid',
        officeSymbol: '',
        bio: '',
        groups: [
          StudentGroup(
            id: 'group-fixture',
            name: 'Group Fixture',
            description: 'Synthetic group',
            studentCount: 12,
          ),
        ],
      );
      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: ManageGroupsScreen(profile: profile),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(t.extracted.announcements), findsNothing);
      await tester.tap(find.text('Group Fixture'));
      await tester.pumpAndSettle();
      expect(find.text(t.extracted.announcements), findsOneWidget);
      expect(find.text(t.shared.coming_soon), findsOneWidget);
      expect(
        find.ancestor(
          of: find.text(t.extracted.announcements),
          matching: find.byType(InkWell),
        ),
        findsNothing,
      );
      expect(find.text(t.professor.preparing_announcement), findsNothing);
      await tester.tap(find.text('Group Fixture'));
      await tester.pumpAndSettle();
      expect(find.text(t.extracted.announcements), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
