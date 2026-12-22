import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/hijri_helper.dart';
import '../../../../core/widgets/app_text.dart';

/// Top greeting header displaying a time-aware Arabic greeting along with
/// today's Hijri and Gregorian dates in Arabic-Indic numerals.
class GreetingHeader extends StatelessWidget {
  /// Creates a [GreetingHeader].
  const GreetingHeader({
    super.key,
    this.onSettingsTap,
  });

  /// Optional callback for tapping a subtle settings or theme button.
  final VoidCallback? onSettingsTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final greeting = getArabicGreeting();
    final hijri = getHijriDate();
    final gregorian = getGregorianArabicDate();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AppText(
                greeting,
                style: AppTextStyle.displaySmall,
                color: colors.textPrimary,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppText(
                '$hijri  ·  $gregorian',
                style: AppTextStyle.labelSmall,
                color: colors.textSecondary,
                maxLines: 1,
              ),
            ],
          ),
        ),
        if (onSettingsTap != null)
          IconButton(
            onPressed: onSettingsTap,
            tooltip: 'الإعدادات',
            icon: Icon(
              Icons.tune_rounded,
              color: colors.textSecondary,
            ),
          ),
      ],
    );
  }
}
