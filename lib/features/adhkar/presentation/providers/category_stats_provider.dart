import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/dhikr_progress_model.dart';
import 'adhkar_providers.dart';

/// Aggregated daily completion summary for a single adhkar category.
@immutable
class CategoryCompletionStats {
  /// Creates a [CategoryCompletionStats] value object.
  const CategoryCompletionStats({
    required this.completed,
    required this.total,
  });

  /// Empty fallback stats representing zero items.
  static const CategoryCompletionStats empty =
      CategoryCompletionStats(completed: 0, total: 0);

  /// Number of adhkar completed today inside the category.
  final int completed;

  /// Total number of adhkar in the category.
  final int total;

  /// Whether every dhikr in the category is completed today.
  bool get isComplete => total > 0 && completed >= total;

  /// Normalized completion progress ratio in `0.0..1.0`.
  double get progress => total == 0 ? 0 : (completed / total).clamp(0.0, 1.0);
}

/// Computes today's completion stats for the given category [slug].
final categoryStatsProvider =
    FutureProvider.family<CategoryCompletionStats, String>((ref, slug) async {
  // Watch progress controller so tiles recompute immediately on tap.
  ref.watch(dhikrProgressControllerProvider);
  final repo = ref.watch(adhkarRepositoryProvider);
  final items = await repo.getByCategory(slug);
  if (items.isEmpty) {
    return CategoryCompletionStats.empty;
  }

  final today = DateTime.now();
  var done = 0;
  for (final item in items) {
    final key = buildDhikrKey(
      categorySlug: item.categorySlug,
      arabicText: item.arabicText,
    );
    final count = await repo.getProgress(key, today);
    if (count >= item.repetition) {
      done += 1;
    }
  }
  return CategoryCompletionStats(completed: done, total: items.length);
});
