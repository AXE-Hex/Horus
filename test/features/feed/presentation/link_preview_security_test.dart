import 'package:any_link_preview/any_link_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/feed/presentation/widgets/link_preview_widget.dart';

void main() {
  for (final url in [
    'javascript:alert(1)',
    'file:///etc/passwd',
    'https://user:password@example.com/',
    'https:///missing-host',
  ]) {
    testWidgets('unsupported links do not create a preview', (tester) async {
      await tester.pumpWidget(MaterialApp(home: LinkPreviewWidget(url: url)));
      expect(find.byType(AnyLinkPreview), findsNothing);
    });
  }
}
