import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/hijri_helper.dart';
import '../../../../core/utils/icon_mapper.dart';
import '../../../../core/widgets/app_text.dart';
import '../../data/models/category_model.dart';
import 'circular_progress_ring.dart';

/// Gradient summary banner rendered at the top of `CategoryScreen` displaying
/// the category icon, Arabic title, circular progress, and Arabic-Indic %.
class CategoryHeader extends StatelessWidget {
  /// Creates a [CategoryHeader].
  const CategoryHeader({
    required this.category,
    required this.completed,
    required this.total,
    super.key,
  });

  /// Category metadata.
  final CategoryModel category;

  /// Number of adhkar completed today inside the category.
  final int completed;

  /// Total adhkar count in the category.
  final int total;

  @override
  Widget build(BuildContext context) {
    final accent = Color(category.colorValue);
    final pct = total <= 0 ? 0 : ((completed / total) * 100).round();
    final completedStr = toArabicIndicNumerals('$completed');
    final totalStr = toArabicIndicNumerals('$total');
    final pctStr = toArabicIndicNumerals('$pct');

    return Container(
      margin: const EdgeInsets.all(AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: AppRadius.xxlBorder,
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: <Color>[
            accent,
            Color.lerp(accent, AppColors.emeraldDark, 0.45) ?? accent,
          ],
        ),
        border: Border.all(color: AppColors.gold.withAlpha(80)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(36),
                    borderRadius: AppRadius.mdBorder,
                  ),
                  child: Icon(
                    iconFromKey(category.iconName),
                    color: AppColors.goldLight,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppText(
                  category.nameAr,
                  style: AppTextStyle.headlineLarge,
                  color: AppColors.bgLight,
                ),
                const SizedBox(height: AppSpacing.xs),
                AppText(
                  'نسبة الإنجاز اليوم: $pctStr٪',
                  style: AppTextStyle.labelMedium,
                  color: AppColors.bgLight.withAlpha(220),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          CircularProgressRing(
            current: completed,
            total: total,
            size: 96,
            strokeWidth: 8,
            trackColor: Colors.white.withAlpha(50),
            activeColors: const <Color>[
              AppColors.goldLight,
              AppColors.gold,
              Colors.white,
            ],
            child: AppText(
              '$completedStr / $totalStr',
              style: AppTextStyle.titleSmall,
              color: AppColors.bgLight,
            ),
          ),
        ],
      ),
    );
  }
}
