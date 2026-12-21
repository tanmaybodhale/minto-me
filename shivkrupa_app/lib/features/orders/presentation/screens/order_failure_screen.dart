import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';

/// Static failure/retry screen — FLUTTER_APP_SPEC.md §9.
class OrderFailureScreen extends StatelessWidget {
  const OrderFailureScreen({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
                child: const Icon(Icons.close, color: Colors.white, size: 48),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Order Failed', style: AppTextStyles.h1()),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message ?? 'Something went wrong while placing your order.',
                style: AppTextStyles.bodyMedium(),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xxxl),
              AppButton(label: 'Try Again', onPressed: () => context.pop()),
            ],
          ),
        ),
      ),
    );
  }
}
