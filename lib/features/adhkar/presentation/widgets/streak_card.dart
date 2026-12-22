import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/hijri_helper.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../statistics/presentation/providers/statistics_providers.dart';

/// Displays the user's active daily streak, best streak, and flame emblem.
class StreakCard extends ConsumerWidget {
  /// Creates a [StreakCard].
  const StreakCard({
    super.key,
    this.onTap,
  });

  /// Optional tap callback (e.g. opening the Statistics screen).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final currentAsync = ref.watch(currentStreakProvider);
    final bestAsync = ref.watch(bestStreakProvider);

    return AppCard(
      onTap: onTap,
      child: currentAsync.when(
        loading: () => const Row(
          children: <Widget>[
            AppLoading(width: 48, height: 48, radius: 24),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AppLoading(width: 120, height: 14),
                  SizedBox(height: AppSpacing.sm),
                  AppLoading(width: 80, height: 22),
                ],
              ),
            ),
          ],
        ),
        error: (_, __) => Row(
          children: <Widget>[
            AppIcon(
              Icons.local_fire_department_rounded,
              color: colors.accent,
              backgroundColor: colors.accentSoft,
              containerStyle: AppIconContainerStyle.circle,
            ),
            const SizedBox(width: AppSpacing.md),
            const Expanded(
              child: AppText(
                'سلسلة المواظبة غير متاحة حالياً',
                style: AppTextStyle.bodySmall,
              ),
            ),
          ],
        ),
        data: (currentStreak) {
          final bestStreak = bestAsync.valueOrNull ?? currentStreak;
          final dayLabel = currentStreak == 1 ? 'يوم' : 'أيام';
          final currentDigits = toArabicIndicNumerals('$currentStreak');
          final bestDigits = toArabicIndicNumerals('$bestStreak');

          return Row(
            children: <Widget>[
              AppIcon(
                Icons.local_fire_department_rounded,
                size: 28,
                color: colors.accent,
                backgroundColor: colors.accentSoft,
                containerStyle: AppIconContainerStyle.circle,
                containerSize: 52,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    AppText(
                      'المواظبة الحالية',
                      style: AppTextStyle.labelSmall,
                      color: colors.textSecondary,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppText(
                      '$currentDigits $dayLabel',
                      style: AppTextStyle.headlineMedium,
                      color: colors.textPrimary,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  AppText(
                    'أفضل سلسلة',
                    style: AppTextStyle.labelSmall,
                    color: colors.textSecondary,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  AppText(
                    '$bestDigits يوم',
                    style: AppTextStyle.titleSmall,
                    color: colors.accent,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
