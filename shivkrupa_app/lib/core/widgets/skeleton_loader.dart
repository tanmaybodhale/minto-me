import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../constants/app_radius.dart';
import '../theme/app_colors.dart';

/// Shimmer-wrapped placeholder box for loading states — FLUTTER_APP_SPEC.md §4/§6.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height = 16,
    this.radius = AppRadius.sm,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.border,
      highlightColor: AppColors.surface,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

/// Skeleton placeholder shaped like a product card, for grid loading states.
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: SkeletonBox(height: double.infinity, radius: AppRadius.md),
          ),
          const SizedBox(height: 8),
          const SkeletonBox(height: 12, width: 80),
          const SizedBox(height: 6),
          const SkeletonBox(height: 14),
          const SizedBox(height: 6),
          const SkeletonBox(height: 14, width: 100),
        ],
      ),
    );
  }
}
