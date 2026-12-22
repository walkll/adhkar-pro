import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/theme_provider.dart';
import '../../data/models/daily_stats_model.dart';
import '../../data/repositories/statistics_repository.dart';
import '../../data/services/streak_service.dart';

/// Provides the local Isar [StatisticsRepository].
final statisticsRepositoryProvider = Provider<StatisticsRepository>(
  (ref) => StatisticsRepositoryImpl(),
);

/// Provides the SharedPreferences-backed [StreakService].
final streakServiceProvider = Provider<StreakService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final repo = ref.watch(statisticsRepositoryProvider);
  return StreakService(prefs, statsRepository: repo);
});

/// Returns today's [DailyStatsModel], initializing it if missing.
final todayStatsProvider = FutureProvider<DailyStatsModel>((ref) {
  final repo = ref.watch(statisticsRepositoryProvider);
  return repo.getOrCreateToday();
});

/// Returns daily stat entries for the past `n` calendar days.
final lastNDaysStatsProvider =
    FutureProvider.family<List<DailyStatsModel>, int>((ref, days) {
  final repo = ref.watch(statisticsRepositoryProvider);
  return repo.getLastNDays(days);
});

/// Computes the active consecutive-day streak via [StreakService].
final currentStreakProvider = FutureProvider<int>((ref) {
  final service = ref.watch(streakServiceProvider);
  return service.getCurrentStreak();
});

/// Computes the longest historical consecutive-day streak via [StreakService].
final bestStreakProvider = FutureProvider<int>((ref) {
  final service = ref.watch(streakServiceProvider);
  return service.getBestStreak();
});

/// Holds a newly reached milestone day count (`7`, `30`, `100`, `365`) until
/// the celebration dialog is dismissed.
final pendingMilestoneProvider = StateProvider<int?>((ref) => null);
