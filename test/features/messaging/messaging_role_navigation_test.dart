import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/router/app_router.dart';
import 'package:horus/core/navigation/horus_primary_destination.dart';
import 'package:horus/shared/layout/horus_app_shell.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/messaging/presentation/providers/conversation_provider.dart';
import 'package:horus/features/messaging/presentation/screens/conversation_list_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

class _RoleIdentity extends AuthController {
  _RoleIdentity(this.role, this.allowed);
  final UserRole role;
  final bool allowed;
  @override
  AuthState build() => AuthState(
    user: User(
      id: 'role-${role.name}',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-01-01T00:00:00Z',
    ),
    profile: ProfileModel(
      id: 'role-${role.name}',
      email: 'synthetic@example.invalid',
      fullName: 'Synthetic role',
      roles: [role],
      collegeId: 'college',
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    // The connected test independently verifies this RPC-derived projection.
    permissionCodes: allowed ? {'messaging.access'} : {},
  );
}

void main() {
  for (final width in [390.0, 768.0, 1440.0]) {
    testWidgets('all 21 roles respect scoped messaging navigation at $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      for (final role in UserRole.values) {
        final allowed = ![
          UserRole.guest,
          UserRole.parent,
          UserRole.recruiter,
        ].contains(role);
        final container = ProviderContainer(
          overrides: [
            authControllerProvider.overrideWith(
              () => _RoleIdentity(role, allowed),
            ),
            conversationsProvider.overrideWith((ref) async => []),
          ],
        );
        final router = container.read(routerProvider)..go('/university');
        try {
          await tester.pumpWidget(
            TranslationProvider(
              child: UncontrolledProviderScope(
                container: container,
                child: MaterialApp.router(
                  routerConfig: router,
                  theme: AppTheme.darkTheme,
                  locale: const Locale('en'),
                  localizationsDelegates: GlobalMaterialLocalizations.delegates,
                  supportedLocales: AppLocaleUtils.supportedLocales,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          if (role == UserRole.guest) {
            expect(find.byType(HorusAppShell), findsNothing);
            expect(
              router.routeInformationProvider.value.uri.path,
              '/access-pending',
            );
            router.go('/conversations');
            await tester.pumpAndSettle();
            expect(
              router.routeInformationProvider.value.uri.path,
              '/access-pending',
            );
            expect(find.byType(ConversationListScreen), findsNothing);
            expect(tester.takeException(), isNull, reason: role.name);
            await tester.pumpWidget(const SizedBox.shrink());
            continue;
          }
          final shell = tester.widget<HorusAppShell>(
            find.byType(HorusAppShell),
          );
          expect(
            shell.visiblePrimaryDestinations.contains(
              HorusPrimaryDestination.messages,
            ),
            allowed,
            reason:
                'Tablet and desktop menu visibility follows the server capability.',
          );
          final entry = find.byKey(const ValueKey('/conversations'));
          expect(
            entry,
            allowed ? findsOneWidget : findsNothing,
            reason: role.name,
          );
          if (allowed) {
            await tester.ensureVisible(entry);
            await tester.tap(entry);
            await tester.pumpAndSettle();
            expect(
              find.byType(ConversationListScreen),
              findsOneWidget,
              reason: role.name,
            );
            expect(
              router.routeInformationProvider.value.uri.path,
              '/conversations',
            );
          }
          expect(tester.takeException(), isNull, reason: role.name);
          await tester.pumpWidget(const SizedBox.shrink());
        } finally {
          container.dispose();
        }
      }
    });
  }
}
