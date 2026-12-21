import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/tab_navigation_scope.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../cart/presentation/widgets/free_delivery_progress_bar.dart';
import '../../../catalog/presentation/providers/catalog_provider.dart';
import '../widgets/category_scroll_section.dart';
import '../widgets/hero_banner.dart';

/// Home tab — hero banner, free-delivery progress, "Shop by category".
/// Full browsing/search/filters lives on the Categories tab
/// (ProductListingScreen) to avoid duplicating scroll/pagination logic for
/// what the website shows as one continuous page — FLUTTER_APP_SPEC.md §6.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final catalog = context.read<CatalogProvider>();
      if (catalog.allProducts.isEmpty) catalog.fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();

    return RefreshIndicator(
      onRefresh: catalog.fetchProducts,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: HeroBanner(onStartShopping: () => _goToCategories(context)),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: FreeDeliveryProgressBar(),
          ),
          const SizedBox(height: AppSpacing.xxl),
          CategoryScrollSection(
            categories: catalog.categoriesWithSamples,
            onCategoryTap: (category) {
              catalog.setCategory(category);
              _goToCategories(context);
            },
          ),
        ],
      ),
    );
  }

  void _goToCategories(BuildContext context) => TabNavigationScope.of(context)?.call(1);
}
