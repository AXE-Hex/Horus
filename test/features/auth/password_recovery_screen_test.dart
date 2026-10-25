import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/auth/data/password_recovery_repository.dart';
import 'package:horus/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _RecoveryFixture extends PasswordRecoveryRepository {
  _RecoveryFixture({this.failFirstStart = false})
    : super(
        SupabaseClient(
          'http://localhost:1',
          'anon',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        ),
      );

  int starts = 0;
  final bool failFirstStart;
  @override
  Future<RecoveryTicket> start({
    required String email,
    required String phone,
    required String studentId,
  }) async {
    starts++;
    if (failFirstStart && starts == 1) {
      throw const RecoveryException('unavailable');
    }
    expect(email, 'student@example.invalid');
    expect(phone, '+201111111111');
    expect(studentId, 'STUDENT-1');
    return const RecoveryTicket('request-id', 'secret');
  }
}

void main() {
  testWidgets('invalid identity focuses the first invalid field', (
    tester,
  ) async {
    LocaleSettings.setLocale(AppLocale.en);
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            passwordRecoveryRepositoryProvider.overrideWithValue(
              _RecoveryFixture(),
            ),
          ],
          child: const MaterialApp(home: ForgotPasswordScreen()),
        ),
      ),
    );
    await _tapVisible(tester, find.text(t.auth.recovery.kContinue));
    await tester.pump();
    expect(
      tester
          .widget<TextField>(
            find.widgetWithText(TextField, t.auth.recovery.email),
          )
          .focusNode!
          .hasFocus,
      isTrue,
    );
  });

  testWidgets('network failure keeps identity input and permits retry', (
    tester,
  ) async {
    LocaleSettings.setLocale(AppLocale.en);
    final fixture = _RecoveryFixture(failFirstStart: true);
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            passwordRecoveryRepositoryProvider.overrideWithValue(fixture),
          ],
          child: const MaterialApp(home: ForgotPasswordScreen()),
        ),
      ),
    );
    await tester.enterText(
      find.widgetWithText(TextField, t.auth.recovery.email),
      'student@example.invalid',
    );
    await tester.enterText(
      find.widgetWithText(TextField, t.auth.recovery.phone),
      '+201111111111',
    );
    await tester.enterText(
      find.widgetWithText(TextField, t.auth.recovery.student_id),
      'STUDENT-1',
    );
    await _tapVisible(tester, find.text(t.auth.recovery.kContinue));
    await tester.pumpAndSettle();
    expect(find.text(t.auth.recovery.service_error), findsOneWidget);
    expect(
      tester
          .widget<TextField>(
            find.widgetWithText(TextField, t.auth.recovery.email),
          )
          .controller!
          .text,
      'student@example.invalid',
    );
    await _tapVisible(tester, find.text(t.auth.recovery.kContinue));
    await tester.pumpAndSettle();
    expect(fixture.starts, 2);
    expect(find.text(t.auth.recovery.choose_image), findsOneWidget);
  });

  testWidgets('recovery accepts full email and requires an ID image', (
    tester,
  ) async {
    LocaleSettings.setLocale(AppLocale.en);
    final fixture = _RecoveryFixture();
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            passwordRecoveryRepositoryProvider.overrideWithValue(fixture),
          ],
          child: const MaterialApp(home: ForgotPasswordScreen()),
        ),
      ),
    );
    await tester.enterText(
      find.widgetWithText(TextField, t.auth.recovery.email),
      'student@example.invalid',
    );
    await tester.enterText(
      find.widgetWithText(TextField, t.auth.recovery.phone),
      '+201111111111',
    );
    await tester.enterText(
      find.widgetWithText(TextField, t.auth.recovery.student_id),
      'STUDENT-1',
    );
    await _tapVisible(tester, find.text(t.auth.recovery.kContinue));
    await tester.pumpAndSettle();
    expect(fixture.starts, 1);
    expect(find.text(t.auth.recovery.choose_image), findsOneWidget);
    await _tapVisible(tester, find.text(t.auth.recovery.send_code));
    await tester.pump();
    expect(find.text(t.auth.recovery.missing_image), findsOneWidget);
  });

  testWidgets('image picker failure keeps the recovery step available', (
    tester,
  ) async {
    const channel = MethodChannel('plugins.flutter.io/image_picker');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (_) => throw PlatformException(code: 'picker_unavailable'),
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    LocaleSettings.setLocale(AppLocale.en);
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            passwordRecoveryRepositoryProvider.overrideWithValue(
              _RecoveryFixture(),
            ),
          ],
          child: const MaterialApp(home: ForgotPasswordScreen()),
        ),
      ),
    );
    await tester.enterText(
      find.widgetWithText(TextField, t.auth.recovery.email),
      'student@example.invalid',
    );
    await tester.enterText(
      find.widgetWithText(TextField, t.auth.recovery.phone),
      '+201111111111',
    );
    await tester.enterText(
      find.widgetWithText(TextField, t.auth.recovery.student_id),
      'STUDENT-1',
    );
    await _tapVisible(tester, find.text(t.auth.recovery.kContinue));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text(t.auth.recovery.choose_image));
    await tester.pumpAndSettle();
    expect(find.text(t.auth.recovery.service_error), findsOneWidget);
    expect(find.text(t.auth.recovery.choose_image), findsOneWidget);
  });

  testWidgets('cancelling recovery clears identity fields on return', (
    tester,
  ) async {
    LocaleSettings.setLocale(AppLocale.en);
    final router = GoRouter(
      initialLocation: '/forgot-password',
      routes: [
        GoRoute(
          path: '/forgot-password',
          builder: (_, _) => const ForgotPasswordScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (_, _) => const Text('Login destination'),
        ),
      ],
    );
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            passwordRecoveryRepositoryProvider.overrideWithValue(
              _RecoveryFixture(),
            ),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      ),
    );
    await tester.enterText(
      find.widgetWithText(TextField, t.auth.recovery.email),
      'private@example.invalid',
    );
    await _tapVisible(tester, find.text(t.auth.recovery.cancel));
    await tester.pumpAndSettle();
    expect(find.text('Login destination'), findsOneWidget);
    router.go('/forgot-password');
    await tester.pumpAndSettle();
    final email = tester.widget<TextField>(
      find.widgetWithText(TextField, t.auth.recovery.email),
    );
    expect(email.controller!.text, isEmpty);
    router.dispose();
  });
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}
