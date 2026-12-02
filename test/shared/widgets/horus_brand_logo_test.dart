import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/shared/widgets/horus_brand_logo.dart';

class _MissingBrandBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) =>
      Future.error(FlutterError('Unable to load asset: $key'));
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('uses the approved ${brightness.name} logo', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: brightness),
          home: const HorusBrandLogo(width: 100, height: 48),
        ),
      );
      final logo = tester.widget<Image>(find.byType(Image));
      expect(
        (logo.image as AssetImage).assetName,
        'assets/images/Logo_${brightness.name}.png',
      );
      expect(logo.semanticLabel, t.ui.welcome.horus_university_egypt);
    });
  }

  testWidgets('missing manifest shows a labeled fallback in the logo slot', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        MaterialApp(
          home: DefaultAssetBundle(
            bundle: _MissingBrandBundle(),
            child: const Center(child: HorusBrandLogo(width: 100, height: 48)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.account_balance_outlined), findsOneWidget);
      expect(
        find.bySemanticsLabel(t.ui.welcome.horus_university_egypt),
        findsOneWidget,
      );
      expect(tester.getSize(find.byType(HorusBrandLogo)), const Size(100, 48));
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });
}
