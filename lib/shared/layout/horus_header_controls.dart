import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/i18n/locale_preferences.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/theme_provider.dart';
import 'horus_destination.dart';

enum _HeaderAction { shortcuts, appearance, language, support }

class HorusHeaderControls extends ConsumerWidget {
  const HorusHeaderControls({
    super.key,
    required this.destinations,
    required this.onNavigate,
    required this.compact,
  });
  final List<HorusDestination> destinations;
  final ValueChanged<String> onNavigate;
  final bool compact;

  Future<void> _languages(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    builder: (context) => SafeArea(
      child: RadioGroup<AppLocale>(
        groupValue: LocaleSettings.currentLocale,
        onChanged: (value) async {
          if (value == null) return;
          Navigator.pop(context);
          await LocalePreferences.set(value);
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final locale in AppLocale.values)
              RadioListTile<AppLocale>(
                title: Text(switch (locale) {
                  AppLocale.en => t.onboarding.language.english,
                  AppLocale.ar => t.onboarding.language.arabic,
                  AppLocale.de => t.onboarding.language.german,
                  AppLocale.zh => t.onboarding.language.chinese,
                }),
                value: locale,
              ),
          ],
        ),
      ),
    ),
  );
  Future<void> _shortcuts(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final item in {
            for (final item in destinations) item.route: item,
          }.values)
            ListTile(
              leading: Icon(item.icon),
              title: Text(item.label),
              onTap: () {
                Navigator.pop(context);
                onNavigate(item.route);
              },
            ),
        ],
      ),
    ),
  );
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeControllerProvider).value;
    final dark = mode == null || mode == ThemeMode.system
        ? Theme.of(context).brightness == Brightness.dark
        : mode == ThemeMode.dark;
    Future<void> theme() async {
      await ref.read(themeControllerProvider.future);
      if (!context.mounted) return;
      await ref
          .read(themeControllerProvider.notifier)
          .setTheme(dark ? ThemeMode.light : ThemeMode.dark);
    }

    final labels = {
      _HeaderAction.shortcuts: t.navigation.app_navigation,
      _HeaderAction.appearance: t.onboarding.choose_app_theme,
      _HeaderAction.language: t.extracted.app_language,
      _HeaderAction.support: t.students.support,
    };
    final icons = {
      _HeaderAction.shortcuts: Icons.grid_view_outlined,
      _HeaderAction.appearance: dark
          ? Icons.light_mode_outlined
          : Icons.dark_mode_outlined,
      _HeaderAction.language: Icons.language,
      _HeaderAction.support: Icons.help_outline,
    };
    void action(_HeaderAction value) {
      switch (value) {
        case _HeaderAction.shortcuts:
          _shortcuts(context);
        case _HeaderAction.appearance:
          theme();
        case _HeaderAction.language:
          _languages(context);
        case _HeaderAction.support:
          onNavigate('/support');
      }
    }

    if (compact) {
      return PopupMenuButton<_HeaderAction>(
        key: const ValueKey('horus-header-controls'),
        tooltip: t.navigation.app_navigation,
        icon: const Icon(Icons.grid_view_outlined),
        onSelected: action,
        itemBuilder: (_) => [
          for (final entry in labels.entries)
            PopupMenuItem(
              value: entry.key,
              child: Row(
                children: [
                  Icon(icons[entry.key], size: 20),
                  const SizedBox(width: 12),
                  Flexible(child: Text(entry.value)),
                ],
              ),
            ),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final entry in labels.entries)
          IconButton(
            key: ValueKey('header-${entry.key.name}'),
            tooltip: entry.value,
            icon: Icon(icons[entry.key], size: 21),
            onPressed: () => action(entry.key),
          ),
      ],
    );
  }
}
