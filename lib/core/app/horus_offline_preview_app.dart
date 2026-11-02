import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/shared/layout/horus_auth_layout.dart';

/// Standalone UI preview used only when no Supabase connection is provided.
/// It never creates a Supabase client and cannot authenticate users.
class HorusOfflinePreviewApp extends StatelessWidget {
  const HorusOfflinePreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = TranslationProvider.of(context).locale.flutterLocale;
    final isArabic = locale.languageCode == 'ar';

    return MaterialApp(
      title: 'Horus',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightThemeFor(locale),
      darkTheme: AppTheme.darkThemeFor(locale),
      themeMode: ThemeMode.system,
      locale: locale,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: AppLocaleUtils.supportedLocales,
      home: HorusAuthLayout(
        title: t.auth.experience.sign_in_title,
        description: t.auth.login.subtitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                isArabic
                    ? 'وضع العرض فقط — قاعدة البيانات غير متصلة.'
                    : 'Preview only — database is not connected.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              enabled: false,
              decoration: InputDecoration(
                labelText: t.auth.login.email,
                prefixIcon: const Icon(Icons.alternate_email),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              enabled: false,
              obscureText: true,
              decoration: InputDecoration(
                labelText: t.auth.login.password,
                prefixIcon: const Icon(Icons.lock_outline),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: null,
              child: Text(t.auth.login.submit),
            ),
          ],
        ),
      ),
    );
  }
}
