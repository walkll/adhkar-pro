import 'package:shared_preferences/shared_preferences.dart';

import '../../../adhkar/data/datasources/isar_database.dart';
import '../models/daily_stats_model.dart';
import '../repositories/statistics_repository.dart';

/// Persists and evaluates consecutive-day consistency streaks using
/// `SharedPreferences` alongside daily completion signals from Isar.
///
/// A day qualifies when either the Morning or Evening category is completed,
/// **or** at least 10 individual adhkar are completed that day.
class StreakService {
  /// Creates a [StreakService].
  StreakService(this._prefs, {StatisticsRepository? statsRepository})
      : _statsRepo = statsRepository ?? StatisticsRepositoryImpl();

  static const String _kLastDateKey = 'adhkar_pro_streak_last_date';
  static const String _kCurrentKey = 'adhkar_pro_streak_current';
  static const String _kBestKey = 'adhkar_pro_streak_best';
  static const String _kCelebratedKey = 'adhkar_pro_streak_celebrated';

  /// Supported milestone day counts triggering celebration dialogs.
  static const List<int> milestones = <int>[7, 30, 100, 365];

  final SharedPreferences _prefs;
  final StatisticsRepository _statsRepo;

  /// Returns the current consecutive-day streak after verifying continuity.
  Future<int> getCurrentStreak() async {
    await resetIfMissedDay();
    return _prefs.getInt(_kCurrentKey) ?? 0;
  }

  /// Returns the highest streak ever achieved on this device.
  Future<int> getBestStreak() async => _prefs.getInt(_kBestKey) ?? 0;

  /// Evaluates today's activity and advances the streak if today qualifies.
  ///
  /// Returns a newly reached milestone count (`7`, `30`, `100`, `365`) when
  /// a celebration dialog should be shown, or `null` otherwise.
  Future<int?> recordCompletion() async {
    await resetIfMissedDay();

    final todayStats = await _statsRepo.getOrCreateToday();
    final qualifies = todayStats.morningDone ||
        todayStats.eveningDone ||
        todayStats.adhkarCompleted >= 10;

    if (!qualifies) {
      return null;
    }

    final today = normalizeDay(DateTime.now());
    final todayIso = _toDateKey(today);
    final lastDateIso = _prefs.getString(_kLastDateKey);

    if (lastDateIso == todayIso) {
      return null;
    }

    final yesterdayIso = _toDateKey(today.subtract(const Duration(days: 1)));
    final previousCurrent = _prefs.getInt(_kCurrentKey) ?? 0;
    final nextCurrent =
        lastDateIso == yesterdayIso ? previousCurrent + 1 : 1;
    final previousBest = _prefs.getInt(_kBestKey) ?? 0;
    final nextBest = nextCurrent > previousBest ? nextCurrent : previousBest;

    await _prefs.setString(_kLastDateKey, todayIso);
    await _prefs.setInt(_kCurrentKey, nextCurrent);
    await _prefs.setInt(_kBestKey, nextBest);

    if (await shouldCelebrateMilestone(nextCurrent)) {
      await _markMilestoneCelebrated(nextCurrent);
      return nextCurrent;
    }
    return null;
  }

  /// Returns `true` when [streak] is a milestone not yet celebrated.
  Future<bool> shouldCelebrateMilestone(int streak) async {
    if (!milestones.contains(streak)) {
      return false;
    }
    final celebrated = _prefs.getStringList(_kCelebratedKey) ?? <String>[];
    return !celebrated.contains('$streak');
  }

  /// Resets `currentStreak` to `0` if the last completed day was more than
  /// one calendar day ago.
  Future<void> resetIfMissedDay() async {
    final lastIso = _prefs.getString(_kLastDateKey);
    if (lastIso == null || lastIso.isEmpty) {
      return;
    }
    final parsed = DateTime.tryParse(lastIso);
    if (parsed == null) {
      return;
    }
    final today = normalizeDay(DateTime.now());
    final lastDay = normalizeDay(parsed);
    final diffDays = today.difference(lastDay).inDays;
    if (diffDays > 1) {
      await _prefs.setInt(_kCurrentKey, 0);
    }
  }

  /// Clears all streak data (used by Settings → Reset All Data).
  Future<void> resetAll() async {
    await _prefs.remove(_kLastDateKey);
    await _prefs.remove(_kCurrentKey);
    await _prefs.remove(_kBestKey);
    await _prefs.remove(_kCelebratedKey);
    if (IsarDatabase.isInitialized) {
      await IsarDatabase.instance.writeTxn(() async {
        await IsarDatabase.instance.clear();
      });
    }
  }

  Future<void> _markMilestoneCelebrated(int milestone) async {
    final current =
        (_prefs.getStringList(_kCelebratedKey) ?? <String>[]).toSet()
          ..add('$milestone');
    await _prefs.setStringList(_kCelebratedKey, current.toList(growable: false));
  }

  String _toDateKey(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';
}
