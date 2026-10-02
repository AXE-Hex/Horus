import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';
import 'package:horus/shared/widgets/app_section_header.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) => HorusPageScaffold(
    maxContentWidth: AppLayout.readingWidth,
    appBar: HorusAppBar(title: Text(t.shared.support)),
    body: ListView(
      children: [
        HorusSectionHeader(title: t.shared.support),
        const SizedBox(height: AppSpacing.sm),
        HorusCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _serviceRow(context, Icons.mail_outline, t.shared.email_support),
              const Divider(height: 1, indent: AppSpacing.huge),
              _serviceRow(
                context,
                Icons.groups_outlined,
                t.shared.student_affairs,
              ),
              const Divider(height: 1, indent: AppSpacing.huge),
              _serviceRow(context, Icons.help_outline, t.shared.financial_aid),
              const Divider(height: 1, indent: AppSpacing.huge),
              _serviceRow(context, Icons.menu_book_outlined, t.shared.library),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        HorusSectionHeader(title: t.shared.contact_us),
        const SizedBox(height: AppSpacing.sm),
        HorusCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _contactRow(
                context,
                Icons.mail_outline,
                t.shared.email_support,
                'support@hue.edu.eg',
              ),
              const Divider(height: 1, indent: AppSpacing.huge),
              _contactRow(
                context,
                Icons.phone_outlined,
                t.shared.call_hotline,
                '19XXX',
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _serviceRow(BuildContext context, IconData icon, String label) =>
      ListTile(
        minVerticalPadding: AppSpacing.sm,
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(label),
      );

  Widget _contactRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) => ListTile(
    minVerticalPadding: AppSpacing.sm,
    leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
    title: Text(label),
    subtitle: Text(value),
  );
}
