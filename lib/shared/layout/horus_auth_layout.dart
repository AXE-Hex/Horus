import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/theme/app_spacing.dart';

/// Reference-derived entry frame; callers retain authentication and form state.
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final canvas = dark ? AppColors.darkBackground : AppColors.lightBackground;
    final surface = dark ? AppColors.navy900 : AppColors.lightSurface;
    final authTheme = _formTheme(theme);
    return Theme(
      data: authTheme,
      child: Scaffold(
        backgroundColor: canvas,
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                dark ? AppColors.navy900 : AppColors.lightSurface,
                canvas,
              ],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 600;
                final margin = compact ? AppSpacing.lg : AppSpacing.huge;
                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(margin),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: Material(
                            key: const ValueKey('horus-auth-panel'),
                            color: surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppRadius.xxl,
                              ),
                              side: BorderSide(
                                color: authTheme.colorScheme.outlineVariant,
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(
                                compact ? AppSpacing.xl : AppSpacing.xxxl,
                              ),
                              child: _content(context, authTheme),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  ThemeData _formTheme(ThemeData theme) {
    final dark = theme.brightness == Brightness.dark;
    return theme.copyWith(
      colorScheme: theme.colorScheme.copyWith(
        primary: AppColors.gold500,
        onPrimary: AppColors.navy900,
      ),
      textTheme: theme.textTheme.copyWith(
        bodyLarge: theme.textTheme.bodyLarge?.copyWith(fontSize: 14),
        labelLarge: theme.textTheme.labelLarge?.copyWith(fontSize: 13),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold500,
          foregroundColor: AppColors.navy900,
          elevation: 0,
          shadowColor: AppColors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xs),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
        ),
      ),
      inputDecorationTheme: theme.inputDecorationTheme.copyWith(
        fillColor: dark ? AppColors.darkSurface : AppColors.lightBackground,
        filled: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: dark ? AppColors.gold500 : AppColors.gold900,
        ),
      ),
    );
  }

  Widget _content(BuildContext context, ThemeData theme) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.huge),
            child: Image.asset(
              theme.brightness == Brightness.dark
                  ? 'assets/images/Logo_dark.png'
                  : 'assets/images/Logo_light.png',
              width: 136,
              height: 64,
              fit: BoxFit.contain,
              semanticLabel: t.ui.welcome.horus_university_egypt,
            ),
          ),
          if (onBack != null)
            PositionedDirectional(
              start: 0,
              child: IconButton(
                onPressed: onBack,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: const BackButtonIcon(),
              ),
            ),
        ],
      ),
      const SizedBox(height: AppSpacing.xl),
      Semantics(
        header: true,
        child: Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.4,
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      Text(
        description,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          height: 1.6,
        ),
      ),
      const SizedBox(height: AppSpacing.xl),
      child,
      const SizedBox(height: AppSpacing.lg),
      Text(
        t.auth.experience.automatic_preferences,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          height: 1.5,
        ),
      ),
    ],
  );
}
