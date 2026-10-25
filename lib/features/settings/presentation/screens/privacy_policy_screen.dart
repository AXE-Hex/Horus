import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sections = [
      (t.ui.privacy.collection.title, t.ui.privacy.collection.content),
      (t.ui.privacy.usage.title, t.ui.privacy.usage.content),
      (t.ui.privacy.security.title, t.ui.privacy.security.content),
      (t.ui.privacy.sharing.title, t.ui.privacy.sharing.content),
      (t.ui.privacy.rights.title, t.ui.privacy.rights.content),
      (t.ui.privacy.contact.title, t.ui.privacy.contact.content),
    ];
    return HorusPageScaffold(
      maxContentWidth: AppLayout.readingWidth,
      appBar: HorusAppBar(title: Text(t.settings.privacy_policy)),
      body: ListView(
        children: [
          Text(
            t.settings.last_updated_february_2026,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          for (final section in sections) ...[
            HorusCard(
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.$1,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    section.$2,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Text(
            t.ui.privacy.copyright,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
