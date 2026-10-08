import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';

class LanguageScreen extends ConsumerStatefulWidget {
  const LanguageScreen({super.key});

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  Future<void> _navigateToNext({Locale? newLocale}) async {
    if (newLocale != null) {
      LocaleSettings.setLocale(
        AppLocale.values.firstWhere(
          (locale) => locale.languageCode == newLocale.languageCode,
        ),
      );
    }
    if (!mounted) return;

    final message = switch (newLocale?.languageCode ??
        LocaleSettings.currentLocale.languageCode) {
      'ar' => 'جاري التحويل للعربية...',
      'de' => 'Wechsel zu Deutsch...',
      'zh' => '正在切换到中文...',
      _ => 'Switching to English...',
    };
    context.go(
      '/transition',
      extra: {
        'nextPath': '/theme-selection',
        'message': message,
        'newLocale': null,
        'onComplete': null,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = LocaleSettings.currentLocale;
    final choices = <(String, AppLocale)>[
      ('English', AppLocale.en),
      ('العربية', AppLocale.ar),
      (t.settings.deutsch, AppLocale.de),
      (t.settings.dynamic_val, AppLocale.zh),
    ];
    return HorusPageScaffold(
      maxContentWidth: AppLayout.formWidth,
      appBar: HorusAppBar(title: Text(t.onboarding.choose_language)),
      body: ListView(
        children: [
          HorusCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var index = 0; index < choices.length; index++) ...[
                  if (index > 0)
                    const Divider(height: 1, indent: AppSpacing.huge),
                  ListTile(
                    title: Text(choices[index].$1),
                    selected: current == choices[index].$2,
                    trailing: current == choices[index].$2
                        ? Icon(
                            Icons.check_circle,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    onTap: () => _navigateToNext(
                      newLocale: Locale(choices[index].$2.languageCode),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
