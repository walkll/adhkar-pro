import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text.dart';
import '../providers/search_provider.dart';
import '../widgets/search_result_tile.dart';

/// Instant local search screen supporting 300ms debounce, diacritic-insensitive
/// Arabic matching, highlighted matches, and persisted recent searches.
class SearchScreen extends ConsumerStatefulWidget {
  /// Creates a [SearchScreen].
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyRecent(String term) {
    _controller
      ..text = term
      ..selection = TextSelection.fromPosition(
        TextPosition(offset: term.length),
      );
    ref.read(searchControllerProvider.notifier).submitQuery(term);
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchControllerProvider);
    final notifier = ref.read(searchControllerProvider.notifier);

    return AppScaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'رجوع',
          icon: const Icon(Icons.arrow_forward_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: (value) {
            notifier.onQueryChanged(value);
            setState(() {});
          },
          onSubmitted: notifier.submitQuery,
          decoration: InputDecoration(
            hintText: 'ابحث في الأذكار أو الأقسام...',
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            suffixIcon: _controller.text.isNotEmpty
                ? IconButton(
                    tooltip: 'مسح',
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () {
                      _controller.clear();
                      notifier.onQueryChanged('');
                      setState(() {});
                    },
                  )
                : null,
          ),
        ),
      ),
      body: searchState.isSearching
          ? const Center(child: CircularProgressIndicator())
          : searchState.query.trim().isEmpty
              ? _RecentSearchesView(
                  recent: searchState.recentSearches,
                  onTapTerm: _applyRecent,
                  onClear: notifier.clearRecent,
                )
              : searchState.results.isEmpty
                  ? const AppEmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'لا توجد نتائج',
                      subtitle: 'جرّب كلمات أقصر أو ابحث باسم القسم أو المصدر.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      itemCount: searchState.results.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final item = searchState.results[index];
                        return SearchResultTile(
                          item: item,
                          query: searchState.query,
                          onTap: () {
                            notifier.submitQuery(searchState.query);
                            Navigator.of(context).pushNamed(
                              '/dhikr',
                              arguments: item.dhikr.id,
                            );
                          },
                        );
                      },
                    ),
    );
  }
}

class _RecentSearchesView extends StatelessWidget {
  const _RecentSearchesView({
    required this.recent,
    required this.onTapTerm,
    required this.onClear,
  });

  final List<String> recent;
  final ValueChanged<String> onTapTerm;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    if (recent.isEmpty) {
      return const AppEmptyState(
        icon: Icons.search_rounded,
        title: 'ابحث في حصن المسلم',
        subtitle: 'يمكنك البحث بنص الذكر أو اسم القسم أو المصدر.',
      );
    }

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const AppText(
                'عمليات البحث الأخيرة',
                style: AppTextStyle.titleSmall,
              ),
              TextButton(
                onPressed: onClear,
                child: const Text('مسح السجل'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: recent
                .map(
                  (term) => InkWell(
                    borderRadius: AppRadius.pillBorder,
                    onTap: () => onTapTerm(term),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceSubtle,
                        borderRadius: AppRadius.pillBorder,
                        border: Border.all(color: colors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.history_rounded,
                            size: 16,
                            color: colors.textSecondary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          AppText(
                            term,
                            style: AppTextStyle.labelSmall,
                            color: colors.textPrimary,
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
