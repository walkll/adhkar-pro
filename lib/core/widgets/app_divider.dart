import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// Theme-aware hairline divider supporting RTL-safe start/end indents.
class AppDivider extends StatelessWidget {
  /// Creates an [AppDivider].
  const AppDivider({
    super.key,
    this.indent = 0,
    this.endIndent = 0,
    this.color,
    this.height = 1,
    this.thickness = 1,
  });

  /// Leading space from the start edge (right edge in RTL).
  final double indent;

  /// Trailing space from the end edge (left edge in RTL).
  final double endIndent;

  /// Optional line color overriding the active theme border token.
  final Color? color;

  /// Total vertical extent occupied by the divider.
  final double height;

  /// Stroke thickness of the rendered line.
  final double thickness;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Divider(
      indent: indent,
      endIndent: endIndent,
      height: height,
      thickness: thickness,
      color: color ?? colors.border,
    );
  }
}
