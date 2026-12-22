import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/hijri_helper.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_divider.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../tasbeeh/presentation/providers/tasbeeh_providers.dart';
import '../providers/statistics_providers.dart';
import '../widgets/monthly_heatmap.dart';
import '../widgets/stats_summary_card.dart';
import '../widgets/streak_detail_card.dart';
import '../widgets/top_dhikr_card.dart';
import '../widgets/weekly_bar_chart.dart';

/// Full-screen statistics dashboard combining streak summary, daily KPI cards,
/// weekly `fl_chart` bar chart, 30-day heatmap, top dhikr, and lifetime totals.
class StatisticsScreen extends ConsumerWidget {
  /// Creates a [StatisticsScreen].
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final currentStreak = ref.watch(currentStreakProvider).valueOrNull ?? 0;
    final bestStreak = ref.watch(bestStreakProvider).valueOrNull ?? 0;
    final todayAsync = ref.watch(todayStatsProvider);
    final weeklyAsync = ref.watch(lastNDaysStatsProvider(7));
    final monthlyAsync = ref.watch(lastNDaysStatsProvider(30));
    final sessions = ref.watch(recentTasbeehSessionsProvider).valueOrNull ?? const [];
    final totalTasbeeh = ref.watch(totalTasbeehCountProvider).valueOrNull ?? 0;

    final today = todayAsync.valueOrNull;
    final totalAdhkar = (monthlyAsync.valueOrNull ?? const [])
        .fold<int>(0, (sum, item) => sum + item.adhkarCompleted);

    // Derive most frequent dhikr from saved Tasbeeh sessions if available.
    String? topDhikrText;
    var topDhikrCount = 0;
    if (sessions.isNotEmpty) {
      final counts = <String, int>{};
      for (final s in sessions) {
        counts[s.dhikrText] = (counts[s.dhikrText] ?? 0) + s.completedCount;
      }
      counts.forEach((text, cnt) {
        if (cnt > topDhikrCount) {
          topDhikrCount = cnt;
          topDhikrText = text;
        }
      });
    }

    return AppScaffold(
      appBar: AppBar(title: const Text('الإحصائيات')),
      body: CustomScrollView(
        slivers: <Widget>[
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            sliver: SliverList.list(
              children: <Widget>[
                StreakDetailCard(
                  currentStreak: currentStreak,
                  bestStreak: bestStreak,
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: StatsSummaryCard(
                        icon: Icons.menu_book_outlined,
                        label: 'أذكار اليوم',
                        value:
                            '${toArabicIndicNumerals('${today?.adhkarCompleted ?? 0}')} / ١٠',
                        progress: ((today?.adhkarCompleted ?? 0) / 10).clamp(0.0, 1.0),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: StatsSummaryCard(
                        icon: Icons.touch_app_outlined,
                        label: 'تسبيح اليوم',
                        value: toArabicIndicNumerals('${today?.tasbeehCount ?? 0}'),
                        accentColor: colors.accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                weeklyAsync.when(
                  loading: () => const AppLoading(height: 240, radius: 20),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (days) => WeeklyBarChart(days: days),
                ),
                const SizedBox(height: AppSpacing.lg),
                monthlyAsync.when(
                  loading: () => const AppLoading(height: 200, radius: 20),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (days) => MonthlyHeatmap(days: days),
                ),
                const SizedBox(height: AppSpacing.lg),
                TopDhikrCard(dhikrText: topDhikrText, count: topDhikrCount),
                const SizedBox(height: AppSpacing.lg),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const AppText(
                        'الإجماليات',
                        style: AppTextStyle.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _TotalRow(
                        label: 'إجمالي الأذكار المكتملة',
                        value: toArabicIndicNumerals('$totalAdhkar'),
                      ),
                      const AppDivider(height: AppSpacing.lg),
                      _TotalRow(
                        label: 'إجمالي التسبيح',
                        value: toArabicIndicNumerals('$totalTasbeeh'),
                      ),
                      const AppDivider(height: AppSpacing.lg),
                      _TotalRow(
                        label: 'عدد الجلسات المحفوظة',
                        value: toArabicIndicNumerals('${sessions.length}'),
                      ),
                      const AppDivider(height: AppSpacing.lg),
                      _TotalRow(
                        label: 'أطول سلسلة مواظبة',
                        value: '${toArabicIndicNumerals('$bestStreak')} يوم',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxxl),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        AppText(
          label,
          style: AppTextStyle.bodySmall,
          color: colors.textSecondary,
        ),
        AppText(
          value,
          style: AppTextStyle.titleSmall,
          color: colors.primary,
        ),
      ],
    );
  }
}
