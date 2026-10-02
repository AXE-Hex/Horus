import 'package:flutter/material.dart';

import '../../core/theme/app_layout.dart';
import '../../core/theme/app_spacing.dart';

/// Search input with a consistent leading affordance and accessible clear
/// action. All visible copy is supplied in the active locale by the caller.
class HorusSearchField extends StatelessWidget {
  const HorusSearchField({
    super.key,
    required this.controller,
    required this.label,
    required this.hintText,
    required this.clearLabel,
    this.onChanged,
    this.focusNode,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String label;
  final String hintText;
  final String clearLabel;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;
  final bool enabled;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, child) => TextField(
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: InputDecoration(
            labelText: label,
            hintText: hintText,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: clearLabel,
                    constraints: const BoxConstraints(
                      minWidth: AppLayout.minimumTouchTarget,
                      minHeight: AppLayout.minimumTouchTarget,
                    ),
                    onPressed: enabled
                        ? () {
                            controller.clear();
                            onChanged?.call('');
                          }
                        : null,
                    icon: const Icon(Icons.clear),
                  ),
            contentPadding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.md,
            ),
          ),
        ),
      );
}
