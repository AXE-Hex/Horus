import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/enrollment/data/repositories/enrollment_repository.dart';
import 'package:horus/features/enrollment/presentation/screens/invoices_screen.dart';
import 'package:horus/features/enrollment/presentation/screens/payment_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, AuthClientOptions, User;

class _InvoiceIdentity extends AuthController {
  @override
  AuthState build() => AuthState(
    user: User(
      id: 'invoice-student',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-10-26T00:00:00Z',
    ),
    profile: ProfileModel(
      id: 'invoice-student',
      email: 'invoice@example.invalid',
      fullName: 'Invoice Student',
      roles: const [UserRole.student],
      isActive: true,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
  );
}

Future<void> _pumpInvoices(
  WidgetTester tester, {
  String dueDate = '2026-11-17',
  double amount = 1500,
  Widget screen = const InvoicesScreen(),
}) async {
  await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
  final client = (await tester.runAsync(
    () async => SupabaseClient(
      'http://localhost:54321',
      'test-public-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((request) async {
        expect(
          request.method,
          'GET',
          reason: 'Invoices have no payment writer',
        );
        return http.Response(
          jsonEncode([
            {
              'id': 'unpaid-invoice',
              'student_id': 'invoice-student',
              'description': 'Unpaid tuition',
              'currency': 'EGP',
              'status': 'pending',
              'amount': amount,
              'created_at': '2026-10-26T00:00:00Z',
              'due_date': dueDate,
            },
          ]),
          200,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }),
    ),
  ))!;
  addTearDown(() => tester.runAsync(client.dispose));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(_InvoiceIdentity.new),
        enrollmentRepositoryProvider.overrideWithValue(
          EnrollmentRepository(client),
        ),
      ],
      child: TranslationProvider(child: MaterialApp(home: screen)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Tuition Payment uses a direction-aware Back icon in RTL', (
    tester,
  ) async {
    await _pumpInvoices(
      tester,
      screen: const Directionality(
        textDirection: TextDirection.rtl,
        child: PaymentScreen(),
      ),
    );
    final back = find.byType(BackButtonIcon);
    expect(back, findsOneWidget);
    expect(Directionality.of(tester.element(back)), TextDirection.rtl);
  });

  for (final screen in [const InvoicesScreen(), const PaymentScreen()]) {
    testWidgets('${screen.runtimeType} shows grouped amounts with cents', (
      tester,
    ) async {
      await _pumpInvoices(tester, amount: 1500.25, screen: screen);
      expect(find.text('1,500.25 EGP'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Overdue shows pending invoices past their due date', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pumpInvoices(
      tester,
      dueDate: DateTime.now()
          .subtract(const Duration(days: 1))
          .toIso8601String(),
    );
    expect(
      find.text(t.enrollment.summaryoverduecount_overdue(count: 1)),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(ChoiceChip, t.enrollment.overdue));
    await tester.pumpAndSettle();
    expect(find.text('Unpaid tuition'), findsOneWidget);
    expect(find.text(t.enrollment.no_invoices_found), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('invoice due date is separated from its label', (tester) async {
    await _pumpInvoices(tester);
    await tester.scrollUntilVisible(
      find.text('Unpaid tuition'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Due Nov 17, 2026'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'unimplemented payment and export never offer false confirmation',
    (tester) async {
      await _pumpInvoices(tester);
      final download = find.widgetWithText(
        OutlinedButton,
        t.enrollment.download,
      );
      expect(tester.widget<OutlinedButton>(download).onPressed, isNull);
      await tester.scrollUntilVisible(
        find.text('Unpaid tuition'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      final invoicePay = find
          .widgetWithText(OutlinedButton, t.enrollment.pay)
          .last;
      await tester.ensureVisible(invoicePay);
      expect(tester.widget<OutlinedButton>(invoicePay).onPressed, isNull);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text(t.shared.coming_soon), findsWidgets);
      expect(find.text(t.enrollment.preparing_pdf_statement), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('empty paid filter does not claim outstanding account is clear', (
    tester,
  ) async {
    await _pumpInvoices(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, t.enrollment.paid));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(t.enrollment.no_invoices_found),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text(t.enrollment.your_account_is_clearnno_invoi),
      findsNothing,
    );
    expect(find.text(t.enrollment.no_invoices_found), findsOneWidget);
    await tester.scrollUntilVisible(
      find.widgetWithText(ChoiceChip, t.enrollment.all),
      -250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(ChoiceChip, t.enrollment.all));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Unpaid tuition'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Unpaid tuition'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
