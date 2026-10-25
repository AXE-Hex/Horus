import 'package:horus/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/i18n/locale_preferences.dart';
import 'package:horus/core/theme/low_performance_provider.dart';
import 'package:horus/core/theme/theme_provider.dart';

import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_bottom_sheet.dart';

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
      maxContentWidth: AppLayout.readingWidth,
      appBar: HorusAppBar(title: Text(t.settings.title)),
      body: _buildBody(context, isArabic, false),
    );
  }

  Widget _buildBody(BuildContext context, bool isArabic, bool isGlass) {
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(0, 0, 0, 24),
      children: [
        _buildSectionHeader(t.extracted.account, LucideIcons.userCircle),
        _buildAccountSection(context, isArabic, isGlass),
        const SizedBox(height: 24),
        _buildSectionHeader(t.extracted.appearance, LucideIcons.palette),
        _buildAppearanceSection(context, isArabic, isGlass),
        const SizedBox(height: 24),
        _buildSectionHeader(t.extracted.notifications, LucideIcons.bellRing),
        _buildNotificationsSection(context, isArabic, isGlass),
        const SizedBox(height: 24),
        _buildSectionHeader(t.extracted.language_region, LucideIcons.globe),
        _buildLanguageSection(context, isArabic, isGlass),
        const SizedBox(height: 24),
        _buildSectionHeader(t.extracted.support_feedback, LucideIcons.lifeBuoy),
        _buildSupportSection(context, isArabic, isGlass),
        const SizedBox(height: 24),
        _buildSectionHeader(t.extracted.about, LucideIcons.info),
        _buildAboutSection(context, isArabic, isGlass),
        const SizedBox(height: 32),
        _buildLogoutButton(context, isArabic, isGlass),
      ],
    );
  }
}
