import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart' show SignOutScope;

import '../feed/support/feed_test_backend.dart';

class _RecoveryBackend extends FeedTestBackend {
  final resetStarted = Completer<void>();
  final finishReset = Completer<void>();
  int logouts = 0;

  @override
  Future<http.Response> respond(http.Request request) async {
    if (request.url.path.endsWith('/logout')) {
      logouts++;
      return http.Response('', 204, request: request);
    }
    if (!request.url.path.endsWith('/password-recovery')) {
      return super.respond(request);
    }
    final action = jsonDecode(request.body)['action'];
    if (action == 'reset') {
      resetStarted.complete();
      await finishReset.future;
    }
    final body = switch (action) {
      'start' => {'id': 'fixture-request', 'ticket': 'fixture-ticket'},
      'verify' => {'resetTicket': 'fixture-reset'},
      _ => {'ok': true},
    };
    return http.Response(
      jsonEncode(body),
      200,
      request: request,
      headers: {'content-type': 'application/json'},
    );
  }
}

Future<void> _tap(WidgetTester tester, String label) async {
  final button = find.text(label).last;
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await _waitForIdle(tester);
}

Future<void> _waitForIdle(WidgetTester tester) async {
  final deadline = Stopwatch()..start();
  do {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  } while (find.byType(CircularProgressIndicator).evaluate().isNotEmpty &&
      deadline.elapsed < const Duration(seconds: 10));
  expect(find.byType(CircularProgressIndicator), findsNothing);
  await tester.pumpAndSettle();
}

void main() {
  for (final identity in ['same', 'switched', 'signedOut']) {
    final switchAccount = identity == 'switched';
    testWidgets(
      'password reset completion preserves the $identity account context',
      (tester) async {
        await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
        final backend = _RecoveryBackend();
        final client = (await tester.runAsync(
          () async => backend.createClient(),
        ))!;
        final container = (await tester.runAsync(
          () => feedTestContainer(client),
        ))!;
        final identitySubscription = container.listen(
          authControllerProvider,
          (_, _) {},
        );
        var fixtureClosed = false;
        Future<void> closeFixture() async {
          if (fixtureClosed) return;
          fixtureClosed = true;
          if (!backend.finishReset.isCompleted) backend.finishReset.complete();
          await tester.pumpWidget(const SizedBox.shrink());
          identitySubscription.close();
          container.dispose();
          await tester.runAsync(() async {
            await client.removeAllChannels();
            await client.dispose();
          });
        }

        addTearDown(closeFixture);
        if (identity == 'signedOut') {
          await tester.runAsync(
            () => client.auth.signOut(scope: SignOutScope.local),
          );
          await tester.pump();
          expect(container.read(authControllerProvider).user, isNull);
        }
        final logoutsBeforeReset = backend.logouts;
        final temporary = (await tester.runAsync(
          () => Directory.systemTemp.createTemp('horus-recovery-identity-'),
        ))!;
        final imagePath = '${temporary.path}/identity.png';
        await tester.runAsync(
          () => File(
            'assets/images/faculty-medicine-university-horus.png',
          ).copy(imagePath),
        );
        const channel = MethodChannel('plugins.flutter.io/image_picker');
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          (call) async => imagePath,
        );
        addTearDown(() async {
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            channel,
            null,
          );
          await tester.runAsync(() => temporary.delete(recursive: true));
        });
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TranslationProvider(
              child: const MaterialApp(home: ForgotPasswordScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        for (final (label, input) in [
          (t.auth.recovery.email, 'student@example.invalid'),
          (t.auth.recovery.phone, '+201111111111'),
          (t.auth.recovery.student_id, 'STUDENT-1'),
        ]) {
          await tester.enterText(find.widgetWithText(TextField, label), input);
        }
        await _tap(tester, t.auth.recovery.kContinue);
        await _tap(tester, t.auth.recovery.choose_image);
        await _tap(tester, t.auth.recovery.send_code);
        await tester.enterText(
          find.widgetWithText(TextField, t.auth.recovery.code),
          '123456',
        );
        await _tap(tester, t.auth.recovery.verify);
        await tester.enterText(
          find.widgetWithText(TextField, t.auth.recovery.password),
          'ExamplePass1!',
        );
        await tester.enterText(
          find.widgetWithText(TextField, t.auth.recovery.confirm_password),
          'ExamplePass1!',
        );
        final reset = find.text(t.auth.recovery.set_password);
        await tester.ensureVisible(reset);
        await tester.pumpAndSettle();
        await tester.tap(reset);
        await tester.pump();
        final resetDeadline = Stopwatch()..start();
        while (!backend.resetStarted.isCompleted &&
            resetDeadline.elapsed < const Duration(seconds: 10)) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pump();
        }
        expect(
          backend.resetStarted.isCompleted,
          isTrue,
          reason: 'Real recovery request must reach the transport boundary',
        );
        if (switchAccount) {
          await tester.runAsync(() async {
            await recoverFeedUser(client, secondFeedUser);
            await waitForFeedIdentity(container, secondFeedUser);
          });
        }
        backend.finishReset.complete();
        await _waitForIdle(tester);
        expect(
          backend.logouts - logoutsBeforeReset,
          identity == 'same' ? 1 : 0,
        );
        expect(
          container.read(authControllerProvider).user?.id,
          switchAccount ? secondFeedUser : null,
        );
        expect(find.text(t.auth.recovery.success_title), findsOneWidget);
        expect(tester.takeException(), isNull);
        // Flutter checks pending timers before addTearDown callbacks run.
        await closeFixture();
        expect(client.getChannels(), isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
