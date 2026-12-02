part of 'settings_screen.dart';

extension _SettingsScreenPreferences on _SettingsScreenState {
  void _handleLanguageSwitch(BuildContext context, AppLocale nextLocale) {
    if (nextLocale == LocaleSettings.currentLocale) return;
    context.go(
      '/transition',
      extra: {
        'nextPath': '/settings',
        'message': t.settings.messages.changing_language,
        'isRefresh': true,
        'onComplete': () => LocalePreferences.set(nextLocale),
      },
    );
  }

  void _showLanguageSelector(BuildContext context, WidgetRef ref) {
    showHorusBottomSheet<void>(
      context: context,
      builder: (context) => HorusBottomSheet(
        title: Text(t.settings.select_app_language),
        child: ListView(
          shrinkWrap: true,
          children: [
            _buildLanguageItem(context, t.ui.languages.english, AppLocale.en),
            _buildLanguageItem(context, t.ui.languages.arabic, AppLocale.ar),
            _buildLanguageItem(context, t.ui.languages.german, AppLocale.de),
            _buildLanguageItem(context, t.ui.languages.chinese, AppLocale.zh),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageItem(
    BuildContext context,
    String label,
    AppLocale locale,
  ) {
    final isSelected = LocaleSettings.currentLocale == locale;
    return ListTile(
      selected: isSelected,
      leading: Icon(
        isSelected ? Icons.check_circle : Icons.language,
        color: isSelected ? Theme.of(context).colorScheme.primary : null,
      ),
      title: Text(label),
      onTap: () {
        Navigator.pop(context);
        _handleLanguageSwitch(context, locale);
      },
    );
  }

  String _getLanguageName(String code) => switch (code) {
    'ar' => t.ui.languages.arabic,
    'de' => t.ui.languages.german,
    'zh' => t.ui.languages.chinese,
    _ => t.ui.languages.english,
  };
}
