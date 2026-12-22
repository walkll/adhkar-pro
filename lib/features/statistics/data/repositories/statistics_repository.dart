import 'package:isar/isar.dart';

import '../../../adhkar/data/datasources/isar_database.dart';
import '../models/daily_stats_model.dart';

/// Contract for daily consistency stats, counters, and streak calculations.
abstract class StatisticsRepository {
  /// Retrieves today's [DailyStatsModel], creating an initialized row if absent.
  Future<DailyStatsModel> getOrCreateToday();

  /// Increments today's completed adhkar count by 1.
  Future<void> incrementAdhkarCompleted();

  /// Marks today's Morning adhkar category as complete.
  Future<void> markMorningDone();

  /// Marks today's Evening adhkar category as complete.
  Future<void> markEveningDone();

  /// Adds [n] tasbeeh taps to today's aggregate total.
  Future<void> addTasbeehCount(int n);

  /// Returns daily stat records covering the last [n] calendar days.
  Future<List<DailyStatsModel>> getLastNDays(int n);

  /// Computes the active consecutive-day streak ending today or yesterday.
  Future<int> getCurrentStreak();

  /// Computes the longest consecutive-day streak ever recorded locally.
  Future<int> getBestStreak();
}

/// Local Isar implementation of [StatisticsRepository].
class StatisticsRepositoryImpl implements StatisticsRepository {
  /// Creates a [StatisticsRepositoryImpl].
  StatisticsRepositoryImpl({Isar? isar}) : _isar = isar;

  final Isar? _isar;

  Isar get _db => _isar ?? IsarDatabase.instance;

  bool _countsForStreak(DailyStatsModel stats) =>
      stats.morningDone || stats.eveningDone || stats.adhkarCompleted > 0;

  @override
  Future<DailyStatsModel> getOrCreateToday() async {
    final today = normalizeDay(DateTime.now());
    final existing =
        await _db.dailyStatsModels.filter().dayEqualTo(today).findFirst();
    if (existing != null) {
      return existing;
    }

    final created = DailyStatsModel()
      ..day = today
      ..adhkarCompleted = 0
      ..tasbeehCount = 0
      ..morningDone = false
      ..eveningDone = false;

    await _db.writeTxn(() => _db.dailyStatsModels.put(created));
    return created;
  }

  @override
  Future<void> incrementAdhkarCompleted() async {
    final today = await getOrCreateToday();
    today.adhkarCompleted += 1;
    await _db.writeTxn(() => _db.dailyStatsModels.put(today));
  }

  @override
  Future<void> markMorningDone() async {
    final today = await getOrCreateToday();
    if (today.morningDone) {
      return;
    }
    today.morningDone = true;
    await _db.writeTxn(() => _db.dailyStatsModels.put(today));
  }

  @override
  Future<void> markEveningDone() async {
    final today = await getOrCreateToday();
    if (today.eveningDone) {
      return;
    }
    today.eveningDone = true;
    await _db.writeTxn(() => _db.dailyStatsModels.put(today));
  }

  @override
  Future<void> addTasbeehCount(int n) async {
    if (n <= 0) {
      return;
    }
    final today = await getOrCreateToday();
    today.tasbeehCount += n;
    await _db.writeTxn(() => _db.dailyStatsModels.put(today));
  }

  @override
  Future<List<DailyStatsModel>> getLastNDays(int n) async {
    if (n <= 0) {
      return const <DailyStatsModel>[];
    }
    final today = normalizeDay(DateTime.now());
    final start = today.subtract(Duration(days: n - 1));
    final rows = await _db.dailyStatsModels
        .filter()
        .dayBetween(start, today)
        .findAll();

    final byDay = <DateTime, DailyStatsModel>{
      for (final row in rows) normalizeDay(row.day): row,
    };

    return List<DailyStatsModel>.generate(n, (index) {
      final date = start.add(Duration(days: index));
      return byDay[date] ??
          (DailyStatsModel()
            ..day = date
            ..adhkarCompleted = 0
            ..tasbeehCount = 0
            ..morningDone = false
            ..eveningDone = false);
    });
  }

  @override
  Future<int> getCurrentStreak() async {
    final allRows = await _db.dailyStatsModels
        .where()
        .sortByDayDesc()
        .findAll();
    final activeDays = <DateTime>{
      for (final row in allRows)
        if (_countsForStreak(row)) normalizeDay(row.day),
    };

    var cursor = normalizeDay(DateTime.now());
    if (!activeDays.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!activeDays.contains(cursor)) {
        return 0;
      }
    }

    var streak = 0;
    while (activeDays.contains(cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  @override
  Future<int> getBestStreak() async {
    final allRows = await _db.dailyStatsModels
        .where()
        .sortByDay()
        .findAll();
    final activeDays = allRows
        .where(_countsForStreak)
        .map((r) => normalizeDay(r.day))
        .toSet()
        .toList()
      ..sort();

    if (activeDays.isEmpty) {
      return 0;
    }

    var best = 1;
    var current = 1;
    for (var i = 1; i < activeDays.length; i++) {
      final diff = activeDays[i].difference(activeDays[i - 1]).inDays;
      if (diff == 1) {
        current += 1;
        if (current > best) {
          best = current;
        }
      } else if (diff > 1) {
        current = 1;
      }
    }
    return best;
  }
}
