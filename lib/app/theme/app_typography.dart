import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography scale and font family constants for Adhkar Pro.
///
/// Uses:
/// - `Amiri` for headings and prominent Arabic display text.
/// - `Noto Naskh Arabic` for comfortable long-form dhikr reading (1.7–1.9 lh).
/// - `Cairo` for crisp UI labels, buttons, and tabular numerals.
abstract final class AppTypography {
  /// Display typeface family name.
  static const String fontFamilyDisplay = 'Amiri';

  /// Arabic body typeface family name.
  static const String fontFamilyBody = 'Noto Naskh Arabic';

  /// UI labels and controls typeface family name.
  static const String fontFamilyUI = 'Cairo';

  /// Fallback font list applied across all theme text styles.
  static const List<String> fontFamilyFallback = <String>[
    fontFamilyUI,
    fontFamilyBody,
  ];

  // Display styles (Amiri, bold)
  /// Largest heading style (32, bold, Amiri).
  static TextStyle get displayLarge => GoogleFonts.amiri(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.4,
      ).copyWith(fontFamilyFallback: fontFamilyFallback);

  /// Medium display heading style (28, bold, Amiri).
  static TextStyle get displayMedium => GoogleFonts.amiri(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.45,
      ).copyWith(fontFamilyFallback: fontFamilyFallback);

  /// Small display heading style (24, bold, Amiri).
  static TextStyle get displaySmall => GoogleFonts.amiri(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.5,
      ).copyWith(fontFamilyFallback: fontFamilyFallback);

  // Headline styles (Amiri, semibold)
  /// Large headline style (22, semibold, Amiri).
  static TextStyle get headlineLarge => GoogleFonts.amiri(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 1.5,
      ).copyWith(fontFamilyFallback: fontFamilyFallback);

  /// Medium headline style (20, semibold, Amiri).
  static TextStyle get headlineMedium => GoogleFonts.amiri(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.55,
      ).copyWith(fontFamilyFallback: fontFamilyFallback);

  /// Small headline style (18, semibold, Amiri).
  static TextStyle get headlineSmall => GoogleFonts.amiri(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.6,
      ).copyWith(fontFamilyFallback: fontFamilyFallback);

  // Title styles (Cairo, semibold)
  /// Large UI title style (18, semibold, Cairo).
  static TextStyle get titleLarge => GoogleFonts.cairo(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ).copyWith(fontFamilyFallback: fontFamilyFallback);

  /// Medium UI title style (16, semibold, Cairo).
  static TextStyle get titleMedium => GoogleFonts.cairo(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ).copyWith(fontFamilyFallback: fontFamilyFallback);

  /// Small UI title style (14, semibold, Cairo).
  static TextStyle get titleSmall => GoogleFonts.cairo(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ).copyWith(fontFamilyFallback: fontFamilyFallback);

  // Body styles (Noto Naskh Arabic, regular, generous line-height)
  /// Primary dhikr reading style (18, regular, Noto Naskh Arabic, height 1.9).
  static TextStyle get bodyLarge => GoogleFonts.notoNaskhArabic(
        fontSize: 18,
        fontWeight: FontWeight.w400,
        height: 1.9,
      ).copyWith(fontFamilyFallback: fontFamilyFallback);

  /// Secondary dhikr or prose style (16, regular, Noto Naskh Arabic, height 1.8).
  static TextStyle get bodyMedium => GoogleFonts.notoNaskhArabic(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.8,
      ).copyWith(fontFamilyFallback: fontFamilyFallback);

  /// Compact Arabic prose or reference style (14, regular, Noto Naskh, height 1.7).
  static TextStyle get bodySmall => GoogleFonts.notoNaskhArabic(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.7,
      ).copyWith(fontFamilyFallback: fontFamilyFallback);

  // Label styles (Cairo, medium)
  /// Large button and control label style (16, medium, Cairo).
  static TextStyle get labelLarge => GoogleFonts.cairo(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 1.25,
      ).copyWith(fontFamilyFallback: fontFamilyFallback);

  /// Medium button, tab, and chip label style (14, medium, Cairo).
  static TextStyle get labelMedium => GoogleFonts.cairo(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.25,
      ).copyWith(fontFamilyFallback: fontFamilyFallback);

  /// Small metadata and caption label style (12, medium, Cairo).
  static TextStyle get labelSmall => GoogleFonts.cairo(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.25,
      ).copyWith(fontFamilyFallback: fontFamilyFallback);

  /// Builds a color-applied Material 3 [TextTheme] from the Adhkar Pro scale.
  static TextTheme buildTextTheme({
    required Color primaryColor,
    required Color secondaryColor,
  }) {
    return TextTheme(
      displayLarge: displayLarge.copyWith(color: primaryColor),
      displayMedium: displayMedium.copyWith(color: primaryColor),
      displaySmall: displaySmall.copyWith(color: primaryColor),
      headlineLarge: headlineLarge.copyWith(color: primaryColor),
      headlineMedium: headlineMedium.copyWith(color: primaryColor),
      headlineSmall: headlineSmall.copyWith(color: primaryColor),
      titleLarge: titleLarge.copyWith(color: primaryColor),
      titleMedium: titleMedium.copyWith(color: primaryColor),
      titleSmall: titleSmall.copyWith(color: primaryColor),
      bodyLarge: bodyLarge.copyWith(color: primaryColor),
      bodyMedium: bodyMedium.copyWith(color: primaryColor),
      bodySmall: bodySmall.copyWith(color: secondaryColor),
      labelLarge: labelLarge.copyWith(color: primaryColor),
      labelMedium: labelMedium.copyWith(color: primaryColor),
      labelSmall: labelSmall.copyWith(color: secondaryColor),
    );
  }
}
