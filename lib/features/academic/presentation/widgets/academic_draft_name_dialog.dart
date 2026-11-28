import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';

Future<String?> promptAcademicDraftName(
  BuildContext context, {
  required String fieldLabel,
  required AuthenticatedUiScope scope,
  String? initial,
  String? actionLabel,
}) {
  var name = initial ?? '';
  final action =
      actionLabel ??
      (initial == null
          ? t.course_workspace.new_folder
          : t.course_workspace.rename_draft);
  return showHorusDialog<String>(
    context: context,
    builder: (context) => Consumer(
      builder: (context, ref, _) {
        if (ref.watch(authenticatedUiScopeProvider) != scope ||
            !ref
                .watch(authControllerProvider)
                .hasPermission(RolePermission.uploadMaterials)) {
          return HorusDialog(
            title: Text(action),
            content: Text(t.resource_errors.forbidden),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(t.shared.close),
              ),
            ],
          );
        }
        return StatefulBuilder(
          builder: (context, setState) => HorusDialog(
            title: Text(action),
            content: TextFormField(
              initialValue: initial,
              autofocus: true,
              maxLength: 120,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(labelText: fieldLabel),
              onChanged: (value) => setState(() => name = value.trim()),
              onFieldSubmitted: (_) {
                if (name.isNotEmpty) Navigator.of(context).pop(name);
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(t.shared.cancel),
              ),
              FilledButton(
                onPressed: name.isEmpty
                    ? null
                    : () => Navigator.of(context).pop(name),
                child: Text(action),
              ),
            ],
          ),
        );
      },
    ),
  );
}
