import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../data/datasources/isar_database.dart';
import '../../data/models/dhikr_model.dart';
import '../../data/models/favorite_model.dart';

/// Manages favorited dhikr IDs backed by the dedicated [FavoriteModel] Isar
/// collection.
class FavoriteNotifier extends StateNotifier<Set<int>> {
  /// Creates a [FavoriteNotifier] and hydrates saved favorites from Isar.
  FavoriteNotifier() : super(const <int>{}) {
    _hydrate();
  }

  Isar get _db => IsarDatabase.instance;

  Future<void> _hydrate() async {
    final rows = await _db.favoriteModels.where().findAll();
    state = rows.map((row) => row.dhikrId).toSet();
  }

  /// Toggles favorite status for [dhikrId] and persists the change in Isar.
  Future<bool> toggle(int dhikrId) async {
    final isCurrentlyFav = state.contains(dhikrId);
    final next = Set<int>.from(state);

    if (isCurrentlyFav) {
      next.remove(dhikrId);
      state = next;
      await _db.writeTxn(() async {
        await _db.favoriteModels
            .filter()
            .dhikrIdEqualTo(dhikrId)
            .deleteAll();
      });
      return false;
    }

    next.add(dhikrId);
    state = next;
    await _db.writeTxn(() async {
      final entry = FavoriteModel()
        ..dhikrId = dhikrId
        ..createdAt = DateTime.now();
      await _db.favoriteModels.put(entry);
    });
    return true;
  }
}

/// Exposes the reactive set of favorited `DhikrModel.id` values.
final favoriteIdsProvider =
    StateNotifierProvider<FavoriteNotifier, Set<int>>(
  (ref) => FavoriteNotifier(),
);

/// Convenience provider checking whether a specific [dhikrId] is favorited.
final isDhikrFavoriteProvider = Provider.family<bool, int>(
  (ref, dhikrId) => ref.watch(favoriteIdsProvider).contains(dhikrId),
);

/// Resolves full [DhikrModel] records for all currently favorited IDs.
final favoriteDhikrsProvider = FutureProvider<List<DhikrModel>>((ref) async {
  final ids = ref.watch(favoriteIdsProvider);
  if (ids.isEmpty) {
    return const <DhikrModel>[];
  }
  final results = await IsarDatabase.instance.dhikrModels.getAll(ids.toList());
  return results.whereType<DhikrModel>().toList(growable: false);
});
