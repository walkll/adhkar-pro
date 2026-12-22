import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_shadows.dart';
import '../../app/theme/app_spacing.dart';

/// Standard elevated surface container with `20px` rounded corners, optional
/// gradient, hairline border, and ripple tap handling.
class AppCard extends StatelessWidget {
  /// Creates an [AppCard].
  const AppCard({
    required this.child,
    super.key,
    this.onTap,
    this.onLongPress,
    this.padding = AppSpacing.cardPadding,
    this.color,
    this.gradient,
    this.borderRadius,
    this.borderColor,
    this.showShadow = true,
  });

  /// Content rendered inside the card.
  final Widget child;

  /// Optional tap callback enabling Material ink ripple feedback.
  final VoidCallback? onTap;

  /// Optional long-press callback (e.g., resetting a dhikr counter).
  final VoidCallback? onLongPress;

  /// Internal padding around [child]. Defaults to [AppSpacing.cardPadding].
  final EdgeInsetsGeometry padding;

  /// Optional background color overriding the active theme surface.
  final Color? color;

  /// Optional background gradient overriding [color].
  final Gradient? gradient;

  /// Optional custom radius. Defaults to [AppRadius.xlBorder].
  final BorderRadius? borderRadius;

  /// Optional custom border color overriding theme hairline border.
  final Color? borderColor;

  /// Whether to render a subtle ambient shadow beneath the card.
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radius = borderRadius ?? AppRadius.xlBorder;
    final resolvedBorder = borderColor ?? colors.border;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? colors.surface) : null,
        gradient: gradient,
        borderRadius: radius,
        border: Border.all(color: resolvedBorder),
        boxShadow: showShadow ? AppShadows.soft(color: colors.shadowColor) : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: onTap != null || onLongPress != null
            ? InkWell(
                onTap: onTap,
                onLongPress: onLongPress,
                borderRadius: radius,
                child: Padding(
                  padding: padding,
                  child: child,
                ),
              )
            : Padding(
                padding: padding,
                child: child,
              ),
      ),
    );
  }
}
