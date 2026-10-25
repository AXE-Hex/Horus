import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) => HorusPageScaffold(
    maxContentWidth: AppLayout.readingWidth,
    appBar: HorusAppBar(title: Text(t.settings.about_app)),
    body: ListView(
      children: [
        Center(
          child: Image.asset(
            Theme.of(context).brightness == Brightness.dark
                ? 'assets/images/Logo_dark.png'
                : 'assets/images/Logo_light.png',
            width: 96,
            height: 96,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Center(
          child: Text(
            t.settings.horus_university,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        Center(
          child: Text(
            t.ui.about.v1_0_0,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        HorusCard(
          child: Column(
            children: [
              _infoRow(
                context,
                Icons.account_balance_outlined,
                t.settings.university,
                t.settings.horus_university,
              ),
              const Divider(height: AppSpacing.xxl),
              _infoRow(
                context,
                Icons.groups_outlined,
                t.settings.developer,
                t.ui.about.developed_and_led_by_axe_under_gt,
              ),
              const Divider(height: AppSpacing.xxl),
              _infoRow(
                context,
                Icons.smartphone_outlined,
                t.settings.platform,
                t.ui.about.flutter_dart,
              ),
              const Divider(height: AppSpacing.xxl),
              _infoRow(
                context,
                Icons.storage_outlined,
                t.settings.backend,
                t.ui.about.supabase,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        HorusCard(
          child: Text(
            t.settings.horus_app_description,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          t.ui.about.copyright_2026_gt_all_rights_reserved,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );

  Widget _infoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) => Row(
    children: [
      Icon(icon, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            Text(value, style: Theme.of(context).textTheme.titleSmall),
          ],
        ),
      ),
    ],
  );
}
