import 'package:flutter/material.dart';

import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';

/// Dark rounded pill toast — centered icon + short message, e.g.
/// "✅ Added to cart!". Reusable in place of default SnackBar styling —
/// see FLUTTER_APP_SPEC.md §5.4.
class AppToast {
  const AppToast._();

  static void show(BuildContext context, String message, {bool isError = false}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
        ),
        backgroundColor: isError ? Colors.black87 : const Color(0xFF2A2019),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl, vertical: AppSpacing.xl),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  static void success(BuildContext context, String message) => show(context, '✅ $message');
  static void error(BuildContext context, String message) => show(context, '❌ $message', isError: true);
}
