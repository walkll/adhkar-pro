import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';

/// Container presentation styles for [AppIcon].
enum AppIconContainerStyle {
  /// Icon only without background container.
  plain,

  /// Circular tinted background container.
  circle,

  /// Rounded square tinted background container.
  square,
}

/// Consistent icon wrapper supporting plain, circular, and rounded square
/// tinted containers.
class AppIcon extends StatelessWidget {
  /// Creates an [AppIcon].
  const AppIcon(
    this.icon, {
    super.key,
    this.size = 24,
    this.color,
    this.backgroundColor,
    this.containerStyle = AppIconContainerStyle.plain,
    this.containerSize,
    this.semanticLabel,
  });

  /// Material or custom [IconData].
  final IconData icon;

  /// Rendered glyph size in logical pixels.
  final double size;

  /// Foreground icon color. Defaults to theme primary color.
  final Color? color;

  /// Optional container background color. Defaults to tinted [color].
  final Color? backgroundColor;

  /// Presentation style for the optional surrounding container.
  final AppIconContainerStyle containerStyle;

  /// Optional explicit container diameter / width & height.
  final double? containerSize;

  /// Optional accessibility label announced by screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final resolvedColor = color ?? colors.primary;
    final glyph = Icon(
      icon,
      size: size,
      color: resolvedColor,
      semanticLabel: semanticLabel,
    );

    if (containerStyle == AppIconContainerStyle.plain) {
      return glyph;
    }

    final resolvedContainerSize = containerSize ?? (size + AppSpacing.xl);
    final resolvedBackground = backgroundColor ?? resolvedColor.withAlpha(32);

    return Container(
      width: resolvedContainerSize,
      height: resolvedContainerSize,
      decoration: BoxDecoration(
        color: resolvedBackground,
        shape: containerStyle == AppIconContainerStyle.circle
            ? BoxShape.circle
            : BoxShape.rectangle,
        borderRadius: containerStyle == AppIconContainerStyle.square
            ? AppRadius.mdBorder
            : null,
      ),
      alignment: Alignment.center,
      child: glyph,
    );
  }
}
