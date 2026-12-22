import 'package:isar/isar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../statistics/data/models/daily_stats_model.dart';
import '../datasources/isar_database.dart';
import '../models/category_model.dart';
import '../models/dhikr_model.dart';
import '../models/dhikr_progress_model.dart';

/// Contract for querying adhkar, categories, daily progress, and favorites.
abstract class AdhkarRepository {
  /// Returns all categories ordered ascending by [CategoryModel.order].
  Future<List<CategoryModel>> getAllCategories();

  /// Returns all adhkar inside [slug], ordered by [DhikrModel.order].
  Future<List<DhikrModel>> getByCategory(String slug);

  /// Finds a single dhikr by its Isar [id], or `null` if missing.
  Future<DhikrModel?> getById(int id);

  /// Saves the daily repetition [count] for [dhikrKey] on [date].
  Future<void> saveProgress(
    String dhikrKey,
    int count,
    DateTime date, {
    String categorySlug = '',
  });

  /// Returns the saved repetition count for [dhikrKey] on [date] (0 if absent).
  Future<int> getProgress(String dhikrKey, DateTime date);

  /// Clears saved progress entries for [dhikrKey] on today's date.
  Future<void> resetProgress(String dhikrKey);

  /// Toggles favorite status for [dhikrKey] and persists it locally.
  Future<void> toggleFavorite(String dhikrKey);

  /// Returns the set of currently favorited dhikr keys.
  Future<Set<String>> getFavorites();

  /// Emits all ordered categories whenever the underlying collection updates.
  Stream<List<CategoryModel>> watchCategories();

  /// Emits ordered adhkar for [slug] whenever the collection updates.
  Stream<List<DhikrModel>> watchByCategory(String slug);
}

/// Local Isar + [SharedPreferences] implementation of [AdhkarRepository].
class AdhkarRepositoryImpl implements AdhkarRepository {
  /// Creates an [AdhkarRepositoryImpl].
  AdhkarRepositoryImpl({
    Isar? isar,
    SharedPreferences? prefs,
  })  : _isar = isar,
        _prefs = prefs;

  static const String _kFavoritesKey = 'adhkar_pro_favorites';

  final Isar? _isar;
  final SharedPreferences? _prefs;

  Isar get _db => _isar ?? IsarDatabase.instance;

  Future<SharedPreferences> _getPrefs() async =>
      _prefs ?? await SharedPreferences.getInstance();

  @override
  Future<List<CategoryModel>> getAllCategories() =>
      _db.categoryModels.where().sortByOrder().findAll();

  @override
  Future<List<DhikrModel>> getByCategory(String slug) => _db.dhikrModels
      .filter()
      .categorySlugEqualTo(slug)
      .sortByOrder()
      .findAll();

  @override
  Future<DhikrModel?> getById(int id) => _db.dhikrModels.get(id);

  @override
  Future<void> saveProgress(
    String dhikrKey,
    int count,
    DateTime date, {
    String categorySlug = '',
  }) async {
    final day = normalizeDay(date);
    final now = DateTime.now();

    await _db.writeTxn(() async {
      final existing = await _db.dhikrProgressModels
          .filter()
          .dhikrKeyEqualTo(dhikrKey)
          .and()
          .dateEqualTo(day)
          .findFirst();

      if (existing != null) {
        existing
          ..currentCount = count
          ..updatedAt = now;
        await _db.dhikrProgressModels.put(existing);
      } else {
        final record = DhikrProgressModel()
          ..dhikrKey = dhikrKey
          ..categorySlug = categorySlug
          ..currentCount = count
          ..date = day
          ..updatedAt = now;
        await _db.dhikrProgressModels.put(record);
      }
    });
  }

  @override
  Future<int> getProgress(String dhikrKey, DateTime date) async {
    final day = normalizeDay(date);
    final existing = await _db.dhikrProgressModels
        .filter()
        .dhikrKeyEqualTo(dhikrKey)
        .and()
        .dateEqualTo(day)
        .findFirst();
    return existing?.currentCount ?? 0;
  }

  @override
  Future<void> resetProgress(String dhikrKey) async {
    final today = normalizeDay(DateTime.now());
    await _db.writeTxn(() async {
      await _db.dhikrProgressModels
          .filter()
          .dhikrKeyEqualTo(dhikrKey)
          .and()
          .dateEqualTo(today)
          .deleteAll();
    });
  }

  @override
  Future<void> toggleFavorite(String dhikrKey) async {
    final prefs = await _getPrefs();
    final current = (prefs.getStringList(_kFavoritesKey) ?? <String>[]).toSet();
    if (current.contains(dhikrKey)) {
      current.remove(dhikrKey);
    } else {
      current.add(dhikrKey);
    }
    await prefs.setStringList(_kFavoritesKey, current.toList(growable: false));
  }

  @override
  Future<Set<String>> getFavorites() async {
    final prefs = await _getPrefs();
    return (prefs.getStringList(_kFavoritesKey) ?? <String>[]).toSet();
  }

  @override
  Stream<List<CategoryModel>> watchCategories() => _db.categoryModels
      .where()
      .sortByOrder()
      .watch(fireImmediately: true);

  @override
  Stream<List<DhikrModel>> watchByCategory(String slug) => _db.dhikrModels
      .filter()
      .categorySlugEqualTo(slug)
      .sortByOrder()
      .watch(fireImmediately: true);
}
