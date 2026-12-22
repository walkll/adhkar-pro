import 'package:isar/isar.dart';

import '../../../adhkar/data/datasources/isar_database.dart';
import '../models/tasbeeh_session_model.dart';

/// Contract for persisting and querying electronic Tasbeeh sessions.
abstract class TasbeehRepository {
  /// Inserts a new [session] and returns its generated Isar ID.
  Future<int> createSession(TasbeehSessionModel session);

  /// Persists updates to an existing [session].
  Future<void> updateSession(TasbeehSessionModel session);

  /// Returns the most recent sessions ordered newest-first.
  Future<List<TasbeehSessionModel>> getRecentSessions({int limit = 20});

  /// Computes the cumulative sum of [TasbeehSessionModel.completedCount].
  Future<int> getTotalTasbeehCount();
}

/// Local Isar implementation of [TasbeehRepository].
class TasbeehRepositoryImpl implements TasbeehRepository {
  /// Creates a [TasbeehRepositoryImpl].
  TasbeehRepositoryImpl({Isar? isar}) : _isar = isar;

  final Isar? _isar;

  Isar get _db => _isar ?? IsarDatabase.instance;

  @override
  Future<int> createSession(TasbeehSessionModel session) =>
      _db.writeTxn(() => _db.tasbeehSessionModels.put(session));

  @override
  Future<void> updateSession(TasbeehSessionModel session) async {
    await _db.writeTxn(() => _db.tasbeehSessionModels.put(session));
  }

  @override
  Future<List<TasbeehSessionModel>> getRecentSessions({int limit = 20}) =>
      _db.tasbeehSessionModels
          .where()
          .sortByStartedAtDesc()
          .limit(limit)
          .findAll();

  @override
  Future<int> getTotalTasbeehCount() async {
    final total =
        await _db.tasbeehSessionModels.where().completedCountProperty().sum();
    return total;
  }
}
