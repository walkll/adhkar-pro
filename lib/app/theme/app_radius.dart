import 'package:flutter/widgets.dart';

/// Border radius tokens and [BorderRadius] helpers for Adhkar Pro.
abstract final class AppRadius {
  /// Small radius (`8.0`).
  static const double sm = 8;

  /// Medium radius (`12.0`).
  static const double md = 12;

  /// Large radius (`16.0`).
  static const double lg = 16;

  /// Extra large radius (`20.0`).
  static const double xl = 20;

  /// Double extra large radius (`24.0`).
  static const double xxl = 24;

  /// Fully rounded pill radius (`999.0`).
  static const double pill = 999;

  /// Small circular [BorderRadius].
  static BorderRadius get smBorder => BorderRadius.circular(sm);

  /// Medium circular [BorderRadius].
  static BorderRadius get mdBorder => BorderRadius.circular(md);

  /// Large circular [BorderRadius].
  static BorderRadius get lgBorder => BorderRadius.circular(lg);

  /// Extra large circular [BorderRadius].
  static BorderRadius get xlBorder => BorderRadius.circular(xl);

  /// Double extra large circular [BorderRadius].
  static BorderRadius get xxlBorder => BorderRadius.circular(xxl);

  /// Pill circular [BorderRadius].
  static BorderRadius get pillBorder => BorderRadius.circular(pill);
}
