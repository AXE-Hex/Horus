part of 'settings_screen.dart';

extension _SettingsScreenItems on _SettingsScreenState {
  Widget _buildAboutSection(
    BuildContext context,
    bool isArabic,
    bool isGlass,
  ) => HorusCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        _buildSettingItem(
          context: context,
          icon: LucideIcons.info,
          title: t.extracted.about_app,
          subtitle: t.extracted.version_details_and_developer_info,
          isGlass: false,
          onTap: () => context.push('/about'),
        ),
        _divider(context),
        _buildSettingItem(
          context: context,
          icon: LucideIcons.shieldAlert,
          title: t.extracted.privacy_policy,
          subtitle: t.extracted.terms_and_rules_for_data_usage,
          isGlass: false,
          onTap: () => context.push('/privacy-policy'),
        ),
      ],
    ),
  );

  Widget _buildLogoutButton(
    BuildContext context,
    bool isArabic,
    bool isGlass,
  ) => OutlinedButton.icon(
    onPressed: () async {
      HapticFeedback.selectionClick();
      await ref.read(authControllerProvider.notifier).signOut();
      if (context.mounted) context.go('/login');
    },
    icon: const Icon(Icons.logout),
    label: Text(t.extracted.log_out),
    style: OutlinedButton.styleFrom(
      foregroundColor: Theme.of(context).colorScheme.error,
      minimumSize: const Size.fromHeight(48),
    ),
  );

  Widget _buildSettingItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required bool isGlass,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) => ListTile(
    minVerticalPadding: AppSpacing.sm,
    leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
    title: Text(title),
    subtitle: subtitle == null ? null : Text(subtitle),
    trailing:
        trailing ??
        (onTap == null
            ? null
            : Icon(directionalChevron(context, forward: true))),
    onTap: onTap,
  );

  Widget _divider(BuildContext context) => const Divider(height: 1, indent: 56);
}
