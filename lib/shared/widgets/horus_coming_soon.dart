import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';

/// A single overlay avoids duplicate snackbars in nested workspace scaffolds.
Future<void> showHorusComingSoon(
  BuildContext context, {
  required String feature,
}) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: Text(feature),
    content: Text(t.shared.coming_soon),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(t.shared.close),
      ),
    ],
  ),
);
