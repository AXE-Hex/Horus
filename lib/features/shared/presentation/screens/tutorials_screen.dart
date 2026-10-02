import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';

class TutorialsScreen extends StatelessWidget {
  const TutorialsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tutorials = t.$meta.locale.languageCode == 'ar'
        ? const [
            _Tutorial(
              'تصفح النظام',
              'تعلم كيفية العثور على كل شيء في البوابة الجديدة.',
              Icons.explore_outlined,
            ),
            _Tutorial(
              'تخطيط الدرجة العلمية',
              'كيفية استخدام خطة العمل لتتبع درجاتك.',
              Icons.map_outlined,
            ),
            _Tutorial(
              'دليل الدفع الإلكتروني',
              'إرشادات خطوة بخطوة لدفع المصروفات عبر الإنترنت.',
              Icons.payments_outlined,
            ),
          ]
        : const [
            _Tutorial(
              'Navigating Horus',
              'Learn how to find everything in the new portal.',
              Icons.explore_outlined,
            ),
            _Tutorial(
              'Degree Planning',
              'How to use the action plan to track your degree.',
              Icons.map_outlined,
            ),
            _Tutorial(
              'E-Payment Guide',
              'Step-by-step instructions for paying tuition online.',
              Icons.payments_outlined,
            ),
          ];

    return HorusPageScaffold(
      maxContentWidth: AppLayout.readingWidth,
      appBar: HorusAppBar(title: Text(t.shared.tutorials)),
      body: ListView.separated(
        itemCount: tutorials.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          final tutorial = tutorials[index];
          return HorusCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      tutorial.icon,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const Spacer(),
                    Icon(
                      Icons.play_circle_outline,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  tutorial.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  tutorial.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Tutorial {
  const _Tutorial(this.title, this.description, this.icon);
  final String title;
  final String description;
  final IconData icon;
}
