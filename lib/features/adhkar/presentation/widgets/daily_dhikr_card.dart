import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_divider.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/app_text.dart';
import '../../data/models/dhikr_model.dart';
import '../providers/adhkar_providers.dart';

/// Displays the deterministic "Dhikr of the Day" card with copy action.
class DailyDhikrCard extends ConsumerWidget {
  /// Creates a [DailyDhikrCard].
  const DailyDhikrCard({
    super.key,
    this.onTap,
  });

  /// Optional tap callback invoked with the featured [DhikrModel].
  final ValueChanged<DhikrModel>? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final dhikrAsync = ref.watch(dailyDhikrProvider);

    return dhikrAsync.when(
      loading: () => const AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AppLoading(width: 90, height: 14),
            SizedBox(height: AppSpacing.md),
            AppLoading(height: 20),
            SizedBox(height: AppSpacing.sm),
            AppLoading(width: 220, height: 20),
          ],
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (dhikr) {
        if (dhikr == null) {
          return const SizedBox.shrink();
        }
        return AppCard(
          onTap: onTap != null ? () => onTap!(dhikr) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  AppText(
                    'ذِكْر اليوم',
                    style: AppTextStyle.labelMedium,
                    color: colors.accent,
                    fontWeight: FontWeight.w700,
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'نسخ الذكر',
                    icon: Icon(
                      Icons.copy_rounded,
                      size: 18,
                      color: colors.textSecondary,
                    ),
                    onPressed: () async {
                      final copyText = dhikr.reference != null
                          ? '${dhikr.arabicText}\n\n— ${dhikr.reference}'
                          : dhikr.arabicText;
                      await Clipboard.setData(ClipboardData(text: copyText));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم نسخ الذكر')),
                        );
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AppText(
                dhikr.arabicText,
                style: AppTextStyle.bodyLarge,
                color: colors.textPrimary,
                maxLines: 5,
              ),
              if (dhikr.reference != null) ...<Widget>[
                const AppDivider(height: AppSpacing.xl),
                AppText(
                  dhikr.reference!,
                  style: AppTextStyle.labelSmall,
                  color: colors.textSecondary,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
