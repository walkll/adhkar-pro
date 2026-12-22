import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/hijri_helper.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text.dart';
import '../providers/category_stats_provider.dart';

/// Prominent time-aware quick-access card promoting Morning Adhkar in the
/// morning and Evening Adhkar during the afternoon/evening.
class QuickActionCard extends ConsumerWidget {
  /// Creates a [QuickActionCard].
  const QuickActionCard({
    required this.onOpenCategory,
    super.key,
  });

  /// Invoked with `'morning'` or `'evening'` when the CTA is tapped.
  final ValueChanged<String> onOpenCategory;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recommendMorning = isMorning() || !isEvening();
    final targetSlug = recommendMorning ? 'morning' : 'evening';
    final title = recommendMorning ? 'أذكار الصباح' : 'أذكار المساء';
    final subtitle = recommendMorning
        ? 'حصّن يومك بذكر الله من بعد الفجر حتى الزوال'
        : 'أدِ أذكار المساء للطمأنينة والحفظ حتى الصباح';
    final icon = recommendMorning
        ? Icons.wb_sunny_outlined
        : Icons.nights_stay_outlined;

    final statsAsync = ref.watch(categoryStatsProvider(targetSlug));
    final stats = statsAsync.valueOrNull;
    final progressLabel = stats != null && stats.total > 0
        ? '${toArabicIndicNumerals('${stats.completed}')} / ${toArabicIndicNumerals('${stats.total}')}'
        : null;

    return AppCard(
      onTap: () => onOpenCategory(targetSlug),
      gradient: LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: recommendMorning
            ? const <Color>[AppColors.deepEmerald, AppColors.emeraldLight]
            : const <Color>[Color(0xFF28195E), AppColors.deepEmerald],
      ),
      borderColor: AppColors.gold.withAlpha(90),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, color: AppColors.goldLight, size: 24),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppText(
                  title,
                  style: AppTextStyle.headlineLarge,
                  color: AppColors.bgLight,
                ),
              ),
              if (progressLabel != null)
                AppText(
                  progressLabel,
                  style: AppTextStyle.titleSmall,
                  color: AppColors.goldLight,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppText(
            subtitle,
            style: AppTextStyle.bodySmall,
            color: AppColors.bgLight.withAlpha(220),
          ),
          const SizedBox(height: AppSpacing.lg),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Material(
              color: AppColors.gold,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => onOpenCategory(targetSlug),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      AppText(
                        stats != null && stats.isComplete
                            ? 'أتممت الأذكار — إعادة'
                            : 'ابدأ القراءة الآن',
                        style: AppTextStyle.labelMedium,
                        color: AppColors.emeraldDark,
                        fontWeight: FontWeight.w700,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      const Icon(
                        Icons.arrow_back_rounded,
                        size: 18,
                        color: AppColors.emeraldDark,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
