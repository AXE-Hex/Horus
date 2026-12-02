import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/core/i18n/locale_preferences.dart';
import 'package:horus/core/theme/low_performance_provider.dart';
import 'package:horus/core/theme/theme_provider.dart';

import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_bottom_sheet.dart';
import 'package:horus/shared/utils/directional_icons.dart';

part 'settings_screen_sections.dart';
part 'settings_screen_items.dart';
part 'settings_screen_dialogs.dart';
part 'settings_screen_preferences.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadNotificationPref();
  }

  Future<void> _loadNotificationPref() async {
    final prefs = await SharedPreferences.getInstance();
    final val = prefs.getBool('notifications_enabled') ?? true;
    if (mounted) setState(() => _notificationsEnabled = val);
  }

  Future<void> _toggleNotifications(bool val) async {
    HapticFeedback.lightImpact();
    setState(() => _notificationsEnabled = val);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', val);
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = LocaleSettings.currentLocale == AppLocale.ar;

    return HorusPageScaffold(
      appBar: HorusAppBar(title: Text(t.settings.title)),
      body: _buildBody(context, isArabic, false),
    );
  }

  Widget _buildBody(BuildContext context, bool isArabic, bool isGlass) {
    final sections = <(String, IconData, Widget)>[
      (
        t.extracted.account,
        LucideIcons.userCircle,
        _buildAccountSection(context, isArabic, isGlass),
      ),
      (
        t.extracted.notifications,
        LucideIcons.bellRing,
        _buildNotificationsSection(context, isArabic, isGlass),
      ),
      (
        t.extracted.appearance,
        LucideIcons.palette,
        _buildAppearanceSection(context, isArabic, isGlass),
      ),
      (
        t.extracted.language_region,
        LucideIcons.globe,
        _buildLanguageSection(context, isArabic, isGlass),
      ),
      (
        t.extracted.support_feedback,
        LucideIcons.lifeBuoy,
        _buildSupportSection(context, isArabic, isGlass),
      ),
      (
        t.extracted.about,
        LucideIcons.info,
        _buildAboutSection(context, isArabic, isGlass),
      ),
    ];
    return ListView(
      padding: const EdgeInsetsDirectional.only(bottom: 24),
      children: [
        for (final section in sections)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: HorusCard(
              padding: EdgeInsets.zero,
              child: ExpansionTile(
                key: ValueKey(section.$1),
                leading: Icon(
                  section.$2,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(section.$1),
                children: [section.$3],
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.fieldSpacing),
        _buildLogoutButton(context, isArabic, isGlass),
      ],
    );
  }
}
