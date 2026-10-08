import 'package:flutter/material.dart';

import '../../core/theme/app_layout.dart';
import '../../core/theme/app_spacing.dart';

/// Page frame for standalone domain destinations with a consistent readable
/// width. Existing pages can migrate incrementally.
class HorusPageScaffold extends StatelessWidget {
  const HorusPageScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.maxContentWidth = AppLayout.pageWidth,
    this.applyPagePadding = true,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final double maxContentWidth;
  final bool applyPagePadding;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: appBar,
    bottomNavigationBar: bottomNavigationBar,
    floatingActionButton: floatingActionButton,
    body: LayoutBuilder(
      builder: (context, constraints) => Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxContentWidth),
          child: SizedBox(
            width: double.infinity,
            child: applyPagePadding
                ? Padding(
                    padding: AppSpacing.pagePaddingFor(constraints.maxWidth),
                    child: body,
                  )
                : body,
          ),
        ),
      ),
    ),
  );
}
