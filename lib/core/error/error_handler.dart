import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:horus/core/error/app_error_mapper.dart';

class ErrorHandler {
  static void showError(BuildContext context, Object error) {
    final failure = AppErrorMapper.map(error);
    if (kDebugMode) {
      debugPrint('Horus error ${failure.code}: ${failure.cause ?? error}');
    }
    final code = failure.code;
    final message = failure.message;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red.shade900,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            const Icon(Icons.security, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'SYSTEM ALERT: $code',
                    style: TextStyle(
                      color: Colors.redAccent.shade100,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }
}
