import 'package:flutter/material.dart';

/// Core color tokens for the Adhkar Pro design system.
///
/// Direct access to [AppColors] should be reserved for theme definitions and
/// static constants. Widgets should prefer reading colors from
/// `Theme.of(context).extension<AppColorsExtension>()`.
abstract final class AppColors {
  // Primary palette
  /// Deep emerald primary brand color (`#0F5132`).
  static const Color deepEmerald = Color(0xFF0F5132);

  /// Lighter emerald for dark surfaces and hover states (`#1A7A4A`).
  static const Color emeraldLight = Color(0xFF1A7A4A);

  /// Darker emerald for pressed states and deep gradients (`#0A3D24`).
  static const Color emeraldDark = Color(0xFF0A3D24);

  // Accent palette
  /// Antique gold accent color (`#D4AF37`).
  static const Color gold = Color(0xFFD4AF37);

  /// Bright gold accent for highlights and dark mode legibility (`#E8C55A`).
  static const Color goldLight = Color(0xFFE8C55A);

  /// Deep gold for high-contrast light mode accents (`#A88A2A`).
  static const Color goldDark = Color(0xFFA88A2A);

  // Light theme neutrals
  /// Warm ivory scaffold background for light mode (`#FAF9F6`).
  static const Color bgLight = Color(0xFFFAF9F6);

  /// Pure white card and modal surface for light mode (`#FFFFFF`).
  static const Color surfaceLight = Color(0xFFFFFFFF);

  /// Primary text color on light surfaces (`#1A1A1A`).
  static const Color textPrimaryLight = Color(0xFF1A1A1A);

  /// Secondary muted text color on light surfaces (`#6B6B6B`).
  static const Color textSecondaryLight = Color(0xFF6B6B6B);

  /// Subtle border color on light surfaces (`#E5E3DD`).
  static const Color borderLight = Color(0xFFE5E3DD);

  // Dark theme neutrals
  /// Deep charcoal scaffold background for dark mode (`#121212`).
  static const Color bgDark = Color(0xFF121212);

  /// Elevated card surface for dark mode (`#1E1E1E`).
  static const Color surfaceDark = Color(0xFF1E1E1E);

  /// Primary text color on dark surfaces (`#F5F5F5`).
  static const Color textPrimaryDark = Color(0xFFF5F5F5);

  /// Secondary muted text color on dark surfaces (`#A0A0A0`).
  static const Color textSecondaryDark = Color(0xFFA0A0A0);

  /// Subtle border color on dark surfaces (`#2A2A2A`).
  static const Color borderDark = Color(0xFF2A2A2A);

  // AMOLED theme neutrals
  /// Pure black scaffold background for OLED displays (`#000000`).
  static const Color bgAmoled = Color(0xFF000000);

  /// Near-black card surface for AMOLED mode (`#0A0A0A`).
  static const Color surfaceAmoled = Color(0xFF0A0A0A);

  /// Hairline border color on AMOLED surfaces (`#1F1F1F`).
  static const Color borderAmoled = Color(0xFF1F1F1F);

  // Semantic colors
  /// Success state color (`#2E7D32`).
  static const Color success = Color(0xFF2E7D32);

  /// Error and destructive action color (`#C62828`).
  static const Color error = Color(0xFFC62828);

  /// Warning state color (`#F9A825`).
  static const Color warning = Color(0xFFF9A825);

  /// Informational state color (`#1565C0`).
  static const Color info = Color(0xFF1565C0);

  // Shimmer palette
  /// Base shimmer color for light mode skeletons.
  static const Color shimmerBaseLight = Color(0xFFEBE8E1);

  /// Highlight shimmer color for light mode skeletons.
  static const Color shimmerHighlightLight = Color(0xFFF7F5F0);

  /// Base shimmer color for dark mode skeletons.
  static const Color shimmerBaseDark = Color(0xFF242424);

  /// Highlight shimmer color for dark mode skeletons.
  static const Color shimmerHighlightDark = Color(0xFF333333);

  /// Base shimmer color for AMOLED mode skeletons.
  static const Color shimmerBaseAmoled = Color(0xFF141414);

