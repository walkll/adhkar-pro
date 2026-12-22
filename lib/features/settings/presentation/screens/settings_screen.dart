import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/theme_provider.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_divider.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../adhkar/data/datasources/local_seed_loader.dart';
import '../../../adhkar/presentation/providers/adhkar_providers.dart';
import '../../../statistics/presentation/providers/statistics_providers.dart';
import '../../../tasbeeh/presentation/providers/tasbeeh_providers.dart';

/// Application settings screen for theme mode, reminders, onboarding replay,
/// local data reset, and privacy/about details.
class SettingsScreen extends ConsumerWidget {
  /// Creates a [SettingsScreen].
  const SettingsScreen({super.key});

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إعادة ضبط جميع البيانات؟'),
        content: const Text(
          'سيتم مسح سجل المواظبة، المفضلة، جلسات المسبحة، والإحصائيات من هذا الجهاز.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف وإعادة الضبط'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    await ref.read(streakServiceProvider).resetAll();
    await LocalSeedLoader.loadIfEmpty();
    ref
      ..invalidate(categoriesProvider)
      ..invalidate(currentStreakProvider)
      ..invalidate(bestStreakProvider)
      ..invalidate(todayStatsProvider)
      ..invalidate(recentTasbeehSessionsProvider)
      ..invalidate(totalTasbeehCountProvider);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إعادة ضبط جميع البيانات المحلية')),
      );
    }
  }

  void _showAboutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حول Adhkar Pro'),
        content: const Text(
          'تطبيق أذكار المسلم الأصيل من حصن المسلم.\n\n'
          'يعمل التطبيق بالكامل بدون إنترنت، بدون إعلانات، وبدون أي تتبع أو خوادم خارجية. '
          'جميع بياناتك محفوظة محلياً على جهازك فقط.',
        ),
        actions: <Widget>[
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final activeTheme = ref.watch(themeModeProvider);

    return AppScaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: <Widget>[
          // Theme selection
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const AppText('المظهر', style: AppTextStyle.titleMedium),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: AppThemeMode.values.map((mode) {
                    final selected = activeTheme == mode;
                    return ChoiceChip(
                      label: Text(mode.labelAr),
                      selected: selected,
                      selectedColor: colors.primaryContainer,
                      onSelected: (_) => ref
                          .read(themeModeProvider.notifier)
                          .setThemeMode(mode),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Actions list
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: Icon(
                    Icons.notifications_outlined,
                    color: colors.accent,
                  ),
                  title: const AppText(
                    'إعدادات التذكير اليومي',
                    style: AppTextStyle.titleSmall,
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () =>
                      Navigator.of(context).pushNamed('/notifications'),
                ),
                const AppDivider(),
                ListTile(
                  leading: Icon(
                    Icons.explore_outlined,
                    color: colors.primary,
                  ),
                  title: const AppText(
                    'جولة تعريفية بالتطبيق',
                    style: AppTextStyle.titleSmall,
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => Navigator.of(context).pushNamed('/onboarding'),
                ),
                const AppDivider(),
                ListTile(
                  leading: Icon(
                    Icons.privacy_tip_outlined,
                    color: colors.info,
                  ),
                  title: const AppText(
                    'حول التطبيق وسياسة الخصوصية',
                    style: AppTextStyle.titleSmall,
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => _showAboutDialog(context),
                ),
                const AppDivider(),
                ListTile(
                  leading: Icon(
                    Icons.delete_outline_rounded,
                    color: colors.error,
                  ),
                  title: AppText(
                    'إعادة ضبط جميع البيانات',
                    style: AppTextStyle.titleSmall,
                    color: colors.error,
                  ),
                  onTap: () => _confirmReset(context, ref),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppText(
            'Adhkar Pro · بدون إعلانات · بدون تتبع',
            style: AppTextStyle.labelSmall,
            color: colors.textSecondary,
            align: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
