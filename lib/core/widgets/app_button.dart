import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_shadows.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';

/// Visual style variants for [AppButton].
enum AppButtonVariant {
  /// Solid emerald button with subtle gold accent border/glow.
  primary,

  /// Outlined emerald button on a transparent surface.
  secondary,

  /// Minimal text-only action button.
  ghost,

  /// Circular icon-only button meeting minimum touch targets.
  icon,
}

/// Size tokens for [AppButton].
enum AppButtonSize {
  /// Compact button (`40px` height).
  sm,

  /// Default button (`48px` height).
  md,

  /// Prominent primary button (`56px` height).
  lg,
}

/// Versatile, RTL-aware button component implementing Adhkar Pro styling.
class AppButton extends StatelessWidget {
  /// Creates an [AppButton].
  const AppButton({
    required this.onPressed,
    super.key,
    this.label,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.md,
    this.isLoading = false,
    this.fullWidth = false,
    this.tooltip,
  }) : assert(
          variant == AppButtonVariant.icon || label != null || icon != null,
          'Provide a label or icon for AppButton.',
        );

  /// Callback invoked when the button is tapped. Disabled when `null`.
  final VoidCallback? onPressed;

  /// Optional text label displayed inside the button.
  final String? label;

  /// Optional leading icon (or centered icon for [AppButtonVariant.icon]).
  final IconData? icon;

  /// Visual variant controlling fill, border, and foreground colors.
  final AppButtonVariant variant;

  /// Size preset controlling height, padding, and icon scale.
  final AppButtonSize size;

  /// When `true`, displays a progress indicator and blocks taps.
  final bool isLoading;

  /// When `true`, expands horizontally to fill the parent width.
  final bool fullWidth;

  /// Optional semantic tooltip for icon-only buttons.
  final String? tooltip;

  double get _height {
    switch (size) {
      case AppButtonSize.sm:
        return 40;
      case AppButtonSize.md:
        return 48;
      case AppButtonSize.lg:
        return 56;
    }
  }

  double get _iconSize {
    switch (size) {
      case AppButtonSize.sm:
        return 18;
      case AppButtonSize.md:
        return 20;
      case AppButtonSize.lg:
        return 22;
    }
  }

  EdgeInsets get _padding {
    switch (size) {
      case AppButtonSize.sm:
        return const EdgeInsets.symmetric(horizontal: AppSpacing.lg);
      case AppButtonSize.md:
        return const EdgeInsets.symmetric(horizontal: AppSpacing.xxl);
      case AppButtonSize.lg:
        return const EdgeInsets.symmetric(horizontal: AppSpacing.xxxl);
    }
  }

  TextStyle _textStyle(Color color) {
    switch (size) {
      case AppButtonSize.sm:
        return AppTypography.labelSmall.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        );
      case AppButtonSize.md:
        return AppTypography.labelMedium.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        );
      case AppButtonSize.lg:
        return AppTypography.labelLarge.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final effectiveOnPressed = isLoading ? null : onPressed;

    if (variant == AppButtonVariant.icon) {
      final iconButton = Material(
        color: colors.surfaceSubtle,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: effectiveOnPressed,
          customBorder: const CircleBorder(),
          child: Container(
            width: _height,
            height: _height,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: colors.border),
            ),
            alignment: Alignment.center,
            child: isLoading
                ? SizedBox(
                    width: _iconSize,
                    height: _iconSize,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.primary,
                    ),
                  )
                : Icon(
                    icon,
                    size: _iconSize,
                    color: effectiveOnPressed == null
                        ? colors.textSecondary
                        : colors.textPrimary,
                  ),
          ),
        ),
      );
      return tooltip != null
          ? Tooltip(message: tooltip!, child: iconButton)
          : iconButton;
    }

    final isDisabled = effectiveOnPressed == null;
    final foregroundColor = variant == AppButtonVariant.primary
        ? Colors.white
        : isDisabled
            ? colors.textSecondary
            : colors.primary;

    final child = isLoading
        ? SizedBox(
            width: _iconSize,
            height: _iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: foregroundColor,
            ),
          )
        : Row(
            mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: _iconSize, color: foregroundColor),
                if (label != null) const SizedBox(width: AppSpacing.sm),
              ],
              if (label != null)
                Flexible(
                  child: Text(
                    label!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _textStyle(foregroundColor),
                  ),
                ),
            ],
          );

    Widget button;
    switch (variant) {
      case AppButtonVariant.primary:
        button = DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AppRadius.pillBorder,
            gradient: isDisabled
                ? null
                : const LinearGradient(
                    colors: <Color>[
                      AppColors.deepEmerald,
                      AppColors.emeraldLight,
                    ],
                  ),
            color: isDisabled ? colors.border : null,
            border: isDisabled
                ? null
                : Border.all(
                    color: AppColors.gold.withAlpha(90),
                  ),
            boxShadow: isDisabled ? null : AppShadows.soft(),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: AppRadius.pillBorder,
            child: InkWell(
              onTap: effectiveOnPressed,
              borderRadius: AppRadius.pillBorder,
              child: Container(
                height: _height,
                padding: _padding,
                alignment: Alignment.center,
                child: child,
              ),
            ),
          ),
        );
      case AppButtonVariant.secondary:
        button = Material(
          color: Colors.transparent,
          borderRadius: AppRadius.pillBorder,
          child: InkWell(
            onTap: effectiveOnPressed,
            borderRadius: AppRadius.pillBorder,
            child: Container(
              height: _height,
              padding: _padding,
              decoration: BoxDecoration(
                borderRadius: AppRadius.pillBorder,
                border: Border.all(
                  color: isDisabled ? colors.border : colors.primary,
                  width: 1.2,
                ),
              ),
              alignment: Alignment.center,
              child: child,
            ),
          ),
        );
      case AppButtonVariant.ghost:
        button = Material(
          color: Colors.transparent,
          borderRadius: AppRadius.mdBorder,
          child: InkWell(
            onTap: effectiveOnPressed,
            borderRadius: AppRadius.mdBorder,
            child: Container(
              height: _height,
              padding: _padding,
              alignment: Alignment.center,
              child: child,
            ),
          ),
        );
      case AppButtonVariant.icon:
        button = const SizedBox.shrink();
    }

    return fullWidth
        ? SizedBox(width: double.infinity, child: button)
        : button;
  }
}
