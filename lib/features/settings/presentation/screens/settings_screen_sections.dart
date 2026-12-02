part of 'settings_screen.dart';

extension _SettingsScreenSections on _SettingsScreenState {
  Widget _buildAccountSection(
    BuildContext context,
    bool isArabic,
    bool isGlass,
  ) => HorusCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        _buildSettingItem(
          context: context,
          icon: LucideIcons.userCog,
          title: t.extracted.edit_profile,
          subtitle: t.extracted.update_your_personal_info_and_photo,
          isGlass: false,
          onTap: () => context.push('/profile'),
        ),
        if (canAccessRouteForState(
          '/my-access',
          ref.watch(authControllerProvider),
        )) ...[
          _divider(context),
          _buildSettingItem(
            context: context,
            icon: Icons.verified_user_outlined,
            title: t.access.title,
            subtitle: t.access.subtitle,
            isGlass: false,
            onTap: () {
              if (canAccessRouteForState(
                '/my-access',
                ref.read(authControllerProvider),
              )) {
                context.push('/my-access');
              }
            },
          ),
        ],
        if (canAccessRouteForState(
          '/digital-id',
          ref.watch(authControllerProvider),
        )) ...[
          _divider(context),
          _buildSettingItem(
            context: context,
            icon: Icons.badge_outlined,
            title: t.navigation.digital_id,
            subtitle: t.navigation.digital_id,
            isGlass: false,
            onTap: () {
              if (canAccessRouteForState(
                '/digital-id',
                ref.read(authControllerProvider),
              )) {
                context.push('/digital-id');
              }
            },
          ),
        ],
        if (canAccessRouteForState(
          '/sessions',
          ref.watch(authControllerProvider),
        )) ...[
          _divider(context),
          _buildSettingItem(
            context: context,
            icon: Icons.devices_outlined,
            title: t.shared.sessions_title,
            subtitle: t.shared.device_management,
            isGlass: false,
            onTap: () {
              if (canAccessRouteForState(
                '/sessions',
                ref.read(authControllerProvider),
              )) {
                context.push('/sessions');
              }
            },
          ),
        ],
        _divider(context),
        _buildSettingItem(
          context: context,
          icon: LucideIcons.lockKeyhole,
          title: t.shared.change_password,
          subtitle: t.shared.update_your_login_credentials,
          isGlass: false,
          onTap: () => context.push('/change-password'),
        ),
        _divider(context),
        _buildSettingItem(
          context: context,
          icon: LucideIcons.keyRound,
          title: t.auth.login.forgot_password,
          subtitle: t.shared.update_your_login_credentials,
          isGlass: false,
          onTap: () => context.push('/forgot-password'),
        ),
        _divider(context),
        _buildSettingItem(
          context: context,
          icon: LucideIcons.shield,
          title: t.security.title,
          subtitle: t.shared.device_management,
          isGlass: false,
          onTap: () => context.push('/biometrics'),
        ),
      ],
    ),
  );

  Widget _buildAppearanceSection(
    BuildContext context,
    bool isArabic,
    bool isGlass,
  ) => Consumer(
    builder: (context, ref, _) {
      final mode = ref.watch(themeControllerProvider).value ?? ThemeMode.system;
      return HorusCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            RadioGroup<ThemeMode>(
              groupValue: mode,
              onChanged: (value) {
                if (value != null) {
                  HapticFeedback.selectionClick();
                  ref.read(themeControllerProvider.notifier).setTheme(value);
                }
              },
              child: Column(
                children: [
                  _themeModeOption(
                    ThemeMode.system,
                    t.extracted.system_appearance,
                    Icons.settings_suggest_outlined,
                  ),
                  _divider(context),
                  _themeModeOption(
                    ThemeMode.light,
                    t.onboarding.light_mode,
                    Icons.light_mode_outlined,
                  ),
                  _divider(context),
                  _themeModeOption(
                    ThemeMode.dark,
                    t.onboarding.dark_mode,
                    Icons.dark_mode_outlined,
                  ),
                ],
              ),
            ),
            _divider(context),
            SwitchListTile.adaptive(
              secondary: const Icon(Icons.battery_saver_outlined),
              title: Text(t.extracted.battery_saver_mode),
              subtitle: Text(t.extracted.disable_complex_visual_effects),
              value: ref.watch(lowPerformanceControllerProvider),
              onChanged: (_) {
                HapticFeedback.selectionClick();
                ref.read(lowPerformanceControllerProvider.notifier).toggle();
              },
            ),
          ],
        ),
      );
    },
  );

  Widget _themeModeOption(ThemeMode option, String label, IconData icon) =>
      RadioListTile<ThemeMode>(
        value: option,
        title: Text(label),
        secondary: Icon(icon),
      );

  Widget _buildNotificationsSection(
    BuildContext context,
    bool isArabic,
    bool isGlass,
  ) => HorusCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        _buildSettingItem(
          context: context,
          icon: LucideIcons.bellRing,
          title: t.extracted.app_notifications,
          subtitle: _notificationsEnabled
              ? t.extracted.notifications_are_active
              : t.extracted.notifications_are_off,
          isGlass: false,
          trailing: Switch.adaptive(
            value: _notificationsEnabled,
            onChanged: _toggleNotifications,
          ),
        ),
        _divider(context),
        _buildSettingItem(
          context: context,
          icon: LucideIcons.bell,
          title: t.extracted.notification_center,
          subtitle: t.extracted.view_all_your_notifications,
          isGlass: false,
          onTap: () => context.push('/notifications'),
        ),
        _divider(context),
        _buildSettingItem(
          context: context,
          icon: LucideIcons.bellDot,
          title: t.extracted.test_notification,
          subtitle: t.shared.coming_soon,
          isGlass: false,
          onTap: () => _showTestNotificationMessage(context),
        ),
      ],
    ),
  );

  void _showTestNotificationMessage(BuildContext context) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(t.shared.coming_soon)));
  }

  Widget _buildLanguageSection(
    BuildContext context,
    bool isArabic,
    bool isGlass,
  ) => HorusCard(
    padding: EdgeInsets.zero,
    child: _buildSettingItem(
      context: context,
      icon: LucideIcons.languages,
      title: t.extracted.app_language,
      subtitle: _getLanguageName(LocaleSettings.currentLocale.languageCode),
      isGlass: false,
      onTap: () => _showLanguageSelector(context, ref),
    ),
  );

  Widget _buildSupportSection(
    BuildContext context,
    bool isArabic,
    bool isGlass,
  ) => HorusCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        _buildSettingItem(
          context: context,
          icon: LucideIcons.lifeBuoy,
          title: t.support.title,
          subtitle: t.extracted.how_can_we_help_you,
          isGlass: false,
          onTap: () => context.push('/support'),
        ),
        if (canAccessRouteForState(
          '/tutorials',
          ref.watch(authControllerProvider),
        )) ...[
          _divider(context),
          _buildSettingItem(
            context: context,
            icon: Icons.menu_book_outlined,
            title: t.tutorials.title,
            subtitle: t.tutorials.title,
            isGlass: false,
            onTap: () {
              if (canAccessRouteForState(
                '/tutorials',
                ref.read(authControllerProvider),
              )) {
                context.push('/tutorials');
              }
            },
          ),
        ],
        _divider(context),
        _buildSettingItem(
          context: context,
          icon: LucideIcons.messageSquare,
          title: t.extracted.send_feedback,
          subtitle: t.shared.coming_soon,
          isGlass: false,
          onTap: () => _showFeedbackDialog(context),
        ),
      ],
    ),
  );
}
