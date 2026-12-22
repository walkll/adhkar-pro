import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';

/// Standardized screen wrapper providing RTL directionality, [SafeArea],
/// theme-aware background color, and optional styled [AppBar].
class AppScaffold extends StatelessWidget {
  /// Creates an [AppScaffold].
  const AppScaffold({
    required this.body,
    super.key,
    this.title,
    this.appBar,
    this.actions,
    this.leading,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.padding,
    this.useSafeArea = true,
    this.textDirection = TextDirection.rtl,
    this.resizeToAvoidBottomInset = true,
  });

  /// Primary screen content.
  final Widget body;

  /// Optional centered title text rendered in a default themed [AppBar].
  final String? title;

  /// Optional custom [AppBar] overriding [title], [actions], and [leading].
  final PreferredSizeWidget? appBar;

  /// Trailing action widgets for the default [AppBar].
  final List<Widget>? actions;

  /// Optional leading widget for the default [AppBar].
  final Widget? leading;

  /// Optional bottom navigation bar widget.
  final Widget? bottomNavigationBar;

  /// Optional floating action button.
  final Widget? floatingActionButton;

  /// Optional padding applied around [body]. Defaults to none.
  final EdgeInsetsGeometry? padding;

  /// Whether to wrap [body] in a [SafeArea].
  final bool useSafeArea;

  /// Layout directionality. Defaults to [TextDirection.rtl].
  final TextDirection textDirection;

  /// Whether the scaffold should resize when the keyboard opens.
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final resolvedAppBar = appBar ??
        (title != null
            ? AppBar(
                title: Text(title!),
                leading: leading,
                actions: actions,
              )
            : null);

    Widget content = padding != null
        ? Padding(padding: padding!, child: body)
        : body;

    if (useSafeArea) {
      content = SafeArea(
        child: content,
      );
    }

    return Directionality(
      textDirection: textDirection,
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: resolvedAppBar,
        body: content,
        bottomNavigationBar: bottomNavigationBar,
        floatingActionButton: floatingActionButton,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      ),
    );
  }
}

/// Convenience helper for creating standard horizontal screen padding.
const EdgeInsets kDefaultScreenPadding = EdgeInsets.symmetric(
  horizontal: AppSpacing.lg,
  vertical: AppSpacing.md,
);
