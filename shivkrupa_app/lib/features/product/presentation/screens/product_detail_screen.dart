import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/badge_chip.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../catalog/domain/entities/product_entity.dart';
import '../../../catalog/presentation/widgets/product_card.dart';
import '../../../wishlist/presentation/providers/wishlist_provider.dart';
import '../providers/product_detail_provider.dart';

/// Matches UI Images/04_product_detail.png: pinch-zoom image, badges,
/// breadcrumb, price/stock, quantity stepper, related products carousel.
/// FLUTTER_APP_SPEC.md §6 (Product Detail).
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;
  bool _descriptionExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductDetailProvider>().load(widget.productId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProductDetailProvider>();
    final product = state.product;

    return Scaffold(
      appBar: AppBar(
        title: Text(product?.name ?? ''),
        actions: [
          if (product != null)
            IconButton(
              icon: const Icon(Icons.share_outlined),
              onPressed: () => Share.share('Check out ${product.name} on Shivkrupa Emporium!'),
            ),
        ],
      ),
      body: state.isLoading && product == null
          ? const Center(child: CircularProgressIndicator())
          : product == null
              ? Center(child: Text(state.errorMessage ?? 'Product not found'))
              : _buildContent(context, product, state),
    );
  }

  Widget _buildContent(BuildContext context, ProductEntity product, ProductDetailProvider state) {
    final wishlist = context.watch<WishlistProvider>();
    final auth = context.watch<AuthProvider>();
    final cart = context.read<CartProvider>();
    final isWishlisted = wishlist.isWishlisted(product.id);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Stack(
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: InteractiveViewer(
                  maxScale: 4,
                  child: CachedNetworkImage(
                    imageUrl: product.allImages.first,
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => Container(
                      color: AppColors.background,
                      child: const Icon(Icons.image_not_supported_outlined, size: 48),
                    ),
                  ),
                ),
              ),
            ),
            if (product.hasDiscount)
              Positioned(top: AppSpacing.sm, left: AppSpacing.sm, child: BadgeChip.discount('${product.discountPercent}% OFF')),
            if (product.isNew)
              Positioned(top: AppSpacing.sm, right: AppSpacing.sm, child: BadgeChip.newItem()),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: Text(
                [product.category, if (product.subCategory != null) product.subCategory, '· ${product.unit}']
                    .join(' > '),
                style: AppTextStyles.caption(color: AppColors.primary),
              ),
            ),
            if (auth.isAuthenticated)
              IconButton(
                icon: Icon(
                  isWishlisted ? Icons.favorite : Icons.favorite_border,
                  color: isWishlisted ? AppColors.primary : AppColors.textSecondary,
                ),
                onPressed: () => wishlist.toggle(uid: auth.user!.uid, productId: product.id),
              ),
          ],
        ),
        Text(product.name, style: AppTextStyles.h1()),
        if (product.brand != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Chip(label: Text(product.brand!), visualDensity: VisualDensity.compact),
        ],
        const SizedBox(height: AppSpacing.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(Formatters.currency(product.price), style: AppTextStyles.priceLarge()),
            const SizedBox(width: AppSpacing.sm),
            if (product.hasDiscount) ...[
              Text(Formatters.currency(product.mrp), style: AppTextStyles.priceStrike()),
              const SizedBox(width: AppSpacing.sm),
              BadgeChip.discount('${product.discountPercent}% OFF'),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            if (product.inStock) BadgeChip.inStock() else BadgeChip(label: 'Out of Stock', color: AppColors.error, filled: false),
            const SizedBox(width: AppSpacing.sm),
            Icon(Icons.inventory_2_outlined, size: 14, color: AppColors.textSecondary),
            const SizedBox(width: 4),
            Text(product.unit, style: AppTextStyles.bodyMedium()),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        if (product.description != null) ...[
          Text(
            product.description!,
            style: AppTextStyles.bodyMedium(color: AppColors.textPrimary),
            maxLines: _descriptionExpanded ? null : 3,
            overflow: _descriptionExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
          ),
          TextButton(
            onPressed: () => setState(() => _descriptionExpanded = !_descriptionExpanded),
            style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
            child: Text(_descriptionExpanded ? 'Show less' : 'Read more'),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        Row(
          children: [
            _QuantityStepper(
              quantity: _quantity,
              onDecrement: () => setState(() => _quantity = (_quantity - 1).clamp(1, 99)),
              onIncrement: () => setState(() => _quantity = (_quantity + 1).clamp(1, 99)),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: AppButton(
                label: 'Add to Cart',
                onPressed: product.inStock
                    ? () {
                        cart.add(product, quantity: _quantity);
                        AppToast.success(context, 'Added to cart!');
                      }
                    : null,
              ),
            ),
          ],
        ),
        if (state.related.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xxxl),
          Text('People also buy', style: AppTextStyles.h1()),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 280,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: state.related.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
              itemBuilder: (context, index) {
                final related = state.related[index];
                return SizedBox(
                  width: 170,
                  child: ProductCard(
                    product: related,
                    onTap: () => context.push('/product/${related.id}'),
                    onAdd: () {
                      cart.add(related);
                      AppToast.success(context, 'Added to cart!');
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({required this.quantity, required this.onDecrement, required this.onIncrement});

  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(onTap: onDecrement, child: const Padding(padding: EdgeInsets.all(AppSpacing.sm), child: Icon(Icons.remove, size: 16, color: Colors.white))),
          Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm), child: Text('$quantity', style: AppTextStyles.button())),
          InkWell(onTap: onIncrement, child: const Padding(padding: EdgeInsets.all(AppSpacing.sm), child: Icon(Icons.add, size: 16, color: Colors.white))),
        ],
      ),
    );
  }
}
