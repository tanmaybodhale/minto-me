import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../domain/entities/catalog_filter.dart';
import '../providers/catalog_provider.dart';

/// Sort (price asc/desc, newest), price range, and brand filter —
/// FLUTTER_APP_SPEC.md §6 (Search & Filters).
class FilterSortSheet extends StatefulWidget {
  const FilterSortSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const FilterSortSheet(),
    );
  }

  @override
  State<FilterSortSheet> createState() => _FilterSortSheetState();
}

class _FilterSortSheetState extends State<FilterSortSheet> {
  late SortOption _sort;
  late RangeValues _priceRange;
  String? _brand;
  late num _minBound;
  late num _maxBound;

  @override
  void initState() {
    super.initState();
    final catalog = context.read<CatalogProvider>();
    final filter = catalog.filter;
    final (min, max) = catalog.priceBounds;
    _minBound = min;
    _maxBound = max > min ? max : min + 1;
    _sort = filter.sort;
    _brand = filter.brand;
    _priceRange = RangeValues(
      (filter.minPrice ?? _minBound).toDouble(),
      (filter.maxPrice ?? _maxBound).toDouble(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final brands = catalog.brands;

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.xl,
          right: AppSpacing.xl,
          top: AppSpacing.xl,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sort & Filter', style: AppTextStyles.h1()),
            const SizedBox(height: AppSpacing.xl),
            Text('Sort by', style: AppTextStyles.h3()),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                _sortChip('Relevance', SortOption.relevance),
                _sortChip('Price: Low to High', SortOption.priceLowToHigh),
                _sortChip('Price: High to Low', SortOption.priceHighToLow),
                _sortChip('Newest', SortOption.newest),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('Price Range', style: AppTextStyles.h3()),
            RangeSlider(
              values: _priceRange,
              min: _minBound.toDouble(),
              max: _maxBound.toDouble(),
              activeColor: AppColors.primary,
              labels: RangeLabels(
                Formatters.currency(_priceRange.start),
                Formatters.currency(_priceRange.end),
              ),
              onChanged: (values) => setState(() => _priceRange = values),
            ),
            if (brands.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text('Brand', style: AppTextStyles.h3()),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _brand == null,
                    onSelected: (_) => setState(() => _brand = null),
                  ),
                  ...brands.map((b) => ChoiceChip(
                        label: Text(b),
                        selected: _brand == b,
                        onSelected: (_) => setState(() => _brand = b),
                      )),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.xxl),
            AppButton(
              label: 'Apply Filters',
              onPressed: () {
                catalog.updateFilter((f) => f.copyWith(
                      sort: _sort,
                      minPrice: _priceRange.start,
                      maxPrice: _priceRange.end,
                      brand: _brand,
                      clearBrand: _brand == null,
                    ));
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _sortChip(String label, SortOption option) {
    return ChoiceChip(
      label: Text(label),
      selected: _sort == option,
      onSelected: (_) => setState(() => _sort = option),
    );
  }
}
