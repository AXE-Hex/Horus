import 'package:horus/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';

/// Slang flat-map access permits the new locale sources to be generated
/// together with the rest of Horus. Run dart run slang after pulling.
String apText(String key) =>
    (t['academic_projects.$key'] as String?) ?? t.enrollment.error_loading;

bool get apArabic => t.$meta.locale.languageCode == 'ar';

String apDate(BuildContext context, DateTime value) {
  final local = value.toLocal();
  final strings = MaterialLocalizations.of(context);
  return '${strings.formatMediumDate(local)} · '
      '${strings.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
}

bool apScopeReady(WidgetRef ref, AuthenticatedUiScope scope) =>
    ref.read(authenticatedUiScopeProvider) == scope &&
    ref.read(authControllerProvider).isReady;

String apError(Object error) =>
    error is AppException ? error.message : t.enrollment.error_loading;

void apMessage(BuildContext context, String text) {
  ScaffoldMessenger.maybeOf(
    context,
  )?.showSnackBar(SnackBar(content: Text(text)));
}

Future<bool> apConfirm(BuildContext context, String action) async =>
    await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (context) => AlertDialog(
        title: Text(action),
        content: Text(apText('confirm_action')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.common.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.common.confirm),
          ),
        ],
      ),
    ) ??
    false;

class ProjectPanel extends StatelessWidget {
  const ProjectPanel({super.key, required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    ),
  );
}

class ProjectTag extends StatelessWidget {
  const ProjectTag(this.label, {super.key, this.icon});
  final String label;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Chip(
    avatar: icon == null ? null : Icon(icon, size: 16),
    label: Text(label),
    visualDensity: VisualDensity.compact,
  );
}
