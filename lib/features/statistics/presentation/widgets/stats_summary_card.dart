import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_text.dart';

/// Compact summary KPI tile used inside the 2-column statistics summary row.
class StatsSummaryCard extends StatelessWidget {
  /// Creates a [StatsSummaryCard].
  const StatsSummaryCard({
    required this.icon,
    required this.label,
    required this.value,
    super.key,
    this.accentColor,
    this.progress,
  });

  /// Leading icon displayed in a tinted square container.
  final IconData icon;

  /// Descriptive Arabic label.
  final String label;

  /// Primary formatted metric string.
  final String value;

  /// Optional custom accent tint.
  final Color? accentColor;

  /// Optional normalized progress bar value (`0.0..1.0`).
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final tint = accentColor ?? colors.primary;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AppIcon(
            icon,
            size: 20,
            color: tint,
            backgroundColor: tint.withAlpha(28),
            containerStyle: AppIconContainerStyle.square,
            containerSize: 38,
          ),
          const SizedBox(height: AppSpacing.md),
          AppText(
            label,
            style: AppTextStyle.labelSmall,
            color: colors.textSecondary,
          ),
          const SizedBox(height: AppSpacing.xs),
          AppText(
            value,
            style: AppTextStyle.headlineSmall,
            color: colors.textPrimary,
          ),
          if (progress != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: AppRadius.pillBorder,
              child: LinearProgressIndicator(
                value: progress!.clamp(0.0, 1.0),
                minHeight: 4,
                backgroundColor: colors.surfaceSubtle,
                valueColor: AlwaysStoppedAnimation<Color>(tint),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
