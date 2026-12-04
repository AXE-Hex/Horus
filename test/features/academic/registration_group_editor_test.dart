import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/presentation/widgets/registration_group_editor.dart';
import 'package:horus/features/enrollment/domain/registration_group_draft.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

class _ScheduleActor extends AuthController {
  _ScheduleActor(this.role);
  final UserRole role;

  @override
  AuthState build() => AuthState(
    user: User(
      id: 'actor',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-12-02T00:00:00Z',
    ),
    profile: ProfileModel(
      id: 'actor',
      email: 'actor@example.invalid',
      fullName: 'Schedule fixture',
      roles: [role],
      departmentId: 'department',
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: role == UserRole.dean
        ? const {'schedules.manage', 'courses.manage', 'profiles.read'}
        : const {'courses.enroll', 'profiles.read'},
  );
}

void main() {
  testWidgets(
    'existing group editor preserves section names and submits new seats',
    (tester) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final original = RegistrationGroupDraft(
        name: 'Group A',
        capacity: 90,
        sections: const [
          RegistrationSectionDraft(name: 'A1', capacity: 35),
          RegistrationSectionDraft(name: 'A2', capacity: 55),
        ],
      );
      final edits = <RegistrationGroupDraft>[];
      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(
                () => _ScheduleActor(UserRole.dean),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                body: Consumer(
                  builder: (context, ref, _) {
                    final identity = ref.watch(authenticatedUiScopeProvider);
                    return TextButton(
                      onPressed: () => showDialog<String>(
                        context: context,
                        builder: (_) => RegistrationGroupEditor(
                          identity: identity,
                          existing: original,
                          onCreate: (draft) async {
                            edits.add(draft);
                            return 'group-a';
                          },
                        ),
                      ),
                      child: const Text('Open allocation editor'),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open allocation editor'));
      await tester.pumpAndSettle();
      final strings = t.registration_group_editor;
      expect(find.text(strings.edit_allocations), findsOneWidget);
      final editor = find.byType(RegistrationGroupEditor);
      final viewport = find.descendant(
        of: editor,
        matching: find.byType(ListView),
      );
      final groupLabel = find.descendant(
        of: editor,
        matching: find.text(t.ui.schedule_builder.group_name),
      );
      expect(
        tester.getTopLeft(groupLabel).dy,
        greaterThanOrEqualTo(tester.getTopLeft(viewport).dy),
        reason: 'The floating group label must stay within the scroll clip',
      );

      expect(find.text(strings.add_section), findsNothing);
      expect(
        tester
            .widget<TextField>(find.widgetWithText(TextField, 'Group A'))
            .readOnly,
        isTrue,
      );
      expect(
        tester.widget<TextField>(find.widgetWithText(TextField, 'A1')).readOnly,
        isTrue,
      );

      final capacities = find.widgetWithText(
        TextField,
        strings.section_capacity,
      );
      await tester.ensureVisible(capacities.first);
      await tester.enterText(capacities.first, '40');
      await tester.ensureVisible(capacities.last);
      await tester.enterText(capacities.last, '50');
      await tester.tap(find.widgetWithText(FilledButton, t.common.save));
      await tester.pumpAndSettle();
      expect(find.text(strings.confirm_allocations), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, t.common.confirm));
      await tester.pumpAndSettle();

      expect(edits.single.name, 'Group A');
      expect(edits.single.sections.map((section) => section.name), [
        'A1',
        'A2',
      ]);
      expect(edits.single.sections.map((section) => section.capacity), [
        40,
        50,
      ]);
      expect(tester.takeException(), isNull);
    },
  );

  for (final width in [320.0, 768.0]) {
    testWidgets(
      'group editor validates and submits exact seats at ${width.toInt()} px',
      (tester) async {
        tester.view.physicalSize = Size(width, 950);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final submissions = <RegistrationGroupDraft>[];
        await tester.pumpWidget(
          TranslationProvider(
            child: ProviderScope(
              overrides: [
                authControllerProvider.overrideWith(
                  () => _ScheduleActor(UserRole.dean),
                ),
              ],
              child: MaterialApp(
                home: Scaffold(
                  body: Consumer(
                    builder: (context, ref, _) {
                      final identity = ref.watch(authenticatedUiScopeProvider);
                      return TextButton(
                        onPressed: () => showDialog<String>(
                          context: context,
                          builder: (_) => RegistrationGroupEditor(
                            identity: identity,
                            onCreate: (draft) async {
                              submissions.add(draft);
                              return 'group';
                            },
                          ),
                        ),
                        child: const Text('Open group'),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open group'));
        await tester.pumpAndSettle();

        final strings = t.registration_group_editor;
        final group = t.ui.schedule_builder;
        final scroll = find.byType(Scrollable).first;
        final create = find.widgetWithText(
          FilledButton,
          group.create_main_group,
        );
        if (width >= 600) {
          final allocation = find.text(
            strings.allocation(allocated: '0', total: '90'),
          );
          final unusedSpace =
              tester.getTopLeft(create).dy -
              tester.getBottomLeft(allocation).dy;
          expect(unusedSpace, lessThanOrEqualTo(24));
        }
        await tester.enterText(
          find.widgetWithText(TextField, group.group_name),
          'B',
        );
        final add = find.widgetWithText(OutlinedButton, strings.add_section);
        await tester.scrollUntilVisible(add, 200, scrollable: scroll);
        await tester.tap(add);
        await tester.pumpAndSettle();

        final rows = find.byType(Card);
        for (final index in [0, 1]) {
          final name = find.descendant(
            of: rows.at(index),
            matching: find.widgetWithText(TextField, strings.section_name),
          );
          final seats = find.descendant(
            of: rows.at(index),
            matching: find.widgetWithText(TextField, strings.section_capacity),
          );
          await tester.ensureVisible(name);
          await tester.enterText(name, index == 0 ? 'B1' : 'b1');
          await tester.ensureVisible(seats);
          await tester.enterText(seats, index == 0 ? '٣٥' : '٥٥');
        }
        await tester.tap(create);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text(strings.issue_duplicateSection),
          200,
          scrollable: scroll,
        );
        expect(submissions, isEmpty);

        final lastName = find.descendant(
          of: rows.at(1),
          matching: find.widgetWithText(TextField, strings.section_name),
        );
        await tester.ensureVisible(lastName);
        await tester.enterText(lastName, 'B2');
        await tester.tap(create);
        await tester.pumpAndSettle();
        expect(find.text(strings.confirm), findsOneWidget);
        expect(submissions, isEmpty);
        await tester.tap(find.widgetWithText(FilledButton, t.common.confirm));
        await tester.pumpAndSettle();
        expect(submissions.single.sections.map((section) => section.capacity), [
          35,
          55,
        ]);
        expect(submissions.single.sections.map((section) => section.name), [
          'B1',
          'B2',
        ]);
        expect(find.byType(RegistrationGroupEditor), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
