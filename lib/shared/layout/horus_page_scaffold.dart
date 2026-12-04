import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

/// Fluid workspace frame. Reading and form screens opt into an explicit bound.
class HorusPageScaffold extends StatelessWidget {
  const HorusPageScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.maxContentWidth = double.infinity,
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
      builder: (context, constraints) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxContentWidth),
          child: SizedBox(
            width: double.infinity,
            child: applyPagePadding
                ? Padding(
                    padding: AppSpacing.pagePaddingFor(
                      constraints.maxWidth
                          .clamp(0.0, maxContentWidth)
                          .toDouble(),
                    ),
                    child: body,
                  )
                : body,
          ),
        ),
      ),
    ),
  );
}