  /// Highlight shimmer color for AMOLED mode skeletons.
  static const Color shimmerHighlightAmoled = Color(0xFF262626);

  // 12 distinct category colors
  /// Morning adhkar accent color.
  static const Color categoryMorning = Color(0xFFC58B1E);

  /// Evening adhkar accent color.
  static const Color categoryEvening = Color(0xFF0F5132);

  /// Sleep adhkar accent color.
  static const Color categorySleep = Color(0xFF2E4369);

  /// Waking up adhkar accent color.
  static const Color categoryWaking = Color(0xFFB87A14);

  /// After prayer adhkar accent color.
  static const Color categoryAfterPrayer = Color(0xFF146C43);

  /// Before prayer / Wudu adhkar accent color.
  static const Color categoryBeforePrayer = Color(0xFF1C5E5C);

  /// Travel adhkar accent color.
  static const Color categoryTravel = Color(0xFF3B5B6E);

  /// Food and drink adhkar accent color.
  static const Color categoryFood = Color(0xFF7A542E);

  /// Sickness and healing adhkar accent color.
  static const Color categorySickness = Color(0xFF8B3A3A);

  /// Distress and relief adhkar accent color.
  static const Color categoryDistress = Color(0xFF4B4453);

  /// Istighfar and repentance accent color.
  static const Color categoryIstighfar = Color(0xFF1F5F4A);

  /// Quran and Sunnah duas accent color.
  static const Color categoryQuran = Color(0xFF8C6D1F);

  /// Ordered list of the 12 category colors for dynamic assignment.
  static const List<Color> categoryPalette = <Color>[
    categoryMorning,
    categoryEvening,
    categorySleep,
    categoryWaking,
    categoryAfterPrayer,
    categoryBeforePrayer,
    categoryTravel,
    categoryFood,
    categorySickness,
    categoryDistress,
    categoryIstighfar,
    categoryQuran,
  ];
}

