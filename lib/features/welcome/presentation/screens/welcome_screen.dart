import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/layout/horus_auth_layout.dart';
import 'package:horus/shared/widgets/app_button.dart';
import 'package:horus/shared/utils/directional_icons.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final profile = auth.isReady ? auth.profile : null;
    final name =
        (t.$meta.locale == AppLocale.ar
                ? profile?.fullNameAr ?? profile?.fullName
                : profile?.fullName)
            ?.trim();
    final personalized = name != null && name.isNotEmpty;
    return HorusAuthLayout(
      title: personalized
          ? t.auth.experience.greeting(name: name)
          : t.auth.experience.welcome_title,
      description: personalized
          ? t.auth.experience.welcome_back_body
          : t.auth.experience.welcome_body,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            child: Column(
              children: [
                _entry(
                  context,
                  Icons.auto_stories_outlined,
                  t.auth.experience.feature_learning,
                ),
                const Divider(height: 28),
                _entry(
                  context,
                  Icons.hub_outlined,
                  t.auth.experience.feature_community,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sectionSpacing),
          AppButton(
            text: auth.isAuthenticated
                ? t.auth.experience.enter_app
                : t.auth.login.submit,
            icon: Icon(directionalArrow(context, forward: true)),
            onPressed: auth.isLoading
                ? null
                : () => context.go(
                    auth.isAuthenticated
                        ? resolveInitialDestination(auth)
                        : '/login',
                  ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (!auth.isAuthenticated)
            AppButton(
              text: t.auth.guest_registration.title,
              variant: AppButtonVariant.secondary,
              onPressed: () => context.push('/guest-registration'),
            ),
        ],
      ),
    );
  }

  Widget _entry(BuildContext context, IconData icon, String title) => Row(
    children: [
      Icon(icon, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: Text(title, style: Theme.of(context).textTheme.bodyMedium),
      ),
    ],
  );
}
