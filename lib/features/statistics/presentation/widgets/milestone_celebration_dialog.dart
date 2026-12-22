import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/hijri_helper.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text.dart';

/// Full-screen celebratory dialog with dependency-free animated confetti
/// particles displayed when the user hits a 7, 30, 100, or 365-day streak.
class MilestoneCelebrationDialog extends StatefulWidget {
  /// Creates a [MilestoneCelebrationDialog].
  const MilestoneCelebrationDialog({
    required this.streakDays,
    super.key,
  });

  /// Reached consecutive-day milestone count.
  final int streakDays;

  /// Convenience helper presenting the celebration dialog modally.
  static Future<void> show(BuildContext context, int streakDays) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => MilestoneCelebrationDialog(streakDays: streakDays),
    );
  }

  @override
  State<MilestoneCelebrationDialog> createState() =>
      _MilestoneCelebrationDialogState();
}

class _MilestoneCelebrationDialogState extends State<MilestoneCelebrationDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final daysStr = toArabicIndicNumerals('${widget.streakDays}');

    return Dialog(
      insetPadding: const EdgeInsets.all(AppSpacing.xl),
      backgroundColor: Colors.transparent,
      child: ClipRRect(
        borderRadius: AppRadius.xxlBorder,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: AppRadius.xxlBorder,
                  border: Border.all(
                    color: AppColors.gold.withAlpha(140),
                    width: 1.5,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (_, __) => CustomPaint(
                    painter: _ConfettiPainter(progress: _controller.value),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xxxl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.accentSoft,
                      border: Border.all(color: AppColors.gold, width: 1.5),
                    ),
                    child: const Icon(
                      Icons.local_fire_department_rounded,
                      size: 40,
                      color: AppColors.gold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppText(
                    'ما شاء الله! $daysStr أيام متتالية 🔥',
                    style: AppTextStyle.headlineLarge,
                    align: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppText(
                    'بارك الله في مواظبتك على ذكر الله. استمر في هذه الخطى المباركة.',
                    style: AppTextStyle.bodySmall,
                    color: colors.textSecondary,
                    align: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  AppButton(
                    label: 'استمر',
                    fullWidth: true,
                    size: AppButtonSize.lg,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.progress});

  final double progress;

  static const List<Color> _palette = <Color>[
    AppColors.gold,
    AppColors.deepEmerald,
    AppColors.goldLight,
    AppColors.emeraldLight,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(42);
    final paint = Paint();
    for (var i = 0; i < 28; i++) {
      final startX = rng.nextDouble() * size.width;
      final speed = 0.6 + rng.nextDouble() * 0.8;
      final y = ((rng.nextDouble() + progress * speed) % 1.0) * size.height;
      final wobble = math.sin((progress * 2 * math.pi) + i) * 10;
      paint.color = _palette[i % _palette.length].withAlpha(170);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(startX + wobble, y), width: 7, height: 11),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
