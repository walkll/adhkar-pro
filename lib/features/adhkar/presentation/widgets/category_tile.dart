import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/hijri_helper.dart';
import '../../../../core/utils/icon_mapper.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_text.dart';
import '../../data/models/category_model.dart';
import '../providers/category_stats_provider.dart';

/// Compact tile representing a single adhkar category inside [CategoryGrid].
class CategoryTile extends ConsumerWidget {
  /// Creates a [CategoryTile].
  const CategoryTile({
    required this.category,
    required this.onTap,
    super.key,
  });

  /// Category metadata loaded from Isar.
  final CategoryModel category;

  /// Callback fired when the tile is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final accent = Color(category.colorValue);
    final statsAsync = ref.watch(categoryStatsProvider(category.slug));
    final stats = statsAsync.valueOrNull;

    final subtitle = stats != null && stats.total > 0
        ? '${toArabicIndicNumerals('${stats.completed}')} / ${toArabicIndicNumerals('${stats.total}')}'
        : '...';

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              AppIcon(
                iconFromKey(category.iconName),
                color: accent,
                backgroundColor: accent.withAlpha(30),
                containerStyle: AppIconContainerStyle.square,
                containerSize: 42,
              ),
              if (stats != null && stats.isComplete)
                Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: colors.success,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AppText(
                category.nameAr,
                style: AppTextStyle.titleSmall,
                maxLines: 1,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppText(
                subtitle,
                style: AppTextStyle.labelSmall,
                color: colors.textSecondary,
              ),
              const SizedBox(height: AppSpacing.sm),
              ClipRRect(
                borderRadius: AppRadius.pillBorder,
                child: LinearProgressIndicator(
                  value: stats?.progress ?? 0,
                  minHeight: 4,
                  backgroundColor: colors.surfaceSubtle,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    stats != null && stats.isComplete ? colors.success : accent,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
