import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/hijri_helper.dart';
import '../../../../core/widgets/app_text.dart';

/// Size presets for [DhikrCounterWidget].
enum DhikrCounterSize {
  /// Compact inline pill counter for list tiles.
  sm,

  /// Medium circular counter for cards.
  md,

  /// Large prominent circular tap target for detail screens.
  lg,
}

/// Reusable interactive counter widget supporting inline list rows and
/// full-scale detail tapping.
class DhikrCounterWidget extends StatelessWidget {
  /// Creates a [DhikrCounterWidget].
  const DhikrCounterWidget({
    required this.current,
    required this.target,
    super.key,
    this.onTap,
    this.onLongPress,
    this.size = DhikrCounterSize.sm,
    this.isCompleted = false,
  });

  /// Current repetition count.
  final int current;

  /// Target repetition count.
  final int target;

  /// Optional tap callback to increment the counter.
  final VoidCallback? onTap;

  /// Optional long-press callback (e.g. quick reset).
  final VoidCallback? onLongPress;

  /// Visual scale preset.
  final DhikrCounterSize size;

  /// Whether the dhikr has reached its target count.
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final currentText = toArabicIndicNumerals('$current');
    final targetText = toArabicIndicNumerals('$target');

    final bgColor = isCompleted ? colors.primaryContainer : colors.surfaceSubtle;
    final fgColor = isCompleted ? colors.success : colors.textPrimary;
    final borderColor = isCompleted ? colors.success : colors.border;

    if (size == DhikrCounterSize.sm) {
      return Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (isCompleted) ...<Widget>[
                  Icon(Icons.check_rounded, size: 14, color: fgColor),
                  const SizedBox(width: 4),
                ],
                AppText(
                  '$currentText / $targetText',
                  style: AppTextStyle.labelSmall,
                  color: fgColor,
                  fontWeight: FontWeight.w700,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final diameter = size == DhikrCounterSize.lg ? 96.0 : 56.0;
    final textStyle = size == DhikrCounterSize.lg
        ? AppTextStyle.headlineMedium
        : AppTextStyle.titleSmall;

    return Material(
      color: bgColor,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        customBorder: const CircleBorder(),
        child: Container(
          width: diameter,
          height: diameter,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isCompleted ? colors.success : AppColors.gold,
              width: size == DhikrCounterSize.lg ? 2 : 1.2,
            ),
          ),
          alignment: Alignment.center,
          child: isCompleted && size == DhikrCounterSize.md
              ? Icon(Icons.check_rounded, color: colors.success, size: 24)
              : AppText(
                  '$currentText/$targetText',
                  style: textStyle,
                  color: fgColor,
                ),
        ),
      ),
    );
  }
}
