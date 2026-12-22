import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import 'app_icon.dart';
import 'app_text.dart';

/// Centered empty state layout with an illustration container, headline,
/// supporting description, and optional call-to-action widget.
class AppEmptyState extends StatelessWidget {
  /// Creates an [AppEmptyState].
  const AppEmptyState({
    required this.icon,
    required this.title,
    super.key,
    this.subtitle,
    this.actionButton,
    this.iconColor,
  });

  /// Central illustrative icon displayed in a tinted circular emblem.
  final IconData icon;

  /// Primary message describing why the view is empty.
  final String title;

  /// Optional supporting guidance text.
  final String? subtitle;

  /// Optional action widget (typically an [AppButton]).
  final Widget? actionButton;

  /// Optional accent color for the icon emblem.
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final resolvedColor = iconColor ?? colors.accent;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppIcon(
              icon,
              size: 36,
              color: resolvedColor,
              backgroundColor: resolvedColor.withAlpha(28),
              containerStyle: AppIconContainerStyle.circle,
              containerSize: 80,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppText(
              title,
              style: AppTextStyle.headlineSmall,
              align: TextAlign.center,
            ),
            if (subtitle != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 300),
                child: AppText(
                  subtitle!,
                  style: AppTextStyle.bodySmall,
                  color: colors.textSecondary,
                  align: TextAlign.center,
                ),
              ),
            ],
            if (actionButton != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xxl),
              actionButton!,
            ],
          ],
        ),
      ),
    );
  }
}