/// Theme-aware color tokens accessed via
/// `Theme.of(context).extension<AppColorsExtension>()`.
@immutable
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  /// Creates an [AppColorsExtension] with all required surface and text tokens.
  const AppColorsExtension({
    required this.background,
    required this.surface,
    required this.surfaceSubtle,
    required this.primary,
    required this.primaryContainer,
    required this.accent,
    required this.accentSoft,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.success,
    required this.error,
    required this.warning,
    required this.info,
    required this.shimmerBase,
    required this.shimmerHighlight,
    required this.shadowColor,
  });

  /// Scaffold background color.
  final Color background;

  /// Elevated card and sheet surface color.
  final Color surface;

  /// Subtle recessed surface color for pills, fields, and secondary rows.
  final Color surfaceSubtle;

  /// Primary emerald brand color tuned for the current brightness.
  final Color primary;

  /// Soft tinted emerald container background.
  final Color primaryContainer;

  /// Gold accent color tuned for the current brightness.
  final Color accent;

  /// Soft tinted gold container background.
  final Color accentSoft;

  /// High-contrast primary text color.
  final Color textPrimary;

  /// Secondary muted text color.
  final Color textSecondary;

  /// Subtle divider and outline border color.
  final Color border;

  /// Semantic success color.
  final Color success;

  /// Semantic error color.
  final Color error;

  /// Semantic warning color.
  final Color warning;

  /// Semantic informational color.
  final Color info;

  /// Base skeleton shimmer color.
  final Color shimmerBase;

  /// Highlight skeleton shimmer color.
  final Color shimmerHighlight;

  /// Base shadow tint color.
  final Color shadowColor;

  /// Light theme extension preset.
  static const AppColorsExtension light = AppColorsExtension(
    background: AppColors.bgLight,
    surface: AppColors.surfaceLight,
    surfaceSubtle: Color(0xFFF2F0EA),
    primary: AppColors.deepEmerald,
    primaryContainer: Color(0xFFE7F0EB),
    accent: AppColors.goldDark,
    accentSoft: Color(0xFFF9F3DF),
    textPrimary: AppColors.textPrimaryLight,
    textSecondary: AppColors.textSecondaryLight,
    border: AppColors.borderLight,
    success: AppColors.success,
    error: AppColors.error,
    warning: AppColors.warning,
    info: AppColors.info,
    shimmerBase: AppColors.shimmerBaseLight,
    shimmerHighlight: AppColors.shimmerHighlightLight,
    shadowColor: Color(0xFF0A3D24),
  );

  /// Dark theme extension preset.
  static const AppColorsExtension dark = AppColorsExtension(
    background: AppColors.bgDark,
    surface: AppColors.surfaceDark,
    surfaceSubtle: Color(0xFF262626),
    primary: AppColors.emeraldLight,
    primaryContainer: Color(0xFF153123),
    accent: AppColors.gold,
    accentSoft: Color(0xFF2B2512),
    textPrimary: AppColors.textPrimaryDark,
    textSecondary: AppColors.textSecondaryDark,
    border: AppColors.borderDark,
    success: Color(0xFF66BB6A),
    error: Color(0xFFEF5350),
    warning: Color(0xFFFFCA28),
    info: Color(0xFF42A5F5),
    shimmerBase: AppColors.shimmerBaseDark,
    shimmerHighlight: AppColors.shimmerHighlightDark,
    shadowColor: Color(0xFF000000),
  );

  /// AMOLED pure-black theme extension preset.
  static const AppColorsExtension amoled = AppColorsExtension(
    background: AppColors.bgAmoled,
    surface: AppColors.surfaceAmoled,
    surfaceSubtle: Color(0xFF151515),
    primary: AppColors.emeraldLight,
    primaryContainer: Color(0xFF0D2419),
    accent: AppColors.goldLight,
    accentSoft: Color(0xFF221D0E),
    textPrimary: AppColors.textPrimaryDark,
    textSecondary: AppColors.textSecondaryDark,
    border: AppColors.borderAmoled,
    success: Color(0xFF66BB6A),
    error: Color(0xFFEF5350),
    warning: Color(0xFFFFCA28),
    info: Color(0xFF42A5F5),
    shimmerBase: AppColors.shimmerBaseAmoled,
    shimmerHighlight: AppColors.shimmerHighlightAmoled,
    shadowColor: Color(0xFF000000),
  );

  @override
  AppColorsExtension copyWith({
    Color? background,
    Color? surface,
    Color? surfaceSubtle,
    Color? primary,
    Color? primaryContainer,
    Color? accent,
    Color? accentSoft,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? success,
    Color? error,
    Color? warning,
    Color? info,
    Color? shimmerBase,
    Color? shimmerHighlight,
    Color? shadowColor,
  }) {
    return AppColorsExtension(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      primary: primary ?? this.primary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      success: success ?? this.success,
      error: error ?? this.error,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
      shadowColor: shadowColor ?? this.shadowColor,
    );
  }

  @override
  AppColorsExtension lerp(ThemeExtension<AppColorsExtension>? other, double t) {
    if (other is! AppColorsExtension) {
      return this;
    }
    return AppColorsExtension(
      background: Color.lerp(background, other.background, t) ?? background,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      surfaceSubtle:
          Color.lerp(surfaceSubtle, other.surfaceSubtle, t) ?? surfaceSubtle,
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      primaryContainer: Color.lerp(primaryContainer, other.primaryContainer, t) ??
          primaryContainer,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t) ?? accentSoft,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      border: Color.lerp(border, other.border, t) ?? border,
      success: Color.lerp(success, other.success, t) ?? success,
      error: Color.lerp(error, other.error, t) ?? error,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      info: Color.lerp(info, other.info, t) ?? info,
      shimmerBase: Color.lerp(shimmerBase, other.shimmerBase, t) ?? shimmerBase,
      shimmerHighlight:
          Color.lerp(shimmerHighlight, other.shimmerHighlight, t) ??
              shimmerHighlight,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t) ?? shadowColor,
    );
  }
}

/// Convenience getter for reading [AppColorsExtension] from [BuildContext].
extension AppColorsBuildContext on BuildContext {
  /// Returns the active [AppColorsExtension], falling back to light if absent.
  AppColorsExtension get appColors =>
      Theme.of(this).extension<AppColorsExtension>() ??
      AppColorsExtension.light;
}
