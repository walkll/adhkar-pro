import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/hijri_helper.dart';
import '../../../../core/widgets/app_text.dart';

/// Prominent gradient header card showing current streak, best streak, and a
/// gentle motivational Arabic message.
class StreakDetailCard extends StatelessWidget {
  /// Creates a [StreakDetailCard].
  const StreakDetailCard({
    required this.currentStreak,
    required this.bestStreak,
    super.key,
  });

  /// Active consecutive-day streak.
  final int currentStreak;

  /// Highest streak ever reached.
  final int bestStreak;

  String get _motivation {
    if (currentStreak >= 30) {
      return 'ثباتٌ مبارك؛ داوم على هذا الخير العظيم.';
    }
    if (currentStreak >= 7) {
      return 'ما شاء الله! خطوات ثابتة في ذكر الله.';
    }
    if (currentStreak > 0) {
      return 'بداية طيبة، أتمّ أذكار اليوم لتحافظ على سلسلتك.';
    }
    return 'ابدأ اليوم بأذكار الصباح أو المساء لبناء سلسلتك.';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: AppRadius.xxlBorder,
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: <Color>[AppColors.deepEmerald, AppColors.emeraldDark],
        ),
        border: Border.all(color: AppColors.gold.withAlpha(110)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.local_fire_department_rounded,
                size: 32,
                color: AppColors.goldLight,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    AppText(
                      'سلسلة المواظبة الحالية',
                      style: AppTextStyle.labelSmall,
                      color: AppColors.bgLight.withAlpha(200),
                    ),
                    AppText(
                      '${toArabicIndicNumerals('$currentStreak')} يوم',
                      style: AppTextStyle.displaySmall,
                      color: AppColors.bgLight,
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
                    color: AppColors.bgLight.withAlpha(200),
                  ),
                  AppText(
                    '${toArabicIndicNumerals('$bestStreak')} يوم',
                    style: AppTextStyle.titleLarge,
                    color: AppColors.goldLight,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppText(
            _motivation,
            style: AppTextStyle.bodySmall,
            color: AppColors.bgLight.withAlpha(225),
          ),
        ],
      ),
    );
  }
}
