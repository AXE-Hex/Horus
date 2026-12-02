import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/features/enrollment/data/models/invoice_models.dart';
import 'package:horus/features/enrollment/presentation/invoice_amount_format.dart';
import 'package:horus/features/enrollment/presentation/providers/invoice_provider.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:horus/shared/widgets/horus_status_chip.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/core/theme/horus_theme_extensions.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:intl/intl.dart';

part 'invoice_summary_widgets.dart';
part 'invoice_actions_widgets.dart';
part 'invoice_list_widgets.dart';
part 'invoice_card_widget.dart';

class InvoicesScreen extends ConsumerWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = t.$meta.locale.languageCode == 'ar';

    final body = CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        _InvoicesAppBar(isArabic: isArabic),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.lg,
              AppSpacing.xxl,
              AppSpacing.lg,
              0,
            ),
            child: const _FinancialSummaryCard(),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.lg,
              AppSpacing.xxl,
              AppSpacing.lg,
              0,
            ),
            child: _QuickActionsRow(),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.lg,
              AppSpacing.xxl,
              AppSpacing.lg,
              0,
            ),
            child: const _FilterTabBar(),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.lg,
              AppSpacing.xxl,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Text(
              t.enrollment.invoices,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),

        _InvoicesList(isArabic: isArabic),

        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxxl)),
      ],
    );

    return HorusPageScaffold(applyPagePadding: false, body: body);
  }
}
