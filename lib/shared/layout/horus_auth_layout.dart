import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/widgets/horus_glass_surface.dart';

/// Shared entry-page composition; authentication state remains with callers.
class HorusAuthLayout extends StatelessWidget {
  const HorusAuthLayout({
    super.key,
    required this.title,
    required this.description,
    required this.child,
    this.onBack,
  });

  final String title;
  final String description;
  final Widget child;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide =
              constraints.maxWidth >= 1080 &&
              constraints.maxHeight >= 640 &&
              MediaQuery.textScalerOf(context).scale(16) <= 24;
          final form = Center(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.all(constraints.maxWidth < 600 ? 20 : 40),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: _content(context),
              ),
            ),
          );
          if (!wide) return form;
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Expanded(flex: 6, child: _AuthArtwork()),
                Expanded(flex: 5, child: form),
              ],
            ),
          );
        },
      ),
    ),
  );

  Widget _content(BuildContext context) {
    final theme = Theme.of(context);
    final motion = HorusVisualEffects.enabledOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: motion ? 0 : 1, end: 1),
      duration: motion ? const Duration(milliseconds: 260) : Duration.zero,
      curve: Curves.easeOutCubic,
      builder: (_, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - value)),
          child: child,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (onBack != null) ...[
                IconButton(
                  onPressed: onBack,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Image.asset(
                theme.brightness == Brightness.dark
                    ? 'assets/images/Logo_dark.png'
                    : 'assets/images/Logo_light.png',
                width: 132,
                height: 62,
                fit: BoxFit.contain,
                semanticLabel: t.ui.welcome.horus_university_egypt,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.secondary,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            title,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            description,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.7,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          child,
          const SizedBox(height: AppSpacing.xxl),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.devices_rounded,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  t.auth.experience.automatic_preferences,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AuthArtwork extends StatelessWidget {
  const _AuthArtwork();

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(32),
    child: Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/HUE1.jpg',
          fit: BoxFit.cover,
          excludeFromSemantics: true,
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.navy900.withValues(alpha: .30),
                AppColors.navy950.withValues(alpha: .96),
              ],
            ),
          ),
        ),
        PositionedDirectional(
          top: 30,
          start: 30,
          child: Image.asset(
            'assets/images/Logo_dark.png',
            width: 150,
            height: 70,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
        ),
        PositionedDirectional(
          end: -80,
          bottom: -110,
          child: IgnorePointer(
            child: Container(
              width: 360,
              height: 360,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.gold500.withValues(alpha: .18),
                  width: 46,
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(36),
          child: Align(
            alignment: AlignmentDirectional.bottomStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.auth.experience.hero_eyebrow,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.gold500,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    t.auth.experience.hero_title,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: AppColors.white,
                      height: 1.4,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    t.auth.experience.hero_body,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.neutral100,
                      height: 1.8,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _artLabel(
                        context,
                        Icons.menu_book_outlined,
                        t.navigation.courses,
                      ),
                      _artLabel(
                        context,
                        Icons.forum_outlined,
                        t.navigation.messages,
                      ),
                      _artLabel(
                        context,
                        Icons.account_balance_outlined,
                        t.home.colleges,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _artLabel(BuildContext context, IconData icon, String label) =>
      DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: .10),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.white.withValues(alpha: .18)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: AppColors.gold500),
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.labelMedium?.copyWith(color: AppColors.white),
              ),
            ],
          ),
        ),
      );
}
