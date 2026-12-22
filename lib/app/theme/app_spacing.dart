import 'package:flutter/widgets.dart';

/// 8-point spacing scale used across all Adhkar Pro layouts.
abstract final class AppSpacing {
  /// Extra small spacing (`4.0`).
  static const double xs = 4;

  /// Small spacing (`8.0`).
  static const double sm = 8;

  /// Medium spacing (`12.0`).
  static const double md = 12;

  /// Large / default screen spacing (`16.0`).
  static const double lg = 16;

  /// Extra large spacing (`20.0`).
  static const double xl = 20;

  /// Double extra large spacing (`24.0`).
  static const double xxl = 24;

  /// Triple extra large spacing (`32.0`).
  static const double xxxl = 32;

  /// Huge section spacing (`48.0`).
  static const double huge = 48;

  /// Default horizontal screen padding (`16.0`).
  static const EdgeInsets screenHorizontal =
      EdgeInsets.symmetric(horizontal: lg);

  /// Default card internal padding (`20.0`).
  static const EdgeInsets cardPadding = EdgeInsets.all(xl);
}
