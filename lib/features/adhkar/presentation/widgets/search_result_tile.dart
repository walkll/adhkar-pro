import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text.dart';
import '../providers/search_provider.dart';

/// Displays a single matched search result with its category label and
/// gold-highlighted matching text fragment.
class SearchResultTile extends StatelessWidget {
  /// Creates a [SearchResultTile].
  const SearchResultTile({
    required this.item,
    required this.query,
    required this.onTap,
    super.key,
  });

  /// Matched dhikr + category pair.
  final SearchResultItem item;

  /// Raw query string highlighted inside the Arabic preview.
  final String query;

  /// Navigation callback invoked when the tile is tapped.
  final VoidCallback onTap;

  TextSpan _buildHighlightedSpan({
    required String source,
    required String rawQuery,
    required AppColorsExtension colors,
  }) {
    final trimmed = rawQuery.trim();
    final baseStyle = AppTypography.bodyMedium.copyWith(
      color: colors.textPrimary,
    );
    if (trimmed.isEmpty) {
      return TextSpan(text: source, style: baseStyle);
    }

    final lowerSource = source.toLowerCase();
    final lowerQuery = trimmed.toLowerCase();
    final index = lowerSource.indexOf(lowerQuery);
    if (index == -1) {
      return TextSpan(text: source, style: baseStyle);
    }

    return TextSpan(
      children: <InlineSpan>[
        if (index > 0)
          TextSpan(text: source.substring(0, index), style: baseStyle),
        TextSpan(
          text: source.substring(index, index + trimmed.length),
          style: baseStyle.copyWith(
            color: colors.accent,
            fontWeight: FontWeight.w700,
            backgroundColor: colors.accentSoft,
          ),
        ),
        if (index + trimmed.length < source.length)
          TextSpan(
            text: source.substring(index + trimmed.length),
            style: baseStyle,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final categoryName = item.category?.nameAr ?? item.dhikr.categorySlug;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          RichText(
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            text: _buildHighlightedSpan(
              source: item.dhikr.arabicText,
              rawQuery: query,
              colors: colors,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: AppRadius.smBorder,
                ),
                child: AppText(
                  categoryName,
                  style: AppTextStyle.labelSmall,
                  color: colors.primary,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.chevron_left_rounded,
                size: 18,
                color: colors.textSecondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
