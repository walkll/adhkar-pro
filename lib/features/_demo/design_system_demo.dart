import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/theme_provider.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_divider.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_loading.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_text.dart';

/// Temporary showcase screen verifying every Adhkar Pro design system token
/// and core widget across Light, Dark, and AMOLED themes.
class DesignSystemDemoScreen extends ConsumerWidget {
  /// Creates a [DesignSystemDemoScreen].
  const DesignSystemDemoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTheme = ref.watch(themeModeProvider);
    final colors = context.appColors;

    return AppScaffold(
      title: 'نظام التصميم — Adhkar Pro',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: <Widget>[
          // Theme switcher
          _SectionHeader(title: 'المظهر (Theme Mode)'),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <AppThemeMode>[
              AppThemeMode.light,
              AppThemeMode.dark,
              AppThemeMode.amoled,
            ].map((mode) {
              final isSelected = activeTheme == mode;
              return AppButton(
                label: mode.labelAr,
                size: AppButtonSize.sm,
                variant: isSelected
                    ? AppButtonVariant.primary
                    : AppButtonVariant.secondary,
                onPressed: () =>
                    ref.read(themeModeProvider.notifier).setThemeMode(mode),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.xxl),

          // Color palette swatches
          _SectionHeader(title: 'لوحة الألوان'),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: <Widget>[
              _ColorSwatch(label: 'Emerald', color: AppColors.deepEmerald),
              _ColorSwatch(label: 'Light', color: AppColors.emeraldLight),
              _ColorSwatch(label: 'Dark', color: AppColors.emeraldDark),
              _ColorSwatch(label: 'Gold', color: AppColors.gold),
              _ColorSwatch(label: 'Success', color: colors.success),
              _ColorSwatch(label: 'Error', color: colors.error),
              _ColorSwatch(label: 'Warning', color: colors.warning),
              _ColorSwatch(label: 'Info', color: colors.info),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),

          // Category palette
          _SectionHeader(title: 'ألوان الأقسام (12 لوناً)'),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: AppColors.categoryPalette
                .map(
                  (c) => Container(
                    width: AppSpacing.xxxl,
                    height: AppSpacing.xxxl,
                    decoration: BoxDecoration(
                      color: c,
                      borderRadius: AppRadius.smBorder,
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: AppSpacing.xxl),

          // Typography scale
          _SectionHeader(title: 'سلم الخطوط'),
          const SizedBox(height: AppSpacing.md),
          const AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppText('أذكار المسلم', style: AppTextStyle.displayLarge),
                AppText('صباح الخير والبركة', style: AppTextStyle.headlineMedium),
                AppDivider(height: AppSpacing.xl),
                AppText('عنوان الواجهة — Cairo', style: AppTextStyle.titleMedium),
                SizedBox(height: AppSpacing.sm),
                AppText(
                  '﴿أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ﴾',
                  style: AppTextStyle.bodyLarge,
                ),
                SizedBox(height: AppSpacing.xs),
                AppText(
                  'نص عربي مريح للقراءة مع تباعد أسطر واسع ومناسب للتشكيل.',
                  style: AppTextStyle.bodySmall,
                ),
                SizedBox(height: AppSpacing.sm),
                AppText('تسمية مساعدة · 3 / 3', style: AppTextStyle.labelSmall),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),

          // Buttons
          _SectionHeader(title: 'الأزرار'),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'ابدأ أذكار الصباح',
            icon: Icons.wb_sunny_outlined,
            fullWidth: true,
            size: AppButtonSize.lg,
            onPressed: () {},
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              AppButton(
                label: 'ثانوي',
                variant: AppButtonVariant.secondary,
                onPressed: () {},
              ),
              AppButton(
                label: 'نصي',
                variant: AppButtonVariant.ghost,
                onPressed: () {},
              ),
              AppButton(
                icon: Icons.star_border_rounded,
                variant: AppButtonVariant.icon,
                tooltip: 'المفضلة',
                onPressed: () {},
              ),
              AppButton(
                label: 'جارٍ الحفظ',
                isLoading: true,
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),

          // Cards & Icons
          _SectionHeader(title: 'البطاقات والأيقونات'),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            onTap: () {},
            child: Row(
              children: <Widget>[
                const AppIcon(
                  Icons.wb_twilight_rounded,
                  containerStyle: AppIconContainerStyle.square,
                  color: AppColors.categoryMorning,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const AppText(
                        'أذكار الصباح',
                        style: AppTextStyle.titleMedium,
                      ),
                      AppText(
                        '16 ذكراً من حصن المسلم',
                        style: AppTextStyle.labelSmall,
                        color: colors.textSecondary,
                      ),
                    ],
                  ),
                ),
                const AppIcon(
                  Icons.chevron_left_rounded,
                  containerStyle: AppIconContainerStyle.plain,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            gradient: const LinearGradient(
              colors: <Color>[AppColors.deepEmerald, AppColors.emeraldDark],
            ),
            borderColor: AppColors.gold.withAlpha(80),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppText(
                  'ذِكْر اليوم',
                  style: AppTextStyle.labelSmall,
                  color: AppColors.goldLight,
                ),
                SizedBox(height: AppSpacing.sm),
                AppText(
                  'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ.',
                  style: AppTextStyle.headlineMedium,
                  color: AppColors.bgLight,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),

          // Shimmer loading placeholders
          _SectionHeader(title: 'حالة التحميل (Shimmer)'),
          const SizedBox(height: AppSpacing.md),
          const AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppLoading(width: 140, height: AppSpacing.lg),
                SizedBox(height: AppSpacing.md),
                AppLoading(height: AppSpacing.xl),
                SizedBox(height: AppSpacing.sm),
                AppLoading(width: 240, height: AppSpacing.xl),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),

          // Empty state
          _SectionHeader(title: 'الحالة الفارغة (Empty State)'),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: AppEmptyState(
              icon: Icons.star_outline_rounded,
              title: 'لا توجد أذكار مفضلة بعد',
              subtitle: 'اضغط على أيقونة النجمة لحفظ أذكارك المفضلة والوصول إليها بسرعة.',
              actionButton: AppButton(
                label: 'تصفح الأذكار',
                size: AppButtonSize.sm,
                onPressed: () {},
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return AppText(title, style: AppTextStyle.titleLarge);
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 64,
          height: 44,
          decoration: BoxDecoration(
            color: color,
            borderRadius: AppRadius.mdBorder,
            border: Border.all(color: colors.border),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        AppText(
          label,
          style: AppTextStyle.labelSmall,
          color: colors.textSecondary,
        ),
      ],
    );
  }
}
