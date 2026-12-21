import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/badge_chip.dart';
import '../../domain/entities/product_entity.dart';

/// Matches UI Images/03_product_grid.png exactly: badges over the image,
/// category eyebrow, 2-line name, 1-line description, price row with
/// strike-through MRP, and an "ADD" pill button beside a "⋮" overflow
/// button in the same row (not floating over the image, as the spec's
/// prose approximated it — the screenshot is ground truth here).
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onAdd,
    this.onMore,
  });

  final ProductEntity product;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: CachedNetworkImage(
                    imageUrl: product.image,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(color: AppColors.background),
                    errorWidget: (context, url, error) => Container(
                      color: AppColors.background,
                      child: const Icon(Icons.image_not_supported_outlined, color: AppColors.textSecondary),
                    ),
                  ),
                ),
                if (product.hasDiscount)
                  Positioned(
                    top: AppSpacing.sm,
                    left: AppSpacing.sm,
                    child: BadgeChip.discount('${product.discountPercent}% OFF'),
                  ),
                if (product.isNew)
                  Positioned(
                    top: AppSpacing.sm,
                    right: AppSpacing.sm,
                    child: BadgeChip.newItem(),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.category,
                    style: AppTextStyles.caption(color: AppColors.primary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.name,
                    style: AppTextStyles.h3(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (product.description != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      product.description!,
                      style: AppTextStyles.bodyMedium(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: AppSpacing.xs,
                          children: [
                            if (product.hasDiscount)
                              Text(Formatters.currency(product.mrp), style: AppTextStyles.priceStrike()),
                            Text(Formatters.currency(product.price), style: AppTextStyles.priceLarge()),
                          ],
                        ),
                      ),
                      if (onMore != null)
                        InkWell(
                          onTap: onMore,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(Icons.more_vert, size: 18, color: AppColors.textSecondary),
                          ),
                        ),
                      const SizedBox(width: AppSpacing.xs),
                      _AddButton(onTap: onAdd, enabled: product.inStock),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap, required this.enabled});

  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
        decoration: BoxDecoration(
          color: enabled ? AppColors.primary : AppColors.border,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(
          enabled ? 'ADD' : 'OUT',
          style: AppTextStyles.caption(color: Colors.white).copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
