import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../../app/theme/theme_provider.dart';
import '../../../../core/utils/date_utils.dart';
import '../../data/datasources/isar_database.dart';
import '../../data/models/category_model.dart';
import '../../data/models/dhikr_model.dart';
import '../../data/models/dhikr_progress_model.dart';
import '../../data/repositories/adhkar_repository.dart';

/// Provides the local Isar + SharedPreferences [AdhkarRepository].
final adhkarRepositoryProvider = Provider<AdhkarRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AdhkarRepositoryImpl(prefs: prefs);
});

/// Loads all ordered adhkar categories once from Isar.
final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) {
  final repo = ref.watch(adhkarRepositoryProvider);
  return repo.getAllCategories();
});

/// Watches ordered adhkar categories for reactive UI updates.
final categoriesStreamProvider = StreamProvider<List<CategoryModel>>((ref) {
  final repo = ref.watch(adhkarRepositoryProvider);
  return repo.watchCategories();
});

/// Loads ordered adhkar belonging to a specific category [slug].
final dhikrsByCategoryProvider =
    FutureProvider.family<List<DhikrModel>, String>((ref, slug) {
  final repo = ref.watch(adhkarRepositoryProvider);
  return repo.getByCategory(slug);
});

/// Watches ordered adhkar belonging to a specific category [slug].
final dhikrsByCategoryStreamProvider =
    StreamProvider.family<List<DhikrModel>, String>((ref, slug) {
  final repo = ref.watch(adhkarRepositoryProvider);
  return repo.watchByCategory(slug);
});

/// Picks a deterministic "Dhikr of the Day" using a hash of today's date.
final dailyDhikrProvider = FutureProvider<DhikrModel?>((ref) async {
  final all = await IsarDatabase.instance.dhikrModels.where().findAll();
  if (all.isEmpty) {
    return null;
  }
  final today = todayMidnight;
  final seed = '${today.year}-${today.month}-${today.day}';
  var hash = 0;
  for (final code in seed.codeUnits) {
    hash = ((hash * 31) + code) & 0x7FFFFFFF;
  }
  return all[hash % all.length];
});

/// Manages today's repetition counts for every dhikr keyed by `dhikrKey`.
class DhikrProgressController extends StateNotifier<Map<String, int>> {
  /// Creates a [DhikrProgressController].
  DhikrProgressController(this._repository) : super(const <String, int>{});

  final AdhkarRepository _repository;

  /// Loads today's saved count for [dhikr] into state if not cached yet.
  Future<int> loadTodayCount(DhikrModel dhikr) async {
    final key = buildDhikrKey(
      categorySlug: dhikr.categorySlug,
      arabicText: dhikr.arabicText,
    );
    final count = await _repository.getProgress(key, DateTime.now());
    state = <String, int>{...state, key: count};
    return count;
  }

  /// Increments today's progress for [dhikr] up to [DhikrModel.repetition].
  Future<bool> increment(DhikrModel dhikr) async {
    final key = buildDhikrKey(
      categorySlug: dhikr.categorySlug,
      arabicText: dhikr.arabicText,
    );
    final current = state[key] ?? 0;
    if (current >= dhikr.repetition) {
      return false;
    }
    final next = current + 1;
    state = <String, int>{...state, key: next};
    await _repository.saveProgress(
      key,
      next,
      DateTime.now(),
      categorySlug: dhikr.categorySlug,
    );
    return next >= dhikr.repetition;
  }

  /// Resets today's saved count for [dhikr] back to zero.
  Future<void> reset(DhikrModel dhikr) async {
    final key = buildDhikrKey(
      categorySlug: dhikr.categorySlug,
      arabicText: dhikr.arabicText,
    );
    final updated = Map<String, int>.from(state)..[key] = 0;
    state = updated;
    await _repository.resetProgress(key);
  }
}

/// Exposes [DhikrProgressController] and its daily count state map.
final dhikrProgressControllerProvider =
    StateNotifierProvider<DhikrProgressController, Map<String, int>>((ref) {
  final repo = ref.watch(adhkarRepositoryProvider);
  return DhikrProgressController(repo);
});

/// Manages the persisted set of favorited dhikr keys.
class FavoritesController extends StateNotifier<Set<String>> {
  /// Creates a [FavoritesController] and loads initial favorites from storage.
  FavoritesController(this._repository) : super(const <String>{}) {
    _hydrate();
  }

  final AdhkarRepository _repository;

  Future<void> _hydrate() async {
    state = await _repository.getFavorites();
  }

  /// Toggles favorite status for [dhikrKey].
  Future<void> toggle(String dhikrKey) async {
    final next = Set<String>.from(state);
    if (!next.add(dhikrKey)) {
      next.remove(dhikrKey);
    }
    state = next;
    await _repository.toggleFavorite(dhikrKey);
  }
}

/// Exposes the reactive set of favorited dhikr keys.
final favoritesProvider =
    StateNotifierProvider<FavoritesController, Set<String>>((ref) {
  final repo = ref.watch(adhkarRepositoryProvider);
  return FavoritesController(repo);
});
