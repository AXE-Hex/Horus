import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';

class SecurityScreen extends ConsumerWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => HorusPageScaffold(
    maxContentWidth: AppLayout.readingWidth,
    appBar: HorusAppBar(title: Text(t.shared.security)),
    body: ListView(
      children: [
        Text(
          t.shared.authentication,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        HorusCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              SwitchListTile.adaptive(
                value: false,
                onChanged: null,
                secondary: const Icon(Icons.fingerprint),
                title: Text(t.shared.biometric_login),
                subtitle: Text(t.shared.use_fingerprint_or_face_id),
              ),
              const Divider(height: 1, indent: AppSpacing.huge),
              SwitchListTile.adaptive(
                value: false,
                onChanged: null,
                secondary: const Icon(Icons.verified_user_outlined),
                title: Text(t.shared.twofactor_auth),
                subtitle: Text(t.shared.protect_account_with_2fa),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          t.shared.device_management,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        HorusCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.devices_outlined),
                title: Text(t.shared.view_active_sessions),
                subtitle: Text(t.shared.manage_logged_in_devices),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/sessions'),
              ),
              const Divider(height: 1, indent: AppSpacing.huge),
              ListTile(
                leading: const Icon(Icons.key_outlined),
                title: Text(t.shared.change_password),
                subtitle: Text(t.shared.update_your_login_credentials),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/change-password'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
