import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../../../statistics/data/models/daily_stats_model.dart';
import '../../../tasbeeh/data/models/tasbeeh_session_model.dart';
import '../models/category_model.dart';
import '../models/dhikr_model.dart';
import '../models/dhikr_progress_model.dart';
import '../models/favorite_model.dart';

/// Singleton service managing the local Isar 3.x database instance.
///
/// Must be initialized once via [init] before accessing [instance].
class IsarDatabase {
  IsarDatabase._();

  static Isar? _instance;

  /// Active Isar database handle.
  ///
  /// Throws a [StateError] if accessed before calling [init].
  static Isar get instance {
    final db = _instance;
    if (db == null || !db.isOpen) {
      throw StateError(
        'IsarDatabase has not been initialized. Call IsarDatabase.init() first.',
      );
    }
    return db;
  }

  /// Whether the database is currently open and ready for queries.
  static bool get isInitialized => _instance != null && _instance!.isOpen;

  /// Opens the `adhkar_pro` Isar database in the application documents folder.
  static Future<Isar> init() async {
    if (_instance != null && _instance!.isOpen) {
      return _instance!;
    }
    final dir = await getApplicationDocumentsDirectory();
    _instance = await Isar.open(
      const <CollectionSchema<dynamic>>[
        CategoryModelSchema,
        DhikrModelSchema,
        DhikrProgressModelSchema,
        FavoriteModelSchema,
        TasbeehSessionModelSchema,
        DailyStatsModelSchema,
      ],
      directory: dir.path,
      name: 'adhkar_pro',
    );
    return _instance!;
  }

  /// Convenience helper for executing a synchronous read query.
  static T read<T>(T Function(Isar isar) query) => query(instance);

  /// Convenience helper for executing an atomic write transaction.
  static Future<T> write<T>(Future<T> Function(Isar isar) action) =>
      instance.writeTxn(() => action(instance));

  /// Closes the open Isar instance if active.
  static Future<void> close() async {
    if (_instance != null && _instance!.isOpen) {
      await _instance!.close();
    }
    _instance = null;
  }
}
