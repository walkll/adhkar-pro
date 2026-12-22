import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../statistics/presentation/providers/statistics_providers.dart';
import '../../data/models/category_model.dart';
import '../../data/models/dhikr_model.dart';
import '../../data/models/dhikr_progress_model.dart';
import '../providers/adhkar_providers.dart';
import '../providers/category_stats_provider.dart';
import '../providers/dhikr_progress_controller.dart';
import '../widgets/category_header.dart';
import '../widgets/dhikr_list_item.dart';

/// Displays all adhkar within a single category along with its summary progress
/// header, search trigger, and reset-all confirmation flow.
class CategoryScreen extends ConsumerStatefulWidget {
  /// Creates a [CategoryScreen] for the given [categorySlug].
  const CategoryScreen({
    required this.categorySlug,
    super.key,
  });

  /// Unique category identifier (e.g. `"morning"`).
  final String categorySlug;

  @override
  ConsumerState<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends ConsumerState<CategoryScreen> {
  Future<void> _confirmResetAll(List<DhikrModel> items) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إعادة تعيين جميع الأذكار؟'),
        content: const Text('سيتم تصفير عدّادات هذا القسم لهذا اليوم فقط.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('إعادة تعيين'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    final repo = ref.read(adhkarRepositoryProvider);
    for (final item in items) {
      final key = buildDhikrKey(
        categorySlug: item.categorySlug,
        arabicText: item.arabicText,
      );
      await repo.resetProgress(key);
      ref.invalidate(dhikrProgressNotifierProvider(item));
    }
    ref
      ..invalidate(categoryStatsProvider(widget.categorySlug))
      ..invalidate(currentStreakProvider)
      ..invalidate(bestStreakProvider);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تصفير أذكار القسم لهذا اليوم')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final categoriesAsync = ref.watch(categoriesProvider);
    final dhikrsAsync = ref.watch(dhikrsByCategoryProvider(widget.categorySlug));
    final statsAsync = ref.watch(categoryStatsProvider(widget.categorySlug));

    final CategoryModel? category = categoriesAsync.valueOrNull
        ?.where((c) => c.slug == widget.categorySlug)
        .cast<CategoryModel?>()
        .firstOrNull;

    final stats = statsAsync.valueOrNull ?? CategoryCompletionStats.empty;
    final dhikrs = dhikrsAsync.valueOrNull ?? const <DhikrModel>[];

    return AppScaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'رجوع',
          icon: const Icon(Icons.arrow_forward_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(category?.nameAr ?? 'الأذكار'),
        actions: <Widget>[
          IconButton(
            tooltip: 'بحث',
            icon: const Icon(Icons.search_rounded),
            onPressed: () => Navigator.of(context).pushNamed('/search'),
          ),
        ],
      ),
      floatingActionButton: dhikrs.isNotEmpty
          ? FloatingActionButton.extended(
              backgroundColor: colors.primary,
              foregroundColor: Colors.white,
              onPressed: () => _confirmResetAll(dhikrs),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('إعادة تعيين'),
            )
          : null,
      body: dhikrsAsync.when(
        loading: () => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: const <Widget>[
            AppLoading(height: 150, radius: 24),
            SizedBox(height: AppSpacing.lg),
            AppLoading(height: 120, radius: 20),
            SizedBox(height: AppSpacing.md),
            AppLoading(height: 120, radius: 20),
          ],
        ),
        error: (error, _) => AppEmptyState(
          icon: Icons.error_outline_rounded,
          title: 'تعذّر تحميل الأذكار',
          subtitle: error.toString(),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const AppEmptyState(
              icon: Icons.menu_book_outlined,
              title: 'لا توجد أذكار في هذا القسم',
            );
          }

          return CustomScrollView(
            slivers: <Widget>[
              if (category != null)
                SliverToBoxAdapter(
                  child: CategoryHeader(
                    category: category,
                    completed: stats.completed,
                    total: stats.total,
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.huge * 2,
                ),
                sliver: SliverList.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, index) {
                    final dhikr = items[index];
                    return DhikrListItem(
                      dhikr: dhikr,
                      index: index,
                      onTap: () => Navigator.of(context).pushNamed(
                        '/dhikr',
                        arguments: dhikr.id,
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
