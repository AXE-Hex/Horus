import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/theme/theme_provider.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';

class ThemeScreen extends ConsumerWidget {
  const ThemeScreen({super.key});

  Future<void> _selectTheme(
    BuildContext context,
    WidgetRef ref,
    ThemeMode mode,
    String message,
  ) async {
    await ref.read(themeControllerProvider.notifier).setTheme(mode);
    if (!context.mounted) return;
    context.go(
      '/transition',
      extra: {'nextPath': '/login', 'message': message, 'onComplete': null},
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeControllerProvider).value ?? ThemeMode.system;
    final choices = <(ThemeMode, String, IconData)>[
      (
        ThemeMode.system,
        t.extracted.system_appearance,
        Icons.settings_suggest_outlined,
      ),
      (ThemeMode.light, t.onboarding.light_mode, Icons.light_mode_outlined),
      (ThemeMode.dark, t.onboarding.dark_mode, Icons.dark_mode_outlined),
    ];
    return HorusPageScaffold(
      maxContentWidth: AppLayout.formWidth,
      appBar: HorusAppBar(
        title: Text(t.onboarding.choose_app_theme),
        leading: IconButton(
          tooltip: t.common.back,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/language-selection'),
        ),
      ),
      body: HorusCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (var index = 0; index < choices.length; index++) ...[
              if (index > 0) const Divider(height: 1, indent: AppSpacing.huge),
              ListTile(
                leading: Icon(choices[index].$3),
                title: Text(choices[index].$2),
                selected: mode == choices[index].$1,
                trailing: mode == choices[index].$1
                    ? Icon(
                        Icons.check_circle,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : null,
                onTap: () {
                  HapticFeedback.selectionClick();
                  _selectTheme(
                    context,
                    ref,
                    choices[index].$1,
                    choices[index].$2,
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
