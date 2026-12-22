import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../data/models/category_model.dart';
import 'category_tile.dart';

/// Responsive 2-column grid of adhkar category tiles.
class CategoryGrid extends StatelessWidget {
  /// Creates a [CategoryGrid].
  const CategoryGrid({
    required this.categories,
    required this.onCategoryTap,
    super.key,
  });

  /// Ordered list of categories to display.
  final List<CategoryModel> categories;

  /// Called with the selected category's slug when a tile is tapped.
  final ValueChanged<CategoryModel> onCategoryTap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
        childAspectRatio: 1.08,
      ),
      itemBuilder: (context, index) {
        final category = categories[index];
        return CategoryTile(
          category: category,
          onTap: () => onCategoryTap(category),
        );
      },
    );
  }
}

/// Shimmer placeholder matching [CategoryGrid] geometry while Isar loads.
class CategoryGridSkeleton extends StatelessWidget {
  /// Creates a [CategoryGridSkeleton].
  const CategoryGridSkeleton({super.key, this.itemCount = 6});

  /// Number of skeleton tiles to render.
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
        childAspectRatio: 1.08,
      ),
      itemBuilder: (_, __) => const AppLoading(
        height: 140,
        radius: 20,
      ),
    );
  }
}
