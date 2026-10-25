import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/features/enrollment/presentation/providers/invoice_provider.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class PaymentScreen extends ConsumerWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(invoiceSummaryProvider);
    final theme = Theme.of(context);

    return HorusPageScaffold(
      maxContentWidth: 760,
      applyPagePadding: false,
      body: summary.when(
        loading: () => const HorusLoadingState(),
        error: (error, stackTrace) => HorusErrorState(
          message: t.enrollment.failed_to_load_invoices,
          onRetry: () => ref.invalidate(invoiceSummaryProvider),
        ),
        data: (value) => CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              leading: IconButton(
                tooltip: t.shared.back,
                onPressed: () => context.backToHorus(),
                icon: const Icon(LucideIcons.arrowLeft),
              ),
              title: Text(t.payment.title),
            ),
            SliverPadding(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 24, 24, 0),
              sliver: SliverToBoxAdapter(
                child: AppCard(
                  variant: AppCardVariant.academic,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.ui.formats.balance_amount(
                          value: (value.totalBalance.toStringAsFixed(
                            2,
                          )).toString(),
                        ),
                        style: theme.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        t.payment.outstanding,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: OutlinedButton.icon(
                          onPressed: () => context.push('/invoices'),
                          icon: const Icon(LucideIcons.receipt),
                          label: Text(t.enrollment.invoices),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 28, 24, 32),
              sliver: SliverList.list(
                children: [
                  Text(t.payment.methods, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 12),
                  _PaymentMethodRow(
                    icon: LucideIcons.creditCard,
                    label: t.payment.credit_debit,
                  ),
                  _PaymentMethodRow(
                    icon: LucideIcons.zap,
                    label: t.payment.fawry,
                  ),
                  _PaymentMethodRow(
                    icon: LucideIcons.landmark,
                    label: t.payment.bank_transfer,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentMethodRow extends StatelessWidget {
  const _PaymentMethodRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(width: 16),
            Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
          ],
        ),
      ),
    );
  }
}
