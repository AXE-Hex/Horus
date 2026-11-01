import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_emoji_picker.dart';

void main() {
  for (final direction in [TextDirection.rtl, TextDirection.ltr]) {
    testWidgets(
      'emoji replaces selected multiline text and restores the cursor $direction',
      (tester) async {
        final controller = TextEditingController(text: 'Line 1\nselected tail');
        final focus = FocusNode();
        addTearDown(controller.dispose);
        addTearDown(focus.dispose);
        await tester.pumpWidget(
          MaterialApp(
            home: Directionality(
              textDirection: direction,
              child: Scaffold(
                body: Builder(
                  builder: (context) => Column(
                    children: [
                      TextField(
                        controller: controller,
                        focusNode: focus,
                        maxLines: 5,
                      ),
                      TextButton(
                        onPressed: () =>
                            insertChatEmoji(context, controller, focus),
                        child: Text(t.messaging.emoji),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        controller.selection = const TextSelection(
          baseOffset: 7,
          extentOffset: 15,
        );
        await tester.tap(find.text(t.messaging.emoji));
        await tester.pumpAndSettle();
        await tester.tap(find.text('📚'));
        await tester.pumpAndSettle();
        expect(controller.text, 'Line 1\n📚 tail');
        expect(controller.selection.baseOffset, 9);
        expect(focus.hasFocus, isTrue);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
