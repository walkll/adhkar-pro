import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

/// Semantic typography presets mapped directly to [AppTypography].
enum AppTextStyle {
  /// 32px Bold Amiri.
  displayLarge,

  /// 28px Bold Amiri.
  displayMedium,

  /// 24px Bold Amiri.
  displaySmall,

  /// 22px SemiBold Amiri.
  headlineLarge,

  /// 20px SemiBold Amiri.
  headlineMedium,

  /// 18px SemiBold Amiri.
  headlineSmall,

  /// 18px SemiBold Cairo.
  titleLarge,

  /// 16px SemiBold Cairo.
  titleMedium,

  /// 14px SemiBold Cairo.
  titleSmall,

  /// 18px Regular Noto Naskh Arabic (height 1.9).
  bodyLarge,

  /// 16px Regular Noto Naskh Arabic (height 1.8).
  bodyMedium,

  /// 14px Regular Noto Naskh Arabic (height 1.7).
  bodySmall,

  /// 16px Medium Cairo.
  labelLarge,

  /// 14px Medium Cairo.
  labelMedium,

  /// 12px Medium Cairo.
  labelSmall,
}

/// Theme-aware text widget that resolves font styles from [AppTypography].
class AppText extends StatelessWidget {
  /// Creates an [AppText] widget.
  const AppText(
    this.text, {
    super.key,
    this.style = AppTextStyle.bodyMedium,
    this.color,
    this.align,
    this.maxLines,
    this.overflow,
    this.fontWeight,
  });

  /// Text string to display.
  final String text;

  /// Semantic typography preset.
  final AppTextStyle style;

  /// Optional override color. Defaults to primary or secondary theme text.
  final Color? color;

  /// Optional text alignment.
  final TextAlign? align;

  /// Optional maximum number of rendered lines.
  final int? maxLines;

  /// Overflow strategy when [maxLines] is exceeded.
  final TextOverflow? overflow;

  /// Optional font weight override.
  final FontWeight? fontWeight;

  TextStyle _resolveStyle(AppColorsExtension colors) {
    final isMutedDefault =
        style == AppTextStyle.bodySmall || style == AppTextStyle.labelSmall;
    final defaultColor = isMutedDefault ? colors.textSecondary : colors.textPrimary;

    TextStyle base;
    switch (style) {
      case AppTextStyle.displayLarge:
        base = AppTypography.displayLarge;
      case AppTextStyle.displayMedium:
        base = AppTypography.displayMedium;
      case AppTextStyle.displaySmall:
        base = AppTypography.displaySmall;
      case AppTextStyle.headlineLarge:
        base = AppTypography.headlineLarge;
      case AppTextStyle.headlineMedium:
        base = AppTypography.headlineMedium;
      case AppTextStyle.headlineSmall:
        base = AppTypography.headlineSmall;
      case AppTextStyle.titleLarge:
        base = AppTypography.titleLarge;
      case AppTextStyle.titleMedium:
        base = AppTypography.titleMedium;
      case AppTextStyle.titleSmall:
        base = AppTypography.titleSmall;
      case AppTextStyle.bodyLarge:
        base = AppTypography.bodyLarge;
      case AppTextStyle.bodyMedium:
        base = AppTypography.bodyMedium;
      case AppTextStyle.bodySmall:
        base = AppTypography.bodySmall;
      case AppTextStyle.labelLarge:
        base = AppTypography.labelLarge;
      case AppTextStyle.labelMedium:
        base = AppTypography.labelMedium;
      case AppTextStyle.labelSmall:
        base = AppTypography.labelSmall;
    }

    return base.copyWith(
      color: color ?? defaultColor,
      fontWeight: fontWeight,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Text(
      text,
      textAlign: align,
      maxLines: maxLines,
      overflow: overflow ?? (maxLines != null ? TextOverflow.ellipsis : null),
      style: _resolveStyle(colors),
    );
  }
}
