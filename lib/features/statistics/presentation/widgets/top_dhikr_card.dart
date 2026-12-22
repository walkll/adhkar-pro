import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/hijri_helper.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text.dart';

/// Displays the user's most frequently recited dhikr and its total count.
class TopDhikrCard extends StatelessWidget {
  /// Creates a [TopDhikrCard].
  const TopDhikrCard({
    required this.dhikrText,
    required this.count,
    super.key,
  });

  /// Arabic text of the top dhikr, or `null` when no history exists yet.
  final String? dhikrText;

  /// Cumulative completion count across saved records.
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.workspace_premium_rounded, color: colors.accent),
              const SizedBox(width: AppSpacing.sm),
              const AppText(
                'أكثر ذكر قرأته',
                style: AppTextStyle.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (dhikrText == null || dhikrText!.isEmpty)
            AppText(
              'ابدأ بإتمام أذكارك أو جلسات المسبحة ليظهر هنا أكثر ذكر تواظب عليه.',
              style: AppTextStyle.bodySmall,
              color: colors.textSecondary,
            )
          else ...<Widget>[
            AppText(
              dhikrText!,
              style: AppTextStyle.bodyLarge,
              maxLines: 3,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppText(
              'عدد المرات: ${toArabicIndicNumerals('$count')}',
              style: AppTextStyle.labelSmall,
              color: colors.accent,
              fontWeight: FontWeight.w700,
            ),
          ],
        ],
      ),
    );
  }
}
