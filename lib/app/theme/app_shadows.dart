import 'package:flutter/widgets.dart';

import 'app_colors.dart';

/// Elevation shadow presets tuned for subtle Islamic editorial depth.
abstract final class AppShadows {
  /// Soft ambient shadow suitable for resting cards.
  static List<BoxShadow> soft({Color? color}) => <BoxShadow>[
        BoxShadow(
          color: (color ?? AppColors.emeraldDark).withAlpha(14),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  /// Medium elevation shadow for floating sheets and active tiles.
  static List<BoxShadow> medium({Color? color}) => <BoxShadow>[
        BoxShadow(
          color: (color ?? AppColors.emeraldDark).withAlpha(24),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  /// Strong elevation shadow for modals and hero callouts.
  static List<BoxShadow> strong({Color? color}) => <BoxShadow>[
        BoxShadow(
          color: (color ?? AppColors.emeraldDark).withAlpha(38),
          blurRadius: 32,
          offset: const Offset(0, 12),
        ),
      ];

  /// Warm gold glow reserved for streak milestones and accent CTAs.
  static List<BoxShadow> glowGold({double intensity = 0.35}) => <BoxShadow>[
        BoxShadow(
          color: AppColors.gold.withAlpha((intensity.clamp(0.0, 1.0) * 255).round()),
          blurRadius: 24,
          spreadRadius: 1,
          offset: const Offset(0, 4),
        ),
      ];
}
