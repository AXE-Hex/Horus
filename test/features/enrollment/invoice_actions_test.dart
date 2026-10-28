import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/enrollment/data/repositories/enrollment_repository.dart';
import 'package:horus/features/enrollment/presentation/screens/invoices_screen.dart';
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

Future<void> _pumpInvoices(WidgetTester tester) async {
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
              'amount': 1500,
              'created_at': '2026-10-26T00:00:00Z',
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
      child: TranslationProvider(
        child: const MaterialApp(home: InvoicesScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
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
