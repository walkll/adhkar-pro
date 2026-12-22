import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text.dart';
import '../../data/models/daily_stats_model.dart';

/// 30-day contribution-style heatmap rendered as a 7-column grid with legend.
class MonthlyHeatmap extends StatelessWidget {
  /// Creates a [MonthlyHeatmap].
  const MonthlyHeatmap({
    required this.days,
    super.key,
  });

  /// Last 30 days of aggregated statistics.
  final List<DailyStatsModel> days;

  Color _cellColor(int score, AppColorsExtension colors) {
    if (score == 0) {
      return colors.surfaceSubtle;
    }
    if (score <= 3) {
      return AppColors.deepEmerald.withAlpha(80);
    }
    if (score <= 10) {
      return AppColors.deepEmerald.withAlpha(160);
    }
    return AppColors.deepEmerald;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const AppText(
            'خريطة الالتزام (آخر 30 يوماً)',
            style: AppTextStyle.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: days.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: AppSpacing.xs,
              mainAxisSpacing: AppSpacing.xs,
            ),
            itemBuilder: (context, index) {
              final day = days[index];
              final score = day.adhkarCompleted + (day.tasbeehCount ~/ 33);
              return Container(
                decoration: BoxDecoration(
                  color: _cellColor(score, colors),
                  borderRadius: AppRadius.smBorder,
                  border: Border.all(color: colors.border.withAlpha(90)),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              AppText(
                'قليل',
                style: AppTextStyle.labelSmall,
                color: colors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.xs),
              for (final sample in <int>[0, 2, 6, 12]) ...<Widget>[
                Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: _cellColor(sample, colors),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
              const SizedBox(width: AppSpacing.xs),
              AppText(
                'كثير',
                style: AppTextStyle.labelSmall,
                color: colors.textSecondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
