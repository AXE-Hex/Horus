import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/shared/widgets/app_text_field.dart';

void main() {
  for (final direction in TextDirection.values) {
    group(
      'field accessibility $direction at 2x text',
      () => _directionTests(direction),
    );
  }
}

Widget _scaledDirection(
  BuildContext context,
  Widget? child,
  TextDirection direction,
) => Directionality(
  textDirection: direction,
  child: MediaQuery(
    data: MediaQuery.of(
      context,
    ).copyWith(textScaler: const TextScaler.linear(2)),
    child: child!,
  ),
);

void _directionTests(TextDirection direction) {
  testWidgets(
    'visible field label names editable control and preserves validation',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final form = GlobalKey<FormState>();
      try {
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) =>
                _scaledDirection(context, child, direction),
            home: Scaffold(
              body: Form(
                key: form,
                child: AppTextField(
                  label: 'University email',
                  hintText: 'name@example.invalid',
                  validator: (email) => email?.contains('@') == true
                      ? null
                      : 'Enter a valid email',
                ),
              ),
            ),
          ),
        );
        final field = find.byType(TextFormField);
        expect(find.text('University email'), findsOneWidget);
        expect(tester.getSemantics(field).label, contains('University email'));
        expect(tester.getSemantics(field).flagsCollection.isTextField, isTrue);
        await tester.enterText(field, 'invalid');
        expect(form.currentState!.validate(), isFalse);
        await tester.pump();
        expect(find.text('Enter a valid email'), findsOneWidget);
        expect(tester.getSemantics(field).label, contains('University email'));
        await tester.enterText(field, 'name@example.invalid');
        expect(form.currentState!.validate(), isTrue);
        await tester.pump();
        expect(find.text('Enter a valid email'), findsNothing);
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets(
    'password label preserves obscured semantics and keyboard submission',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      String? submitted;
      try {
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) =>
                _scaledDirection(context, child, direction),
            home: Scaffold(
              body: AutofillGroup(
                child: AppTextField(
                  label: 'Password',
                  controller: controller,
                  obscureText: true,
                  autofillHints: const [AutofillHints.password],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (password) => submitted = password,
                ),
              ),
            ),
          ),
        );
        final field = find.byType(TextFormField);
        await tester.enterText(field, 'synthetic-password');
        await tester.pump();
        final node = tester.getSemantics(field);
        expect(node.label, contains('Password'));
        expect(node.flagsCollection.isObscured, isTrue);
        expect(node.value, isNot(contains('synthetic-password')));
        expect(
          tester.widget<EditableText>(find.byType(EditableText)).autofillHints,
          contains(AutofillHints.password),
        );
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();
        expect(submitted, 'synthetic-password');
      } finally {
        semantics.dispose();
      }
    },
  );

  for (final mode in ['read only', 'disabled']) {
    testWidgets(
      '$mode labeled field retains its value and editing restriction',
      (tester) async {
        final semantics = tester.ensureSemantics();
        final controller = TextEditingController(text: 'Existing value');
        addTearDown(controller.dispose);
        try {
          await tester.pumpWidget(
            MaterialApp(
              builder: (context, child) =>
                  _scaledDirection(context, child, direction),
              home: Scaffold(
                body: AppTextField(
                  label: 'Student identifier',
                  controller: controller,
                  readOnly: mode == 'read only',
                  enabled: mode != 'disabled',
                ),
              ),
            ),
          );
          final node = tester.getSemantics(find.byType(TextFormField));
          expect(node.label, contains('Student identifier'));
          expect(node.value, 'Existing value');
          expect(node.flagsCollection.isReadOnly, isTrue);
          if (mode == 'disabled') {
            expect(node.flagsCollection.isEnabled, Tristate.isFalse);
          }
          await tester.tap(find.byType(TextFormField));
          await tester.pump();
          expect(tester.testTextInput.isVisible, isFalse);
          expect(controller.text, 'Existing value');
        } finally {
          semantics.dispose();
        }
      },
    );
  }
}
