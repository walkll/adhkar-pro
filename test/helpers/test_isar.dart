import 'dart:io';

import 'package:adhkar_pro/features/adhkar/data/models/category_model.dart';
import 'package:adhkar_pro/features/adhkar/data/models/dhikr_model.dart';
import 'package:adhkar_pro/features/adhkar/data/models/dhikr_progress_model.dart';
import 'package:adhkar_pro/features/adhkar/data/models/favorite_model.dart';
import 'package:adhkar_pro/features/statistics/data/models/daily_stats_model.dart';
import 'package:adhkar_pro/features/tasbeeh/data/models/tasbeeh_session_model.dart';
import 'package:isar/isar.dart';

/// Isolated temporary Isar instance wrapper for unit and integration tests.
class TestIsar {
  TestIsar._(this.isar, this._tempDir);

  /// Active Isar handle scoped to [_tempDir].
  final Isar isar;
  final Directory _tempDir;

  static bool _coreInitialized = false;

  /// Ensures native Isar Core binaries are available for VM-based tests.
  static Future<void> ensureCoreInitialized() async {
    if (_coreInitialized) {
      return;
    }
    await Isar.initializeIsarCore(download: true);
    _coreInitialized = true;
  }

  /// Opens a fresh isolated Isar database in a unique temporary directory.
  static Future<TestIsar> open({String namePrefix = 'adhkar_pro_test'}) async {
    await ensureCoreInitialized();
    final tempDir = await Directory.systemTemp.createTemp('${namePrefix}_');
    final dbName =
        '${namePrefix}_${DateTime.now().microsecondsSinceEpoch}';
    final isar = await Isar.open(
      const <CollectionSchema<dynamic>>[
        CategoryModelSchema,
        DhikrModelSchema,
        DhikrProgressModelSchema,
        FavoriteModelSchema,
        TasbeehSessionModelSchema,
        DailyStatsModelSchema,
      ],
      directory: tempDir.path,
      name: dbName,
    );
    return TestIsar._(isar, tempDir);
  }

  /// Inserts [categories] and [adhkar] in a single write transaction.
  Future<void> seed({
    List<CategoryModel> categories = const <CategoryModel>[],
    List<DhikrModel> adhkar = const <DhikrModel>[],
    List<DailyStatsModel> stats = const <DailyStatsModel>[],
    List<TasbeehSessionModel> sessions = const <TasbeehSessionModel>[],
  }) async {
    await isar.writeTxn(() async {
      if (categories.isNotEmpty) {
        await isar.categoryModels.putAll(categories);
      }
      if (adhkar.isNotEmpty) {
        await isar.dhikrModels.putAll(adhkar);
      }
      if (stats.isNotEmpty) {
        await isar.dailyStatsModels.putAll(stats);
      }
      if (sessions.isNotEmpty) {
        await isar.tasbeehSessionModels.putAll(sessions);
      }
    });
  }

  /// Closes the database and removes its temporary directory from disk.
  Future<void> close() async {
    if (isar.isOpen) {
      await isar.close(deleteFromDisk: true);
    }
    if (_tempDir.existsSync()) {
      await _tempDir.delete(recursive: true);
    }
  }
}
