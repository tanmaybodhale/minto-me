import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/category_chip.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/skeleton_loader.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../providers/catalog_provider.dart';
import '../widgets/filter_sort_sheet.dart';
import '../widgets/product_card.dart';

/// "Explore Categories" + product grid — covers Product Listing and
/// Search & Filters (FLUTTER_APP_SPEC.md §6). Reused by the Categories tab
/// and the Search screen; [showSearchBar] distinguishes the two contexts.
class ProductListingScreen extends StatefulWidget {
  const ProductListingScreen({super.key, this.showSearchBar = true, this.autofocusSearch = false});

  final bool showSearchBar;
  final bool autofocusSearch;

  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

class _ProductListingScreenState extends State<ProductListingScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 300) {
      context.read<CatalogProvider>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final cart = context.read<CartProvider>();

    return RefreshIndicator(
      onRefresh: catalog.fetchProducts,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          if (widget.showSearchBar)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
                child: TextField(
                  controller: _searchController,
                  autofocus: widget.autofocusSearch,
                  onSubmitted: catalog.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: CategoryChip(
                        label: 'All Items',
                        selected: catalog.filter.category == null,
                        onTap: () => catalog.setCategory(null),
                      ),
                    ),
                    for (final category in catalog.categories)
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: CategoryChip(
                          label: category,
                          selected: catalog.filter.category == category,
                          onTap: () => catalog.setCategory(category),
                          hasDropdown: catalog.subCategoriesFor(category).isNotEmpty,
                        ),
                      ),
                    OutlinedButton.icon(
                      onPressed: () => FilterSortSheet.show(context),
                      icon: const Icon(Icons.tune, size: 16),
                      label: const Text('Filter'),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Text('Fresh for you', style: AppTextStyles.h1()),
                  const SizedBox(width: AppSpacing.sm),
                  if (!catalog.isLoading)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text('${catalog.totalFilteredCount} items', style: AppTextStyles.caption()),
                    ),
                ],
              ),
            ),
          ),
          if (catalog.isLoading && catalog.allProducts.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 0.62,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => const ProductCardSkeleton(),
                  childCount: 6,
                ),
              ),
            )
          else if (catalog.errorMessage != null && catalog.allProducts.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.wifi_off,
                title: 'Could not load products',
                message: catalog.errorMessage,
                actionLabel: 'Retry',
                onAction: catalog.fetchProducts,
              ),
            )
          else if (catalog.visibleProducts.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.search_off,
                title: 'No products found',
                message: catalog.filter.isDefault
                    ? 'Nothing in the catalog yet — check back soon.'
                    : 'Try adjusting your search or filters.',
                actionLabel: catalog.filter.isDefault ? null : 'Clear filters',
                onAction: catalog.filter.isDefault ? null : catalog.clearFilters,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 0.62,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final product = catalog.visibleProducts[index];
                    return ProductCard(
                      product: product,
                      onTap: () => context.push('/product/${product.id}'),
                      onAdd: () {
                        cart.add(product);
                        AppToast.success(context, 'Added to cart!');
                      },
                    );
                  },
                  childCount: catalog.visibleProducts.length,
                ),
              ),
            ),
          if (catalog.hasMore)
            const SliverPadding(
              padding: EdgeInsets.all(AppSpacing.xl),
              sliver: SliverToBoxAdapter(
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
          const SliverPadding(padding: EdgeInsets.only(bottom: AppSpacing.xxl)),
        ],
      ),
    );
  }
}
