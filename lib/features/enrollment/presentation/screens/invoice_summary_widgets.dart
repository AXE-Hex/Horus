part of 'invoices_screen.dart';

class _InvoicesAppBar extends StatelessWidget {
  const _InvoicesAppBar({required this.isArabic});

  final bool isArabic;

  @override
  Widget build(BuildContext context) => SliverAppBar(
    pinned: true,
    title: Text(t.enrollment.my_invoices),
    centerTitle: true,
    leading: IconButton(
      tooltip: t.shared.back,
      icon: Icon(isArabic ? LucideIcons.arrowRight : LucideIcons.arrowLeft),
      onPressed: () => context.backToHorus(),
    ),
  );
}

class _FinancialSummaryCard extends ConsumerWidget {
  const _FinancialSummaryCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final semantic = theme.extension<HorusSemanticColors>();
    final summaryAsync = ref.watch(invoiceSummaryProvider);

    return summaryAsync.when(
      loading: () => AppCard(
        variant: AppCardVariant.academic,
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xxl),
          child: SizedBox(
            height: 48,
            child: Center(
              child: CircularProgressIndicator(
                semanticsLabel: t.shared.loading,
              ),
            ),
          ),
        ),
      ),
      error: (error, _) => HorusErrorState(
        message: t.enrollment.error_loading_summary,
        onRetry: () => ref.invalidate(invoiceSummaryProvider),
      ),
      data: (summary) => AppCard(
        variant: AppCardVariant.academic,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  LucideIcons.wallet,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    t.enrollment.financial_summary,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (summary.overdueCount > 0)
                  HorusStatusChip(
                    label: t.enrollment.summaryoverduecount_overdue(
                      count: summary.overdueCount,
                    ),
                    kind: HorusStatusKind.conflict,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              _formatAmount(summary.totalBalance),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: summary.totalBalance > 0
                    ? semantic?.danger ?? theme.colorScheme.error
                    : semantic?.success ?? theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              t.enrollment.outstanding_balance,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth =
                    (constraints.maxWidth - 2 * AppSpacing.md) / 3;
                return Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  runSpacing: AppSpacing.md,
                  children: [
                    _MiniStat(
                      width: itemWidth,
                      label: t.enrollment.paid,
                      value: _formatAmount(summary.paidTotal),
                      color: semantic?.success ?? theme.colorScheme.primary,
                    ),
                    _MiniStat(
                      width: itemWidth,
                      label: t.enrollment.total_invoices,
                      value: summary.invoiceCount.toString(),
                      color: theme.colorScheme.primary,
                    ),
                    _MiniStat(
                      width: itemWidth,
                      label: t.enrollment.unpaid,
                      value: summary.unpaidCount.toString(),
                      color: semantic?.warning ?? theme.colorScheme.tertiary,
                    ),
                  ],
                );
              },
            ),
            if (summary.totalBalance > 0) ...[
              const SizedBox(height: AppSpacing.xxl),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => context.push('/payment'),
                  icon: const Icon(LucideIcons.creditCard, size: 18),
                  label: Text(t.enrollment.pay_now),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.width,
    required this.label,
    required this.value,
    required this.color,
  });

  final double width;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

String _formatAmount(double amount) => t.ui.formats.invoice_amount(
  value: (NumberFormat('#,##0', 'en').format(amount)).toString(),
);
