import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

class RouteDataScreen<T extends Object> extends StatelessWidget {
  const RouteDataScreen({
    super.key,
    required this.resource,
    required this.onRetry,
    required this.builder,
  });

  final AsyncValue<T?> resource;
  final VoidCallback onRetry;
  final Widget Function(T) builder;

  Widget _statusPage(Widget content, String title) => HorusPageScaffold(
    appBar: HorusAppBar(
      title: Text(title),
      leading: Builder(
        builder: (context) =>
            BackButton(onPressed: () => context.backToHorus()),
      ),
    ),
    body: content,
  );

  @override
  Widget build(BuildContext context) => resource.when(
    skipLoadingOnRefresh: false,
    skipLoadingOnReload: false,
    loading: () => _statusPage(const HorusLoadingState(), t.academic.loading),
    error: (_, _) => _statusPage(
      HorusErrorState(message: t.academic.error, onRetry: onRetry),
      t.academic.error,
    ),
    data: (record) => record == null
        ? _statusPage(
            HorusEmptyState(
              icon: Icons.link_off_outlined,
              title: t.academic.no_data,
            ),
            t.academic.no_data,
          )
        : builder(record),
  );
}
