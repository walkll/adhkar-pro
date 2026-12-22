import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../statistics/presentation/providers/statistics_providers.dart';
import '../providers/adhkar_providers.dart';
import '../widgets/category_grid.dart';
import '../widgets/daily_dhikr_card.dart';
import '../widgets/greeting_header.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/streak_card.dart';

/// Primary landing screen of Adhkar Pro integrating greetings, streak card,
/// quick Morning/Evening access, daily featured dhikr, and all 14 categories.
class HomeScreen extends ConsumerWidget {
  /// Creates a [HomeScreen].
  const HomeScreen({
    super.key,
    this.onOpenCategory,
    this.onOpenStatistics,
    this.onOpenSettings,
  });

  /// Optional navigation callback invoked with the chosen category slug.
  final ValueChanged<String>? onOpenCategory;

  /// Optional navigation callback for the streak card.
  final VoidCallback? onOpenStatistics;

  /// Optional navigation callback for the settings icon.
  final VoidCallback? onOpenSettings;

  void _handleOpenCategory(BuildContext context, String slug) {
    if (onOpenCategory != null) {
      onOpenCategory!(slug);
      return;
    }
    Navigator.of(context).pushNamed('/category', arguments: slug);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return AppScaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref
            ..invalidate(categoriesProvider)
            ..invalidate(dailyDhikrProvider)
            ..invalidate(currentStreakProvider)
            ..invalidate(bestStreakProvider);
          await ref.read(categoriesProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xxxl,
          ),
          children: <Widget>[
            GreetingHeader(onSettingsTap: onOpenSettings),
            const SizedBox(height: AppSpacing.xl),
            StreakCard(onTap: onOpenStatistics),
            const SizedBox(height: AppSpacing.lg),
            QuickActionCard(
              onOpenCategory: (slug) => _handleOpenCategory(context, slug),
            ),
            const SizedBox(height: AppSpacing.lg),
            DailyDhikrCard(
              onTap: (dhikr) => Navigator.of(context).pushNamed(
                '/dhikr',
                arguments: dhikr.id,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const AppText(
              'أقسام الأذكار',
              style: AppTextStyle.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            categoriesAsync.when(
              loading: () => const CategoryGridSkeleton(),
              error: (error, _) => AppEmptyState(
                icon: Icons.error_outline_rounded,
                title: 'تعذّر تحميل أقسام الأذكار',
                subtitle: error.toString(),
              ),
              data: (categories) {
                if (categories.isEmpty) {
                  return const AppEmptyState(
                    icon: Icons.menu_book_outlined,
                    title: 'لا توجد أقسام بعد',
                    subtitle: 'تأكد من تشغيل LocalSeedLoader عند بدء التطبيق.',
                  );
                }
                return CategoryGrid(
                  categories: categories,
                  onCategoryTap: (cat) =>
                      _handleOpenCategory(context, cat.slug),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
