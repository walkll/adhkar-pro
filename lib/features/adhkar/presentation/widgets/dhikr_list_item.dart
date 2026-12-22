import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text.dart';
import '../../data/models/dhikr_model.dart';
import '../providers/dhikr_progress_controller.dart';
import 'dhikr_counter_widget.dart';

/// List row displaying a dhikr preview, inline progress pill, completion tint,
/// tap-to-open detail navigation, and long-press quick reset.
class DhikrListItem extends ConsumerWidget {
  /// Creates a [DhikrListItem].
  const DhikrListItem({
    required this.dhikr,
    required this.onTap,
    super.key,
    this.index,
  });

  /// Dhikr entry to display.
  final DhikrModel dhikr;

  /// Invoked when tapped to navigate to `DhikrDetailScreen`.
  final VoidCallback onTap;

  /// Optional 0-based order index inside the category list.
  final int? index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final progress = ref.watch(dhikrProgressNotifierProvider(dhikr));
    final notifier = ref.read(dhikrProgressNotifierProvider(dhikr).notifier);

    return AppCard(
      onTap: onTap,
      onLongPress: progress.currentCount > 0
          ? () async {
              await HapticFeedback.lightImpact();
              await notifier.reset();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم تصفير العدّاد لهذا الذكر')),
                );
              }
            }
          : null,
      color: progress.isCompleted ? colors.primaryContainer : colors.surface,
      borderColor: progress.isCompleted
          ? colors.success.withAlpha(110)
          : colors.border,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AppText(
            dhikr.arabicText,
            style: AppTextStyle.bodyLarge,
            maxLines: 3,
            color: colors.textPrimary,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              DhikrCounterWidget(
                current: progress.currentCount,
                target: dhikr.repetition,
                isCompleted: progress.isCompleted,
              ),
              if (dhikr.reference != null) ...<Widget>[
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppText(
                    dhikr.reference!,
                    style: AppTextStyle.labelSmall,
                    color: colors.textSecondary,
                    maxLines: 1,
                  ),
                ),
              ] else
                const Spacer(),
              Icon(
                progress.isCompleted
                    ? Icons.check_circle_rounded
                    : Icons.chevron_left_rounded,
                size: 20,
                color: progress.isCompleted
                    ? colors.success
                    : colors.textSecondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
