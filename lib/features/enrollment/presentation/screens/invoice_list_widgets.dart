part of 'invoices_screen.dart';

class _InvoicesList extends ConsumerWidget {
  final bool isArabic;

  const _InvoicesList({required this.isArabic});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoicesAsync = ref.watch(filteredInvoicesProvider);

    return invoicesAsync.when(
      loading: () => const SliverFillRemaining(child: HorusLoadingState()),
      error: (e, _) => SliverFillRemaining(
        child: HorusErrorState(
          message: AppErrorMapper.safeMessage(e),
          onRetry: () => ref.invalidate(filteredInvoicesProvider),
        ),
      ),
      data: (invoices) {
        if (invoices.isEmpty) {
          return SliverFillRemaining(
            child: HorusEmptyState(
              icon: LucideIcons.receipt,
              title: t.enrollment.no_invoices_found,
              subtitle: ref.watch(invoiceFilterProvider) == null
                  ? t.enrollment.your_account_is_clearnno_invoi
                  : null,
            ),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: _InvoiceCard(
                  invoice: invoices[index],
                  isArabic: isArabic,
                ),
              );
            }, childCount: invoices.length),
          ),
        );
      },
    );
  }
}
