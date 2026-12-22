import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

/// Animated circular progress indicator drawn with a custom gradient sweep
/// arc (gold → emerald) when active and subtle hairline track when empty.
class CircularProgressRing extends StatelessWidget {
  /// Creates a [CircularProgressRing].
  const CircularProgressRing({
    required this.current,
    required this.total,
    super.key,
    this.size = 180,
    this.strokeWidth = 12,
    this.child,
    this.trackColor,
    this.activeColors,
  });

  /// Current progress count.
  final int current;

  /// Target total count.
  final int total;

  /// Overall diameter of the ring in logical pixels.
  final double size;

  /// Arc stroke thickness.
  final double strokeWidth;

  /// Optional centered child widget (e.g. `"X / Y"` counter text).
  final Widget? child;

  /// Optional background track color.
  final Color? trackColor;

  /// Optional gradient color stops for the active sweep arc.
  final List<Color>? activeColors;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final targetProgress =
        total <= 0 ? 0.0 : (current / total).clamp(0.0, 1.0);
    final isComplete = total > 0 && current >= total;
    final resolvedTrack = trackColor ?? colors.border;
    final resolvedColors = activeColors ??
        (isComplete
            ? <Color>[colors.success, AppColors.emeraldLight]
            : const <Color>[
                AppColors.gold,
                AppColors.deepEmerald,
                AppColors.goldLight,
              ]);

    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: targetProgress),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        builder: (context, animatedValue, _) {
          return CustomPaint(
            painter: _ProgressRingPainter(
              progress: animatedValue,
              strokeWidth: strokeWidth,
              trackColor: resolvedTrack,
              gradientColors: resolvedColors,
            ),
            child: Center(child: child),
          );
        },
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
    required this.gradientColors,
  });

  final double progress;
  final double strokeWidth;
  final Color trackColor;
  final List<Color> gradientColors;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) {
      return;
    }

    final sweepAngle = 2 * math.pi * progress;
    final activePaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: 2 * math.pi,
        colors: gradientColors,
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi / 2, sweepAngle, false, activePaint);
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.gradientColors != gradientColors;
}
