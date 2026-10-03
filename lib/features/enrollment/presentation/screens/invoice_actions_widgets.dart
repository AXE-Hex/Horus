part of 'invoices_screen.dart';

class _QuickActionsRow extends ConsumerWidget {
  const _QuickActionsRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = [
      _InvoiceQuickAction(
        icon: LucideIcons.creditCard,
        label: t.enrollment.pay,
        onTap: () => context.push('/payment'),
      ),
      _InvoiceQuickAction(
        icon: LucideIcons.fileDown,
        label: t.enrollment.download,
        onTap: () => _showDownloadSnack(context),
      ),
      _InvoiceQuickAction(
        icon: LucideIcons.history,
        label: t.enrollment.history,
        onTap: () => ref
            .read(invoiceFilterProvider.notifier)
            .setFilter(InvoiceStatus.paid),
      ),
      _InvoiceQuickAction(
        icon: LucideIcons.helpCircle,
        label: t.enrollment.help,
        onTap: () => context.push('/support'),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - AppSpacing.md) / 2;
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: actions
              .map((action) => SizedBox(width: itemWidth, child: action))
              .toList(),
        );
      },
    );
  }

  void _showDownloadSnack(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t.enrollment.preparing_pdf_statement),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _InvoiceQuickAction extends StatelessWidget {
  const _InvoiceQuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onTap,
    icon: Icon(icon),
    label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 48),
      alignment: AlignmentDirectional.centerStart,
    ),
  );
}

class _FilterTabBar extends ConsumerWidget {
  const _FilterTabBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(invoiceFilterProvider);
    final tabs = [
      (value: null, label: t.enrollment.all),
      (value: InvoiceStatus.unpaid, label: t.enrollment.unpaid),
      (value: InvoiceStatus.paid, label: t.enrollment.paid),
      (value: InvoiceStatus.overdue, label: t.enrollment.overdue),
    ];

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final tab in tabs)
          ChoiceChip(
            label: Text(tab.label),
            selected: selected == tab.value,
            onSelected: (_) =>
                ref.read(invoiceFilterProvider.notifier).setFilter(tab.value),
          ),
      ],
    );
  }
}
