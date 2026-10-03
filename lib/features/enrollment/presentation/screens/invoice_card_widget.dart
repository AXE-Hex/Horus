part of 'invoices_screen.dart';

class _InvoiceCard extends ConsumerWidget {
  const _InvoiceCard({required this.invoice, required this.isArabic});

  final Invoice invoice;
  final bool isArabic;

  HorusStatusKind get _statusKind => switch (invoice.status) {
    InvoiceStatus.paid => HorusStatusKind.success,
    InvoiceStatus.unpaid => HorusStatusKind.warning,
    InvoiceStatus.overdue => HorusStatusKind.conflict,
    InvoiceStatus.refunded => HorusStatusKind.info,
    InvoiceStatus.unknown => HorusStatusKind.unavailable,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final semantic = theme.extension<HorusSemanticColors>();
    final dateText = DateFormat(
      t.enrollment.mmm_dd_yyyy,
    ).format(invoice.createdAt);
    final dueDateText = invoice.dueDate == null
        ? null
        : DateFormat(t.enrollment.mmm_dd_yyyy).format(invoice.dueDate!);
    final description = isArabic && invoice.descriptionAr != null
        ? invoice.descriptionAr!
        : invoice.description;

    return AppCard(
      variant: AppCardVariant.academic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                LucideIcons.receipt,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(description, style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      invoice.id,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: HorusStatusChip(
                  label: invoice.status.label,
                  kind: _statusKind,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: AppSpacing.sm,
            spacing: AppSpacing.md,
            children: [
              Text(
                _formatAmount(invoice.amount),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (invoice.semester != null)
                Chip(
                  label: Text(invoice.semester!),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          if (!invoice.isPaid && invoice.paidAmount > 0) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${t.enrollment.remaining}${_formatAmount(invoice.remainingAmount)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: semantic?.warning ?? theme.colorScheme.tertiary,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _InvoiceDate(label: dateText),
              if (dueDateText != null)
                _InvoiceDate(
                  label: '${t.enrollment.due}$dueDateText',
                  isOverdue: invoice.isOverdue,
                ),
            ],
          ),
          if (!invoice.isPaid) ...[
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: OutlinedButton.icon(
                onPressed: () => _showPayDialog(context),
                icon: const Icon(LucideIcons.creditCard),
                label: Text(t.enrollment.pay),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showPayDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        return AlertDialog(
          title: Text(t.enrollment.payment_title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _formatAmount(invoice.remainingAmount),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(invoice.description, style: theme.textTheme.bodyMedium),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(t.shared.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(t.shared.coming_soon)));
              },
              child: Text(t.shared.confirm),
            ),
          ],
        );
      },
    );
  }
}

class _InvoiceDate extends StatelessWidget {
  const _InvoiceDate({required this.label, this.isOverdue = false});

  final String label;
  final bool isOverdue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = theme.extension<HorusSemanticColors>();
    final color = isOverdue
        ? semantic?.danger ?? theme.colorScheme.error
        : theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isOverdue ? LucideIcons.alertCircle : LucideIcons.calendar,
          size: 16,
          color: color,
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(label, style: theme.textTheme.bodySmall?.copyWith(color: color)),
      ],
    );
  }
}
