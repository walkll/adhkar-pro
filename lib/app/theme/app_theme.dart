import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Material 3 [ThemeData] factory providing Light, Dark, and AMOLED themes.
abstract final class AppTheme {
  /// Warm ivory light theme with deep emerald and antique gold accents.
  static ThemeData light() => _buildTheme(
        brightness: Brightness.light,
        ext: AppColorsExtension.light,
        overlayStyle: SystemUiOverlayStyle.dark,
      );

  /// Refined charcoal dark theme tuned for low-light reading comfort.
  static ThemeData dark() => _buildTheme(
        brightness: Brightness.dark,
        ext: AppColorsExtension.dark,
        overlayStyle: SystemUiOverlayStyle.light,
      );

  /// Pure black AMOLED theme engineered for OLED power savings.
  static ThemeData amoled() => _buildTheme(
        brightness: Brightness.dark,
        ext: AppColorsExtension.amoled,
        overlayStyle: SystemUiOverlayStyle.light,
      );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required AppColorsExtension ext,
    required SystemUiOverlayStyle overlayStyle,
  }) {
    final isLight = brightness == Brightness.light;
    final seededScheme = ColorScheme.fromSeed(
      seedColor: AppColors.deepEmerald,
      brightness: brightness,
      primary: ext.primary,
      secondary: ext.accent,
      surface: ext.surface,
      error: ext.error,
    ).copyWith(
      onPrimary: Colors.white,
      onSecondary: isLight ? AppColors.textPrimaryLight : AppColors.bgAmoled,
      onSurface: ext.textPrimary,
      surfaceContainerHighest: ext.surfaceSubtle,
      outline: ext.border,
    );

    final textTheme = AppTypography.buildTextTheme(
      primaryColor: ext.textPrimary,
      secondaryColor: ext.textSecondary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: AppTypography.fontFamilyUI,
      fontFamilyFallback: AppTypography.fontFamilyFallback,
      colorScheme: seededScheme,
      scaffoldBackgroundColor: ext.background,
      textTheme: textTheme,
      dividerTheme: DividerThemeData(
        color: ext.border,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: ext.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        systemOverlayStyle: overlayStyle,
        titleTextStyle: AppTypography.titleLarge.copyWith(
          color: ext.textPrimary,
        ),
        iconTheme: IconThemeData(color: ext.textPrimary),
      ),
      cardTheme: CardTheme(
        color: ext.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shadowColor: ext.shadowColor.withAlpha(18),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.xlBorder,
          side: BorderSide(color: ext.border),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ext.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.pillBorder),
          textStyle: AppTypography.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ext.primary,
          minimumSize: const Size(48, 48),
          side: BorderSide(color: ext.primary, width: 1.2),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.pillBorder),
          textStyle: AppTypography.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ext.primary,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.mdBorder),
          textStyle: AppTypography.labelMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ext.surfaceSubtle,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        hintStyle: AppTypography.labelMedium.copyWith(color: ext.textSecondary),
        border: OutlineInputBorder(
          borderRadius: AppRadius.lgBorder,
          borderSide: BorderSide(color: ext.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.lgBorder,
          borderSide: BorderSide(color: ext.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.lgBorder,
          borderSide: BorderSide(color: ext.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.lgBorder,
          borderSide: BorderSide(color: ext.error),
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[ext],
    );
  }
}
