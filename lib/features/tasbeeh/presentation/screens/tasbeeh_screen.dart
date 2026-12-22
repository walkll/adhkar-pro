import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/hijri_helper.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../adhkar/presentation/widgets/circular_progress_ring.dart';
import '../providers/tasbeeh_controller.dart';
import '../providers/tasbeeh_providers.dart';

/// Free-mode electronic Tasbeeh screen with large circular tactile counter,
/// preset selector, target options (33/99/100/custom), and Isar session history.
class TasbeehScreen extends ConsumerStatefulWidget {
  /// Creates a [TasbeehScreen].
  const TasbeehScreen({super.key});

  @override
  ConsumerState<TasbeehScreen> createState() => _TasbeehScreenState();
}

class _TasbeehScreenState extends ConsumerState<TasbeehScreen> {
  double _tapScale = 1.0;

  Future<void> _handleTap() async {
    setState(() => _tapScale = 0.94);
    await ref.read(tasbeehControllerProvider.notifier).increment();
    if (mounted) {
      setState(() => _tapScale = 1.0);
    }
  }

  Future<void> _confirmReset(int count) async {
    if (count == 0) {
      return;
    }
    final action = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تصفير العدّاد؟'),
        content: const Text(
          'هل ترغب بحفظ الجلسة الحالية في السجل قبل التصفير؟',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop('cancel'),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop('discard'),
            child: const Text('تصفير فقط'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop('save'),
            child: const Text('حفظ وتصفير'),
          ),
        ],
      ),
    );

    if (action == 'save') {
      await ref.read(tasbeehControllerProvider.notifier).reset(saveSession: true);
    } else if (action == 'discard') {
      await ref
          .read(tasbeehControllerProvider.notifier)
          .reset(saveSession: false);
    }
  }

  Future<void> _promptCustomTarget(int currentTarget) async {
    final textController = TextEditingController(text: '$currentTarget');
    final result = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('هدف تسبيح مخصص'),
        content: TextField(
          controller: textController,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'مثال: 500'),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              final parsed = int.tryParse(textController.text.trim());
              if (parsed != null && parsed >= 1) {
                Navigator.of(dialogContext).pop(parsed);
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    textController.dispose();
    if (result != null) {
      ref.read(tasbeehControllerProvider.notifier).setTarget(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final tasbeeh = ref.watch(tasbeehControllerProvider);
    final sessionsAsync = ref.watch(recentTasbeehSessionsProvider);
    final totalAsync = ref.watch(totalTasbeehCountProvider);

    return AppScaffold(
      appBar: AppBar(
        title: const Text('المسبحة الإلكترونية'),
        actions: <Widget>[
          IconButton(
            tooltip: 'تصفير العدّاد',
            onPressed: () => _confirmReset(tasbeeh.completedCount),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: <Widget>[
          // Preset selector strip
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: kTasbeehPresets.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final preset = kTasbeehPresets[index];
                final selected = tasbeeh.dhikrText == preset.text;
                return ChoiceChip(
                  label: Text(preset.text),
                  selected: selected,
                  selectedColor: colors.primaryContainer,
                  onSelected: (_) => ref
                      .read(tasbeehControllerProvider.notifier)
                      .selectPreset(text: preset.text, target: preset.target),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Target selector row
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm,
            children: <Widget>[
              for (final presetTarget in const <int>[33, 99, 100])
                ChoiceChip(
                  label: Text(toArabicIndicNumerals('$presetTarget')),
                  selected: tasbeeh.targetCount == presetTarget,
                  selectedColor: colors.accentSoft,
                  onSelected: (_) => ref
                      .read(tasbeehControllerProvider.notifier)
                      .setTarget(presetTarget),
                ),
              ActionChip(
                label: const Text('مخصص'),
                onPressed: () => _promptCustomTarget(tasbeeh.targetCount),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),

          // Large Circular Counter Button
          Center(
            child: AnimatedScale(
              scale: _tapScale,
              duration: const Duration(milliseconds: 100),
              child: GestureDetector(
                onTap: _handleTap,
                child: CircularProgressRing(
                  current: tasbeeh.completedCount,
                  total: tasbeeh.targetCount,
                  size: 248,
                  strokeWidth: 14,
                  child: Container(
                    width: 204,
                    height: 204,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.surface,
                      border: Border.all(
                        color: tasbeeh.justCompleted
                            ? colors.success
                            : colors.border,
                      ),
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          toArabicIndicNumerals('${tasbeeh.completedCount}'),
                          style: AppTypography.displayLarge.copyWith(
                            fontSize: 52,
                            color: tasbeeh.justCompleted
                                ? colors.success
                                : colors.textPrimary,
                          ),
                        ),
                        AppText(
                          'من ${toArabicIndicNumerals('${tasbeeh.targetCount}')}',
                          style: AppTextStyle.labelSmall,
                          color: colors.textSecondary,
                        ),
                        if (tasbeeh.justCompleted) ...<Widget>[
                          const SizedBox(height: AppSpacing.xs),
                          AppText(
                            'اكتمل الهدف',
                            style: AppTextStyle.labelSmall,
                            color: colors.success,
                            fontWeight: FontWeight.w700,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppText(
            tasbeeh.dhikrText,
            style: AppTextStyle.headlineSmall,
            align: TextAlign.center,
            color: colors.primary,
          ),
          const SizedBox(height: AppSpacing.xxl),

          // Total count & recent sessions history
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    const AppText(
                      'سجل الجلسات الأخيرة',
                      style: AppTextStyle.titleSmall,
                    ),
                    AppText(
                      'الإجمالي: ${toArabicIndicNumerals('${totalAsync.valueOrNull ?? 0}')}',
                      style: AppTextStyle.labelSmall,
                      color: colors.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                sessionsAsync.when(
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  error: (_, __) => const AppText(
                    'تعذّر تحميل السجل',
                    style: AppTextStyle.bodySmall,
                  ),
                  data: (sessions) {
                    if (sessions.isEmpty) {
                      return AppText(
                        'اضغط على زر التصفير لحفظ جلستك الأولى هنا.',
                        style: AppTextStyle.bodySmall,
                        color: colors.textSecondary,
                      );
                    }
                    return Column(
                      children: sessions
                          .take(6)
                          .map(
                            (session) => Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.xs,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Expanded(
                                    child: AppText(
                                      session.dhikrText,
                                      style: AppTextStyle.bodySmall,
                                      maxLines: 1,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.primaryContainer,
                                      borderRadius: AppRadius.smBorder,
                                    ),
                                    child: AppText(
                                      toArabicIndicNumerals(
                                        '${session.completedCount}',
                                      ),
                                      style: AppTextStyle.labelSmall,
                                      color: colors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
