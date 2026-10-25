import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/security/axe_fingerprint.dart';
import 'package:flutter/material.dart';
import 'package:horus/shared/widgets/horus_glass_surface.dart';
import 'package:horus/core/theme/low_performance_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/router/app_router.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/core/theme/theme_provider.dart';
import 'package:horus/features/shared/presentation/widgets/liquid_toast_overlay.dart';

class HorusApp extends ConsumerWidget {
  const HorusApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeControllerProvider);
    final visualEffectsEnabled = !ref.watch(lowPerformanceControllerProvider);

    final router = ref.watch(routerProvider);
    final locale = TranslationProvider.of(context).locale.flutterLocale;

    return MaterialApp.router(
      title: t.ui.horus_app.horus,
      theme: AppTheme.lightThemeFor(locale),
      darkTheme: AppTheme.darkThemeFor(locale),
      themeMode: themeMode.value ?? ThemeMode.system,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: AppLocaleUtils.supportedLocales,
      locale: locale,
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();

        return Semantics(
          identifier: Axe.identifier,
          container: true,
          child: HorusVisualEffects(
            enabled: visualEffectsEnabled,
            child: HorusBackdrop(child: LiquidToastOverlay(child: child)),
          ),
        );
      },
    );
  }
}
