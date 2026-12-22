import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/hijri_helper.dart';
import '../../data/models/dhikr_model.dart';

/// Branded Islamic quote card captured via [ScreenshotController] and shared
/// as a crisp PNG image using `share_plus`.
class ShareDhikrCard extends StatelessWidget {
  /// Creates a [ShareDhikrCard].
  const ShareDhikrCard({
    required this.dhikr,
    super.key,
    this.categoryName,
  });

  /// Dhikr to render inside the branded card.
  final DhikrModel dhikr;

  /// Optional Arabic category heading displayed at the top.
  final String? categoryName;

  /// Captures [dhikr] offscreen as a PNG file and triggers the OS share sheet.
  static Future<void> shareAsImage({
    required DhikrModel dhikr,
    String? categoryName,
  }) async {
    final controller = ScreenshotController();
    final bytes = await controller.captureFromWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: Material(
          color: Colors.transparent,
          child: ShareDhikrCard(
            dhikr: dhikr,
            categoryName: categoryName,
          ),
        ),
      ),
      pixelRatio: 3,
      delay: const Duration(milliseconds: 80),
    );

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/adhkar_${dhikr.id}.png');
    await file.writeAsBytes(bytes);

    await Share.shareXFiles(
      <XFile>[XFile(file.path)],
      text: dhikr.reference != null
          ? '${dhikr.arabicText}\n\n— ${dhikr.reference}\n(Adhkar Pro)'
          : '${dhikr.arabicText}\n\n(Adhkar Pro)',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 360,
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        borderRadius: AppRadius.xxlBorder,
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[
            AppColors.deepEmerald,
            AppColors.emeraldDark,
          ],
        ),
        border: Border.all(
          color: AppColors.gold.withAlpha(140),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (categoryName != null) ...<Widget>[
            Text(
              categoryName!,
              textAlign: TextAlign.center,
              style: AppTypography.titleSmall.copyWith(
                color: AppColors.goldLight,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              width: 64,
              height: 1.2,
              color: AppColors.gold.withAlpha(140),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
          Text(
            dhikr.arabicText,
            textAlign: TextAlign.center,
            style: AppTypography.headlineLarge.copyWith(
              color: AppColors.bgLight,
              height: 2,
            ),
          ),
          if (dhikr.reference != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xl),
            Text(
              dhikr.reference!,
              textAlign: TextAlign.center,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.bgLight.withAlpha(200),
              ),
            ),
          ],
          if (dhikr.repetition > 1) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'التكرار: ${toArabicIndicNumerals('${dhikr.repetition}')} مرات',
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.goldLight,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Adhkar Pro  ·  أذكار المسلم',
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.gold.withAlpha(220),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
