import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:horus/features/shared/presentation/providers/shared_data_providers.dart';
import 'package:horus/features/shared/presentation/screens/forums_screen.dart';

void main() {
  testWidgets(
    'forum compatibility route lists real fields without fake counts',
    (tester) async {
      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            overrides: [
              forumsProvider.overrideWith(
                (ref) async => [
                  ForumRecord(
                    id: 'forum-1',
                    name: 'Academic Community',
                    nameAr: 'المجتمع الأكاديمي',
                    description: 'University discussion directory',
                    category: ForumCategory.academic,
                    isActive: true,
                    createdAt: DateTime.utc(2026),
                  ),
                ],
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const ForumsScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final row = tester.widget<ListTile>(find.byType(ListTile));
      expect(find.text('Academic Community'), findsOneWidget);
      expect(find.text('University discussion directory'), findsOneWidget);
      expect(row.onTap, isNull);
      expect(find.text('—'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
