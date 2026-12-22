import 'package:adhkar_pro/features/statistics/data/repositories/statistics_repository.dart';
import 'package:adhkar_pro/features/statistics/data/services/streak_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_data.dart';

class _MockStatisticsRepository extends Mock implements StatisticsRepository {}

String _isoDay(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

void main() {
  late _MockStatisticsRepository mockStatsRepo;

  setUp(() {
    mockStatsRepo = _MockStatisticsRepository();
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('StreakService', () {
    test('first qualifying completion sets streak = 1 and best = 1', () async {
      when(() => mockStatsRepo.getOrCreateToday()).thenAnswer(
        (_) async => makeDailyStats(day: DateTime.now(), morningDone: true),
      );
      final prefs = await SharedPreferences.getInstance();
      final service = StreakService(prefs, statsRepository: mockStatsRepo);

      final milestone = await service.recordCompletion();

      expect(milestone, isNull);
      expect(await service.getCurrentStreak(), 1);
      expect(await service.getBestStreak(), 1);
    });

    test('consecutive days increment streak', () async {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      SharedPreferences.setMockInitialValues(<String, Object>{
        'adhkar_pro_streak_last_date': _isoDay(yesterday),
        'adhkar_pro_streak_current': 4,
        'adhkar_pro_streak_best': 4,
      });
      when(() => mockStatsRepo.getOrCreateToday()).thenAnswer(
        (_) async => makeDailyStats(day: DateTime.now(), adhkarCompleted: 10),
      );

      final prefs = await SharedPreferences.getInstance();
      final service = StreakService(prefs, statsRepository: mockStatsRepo);

      await service.recordCompletion();

      expect(await service.getCurrentStreak(), 5);
      expect(await service.getBestStreak(), 5);
    });

    test('same day completion does not increment streak again', () async {
      final today = DateTime.now();
      SharedPreferences.setMockInitialValues(<String, Object>{
        'adhkar_pro_streak_last_date': _isoDay(today),
        'adhkar_pro_streak_current': 3,
        'adhkar_pro_streak_best': 3,
      });
      when(() => mockStatsRepo.getOrCreateToday()).thenAnswer(
        (_) async => makeDailyStats(day: today, eveningDone: true),
      );

      final prefs = await SharedPreferences.getInstance();
      final service = StreakService(prefs, statsRepository: mockStatsRepo);

      final milestone = await service.recordCompletion();

      expect(milestone, isNull);
      expect(await service.getCurrentStreak(), 3);
      expect(await service.getBestStreak(), 3);
    });

    test('gap of 2 days resets current streak to 0 and preserves best',
        () async {
      final twoDaysAgo = DateTime.now().subtract(const Duration(days: 2));
      SharedPreferences.setMockInitialValues(<String, Object>{
        'adhkar_pro_streak_last_date': _isoDay(twoDaysAgo),
        'adhkar_pro_streak_current': 12,
        'adhkar_pro_streak_best': 18,
      });

      final prefs = await SharedPreferences.getInstance();
      final service = StreakService(prefs, statsRepository: mockStatsRepo);

      expect(await service.getCurrentStreak(), 0);
      expect(await service.getBestStreak(), 18);
    });

    test('best streak is preserved when new streak starts after reset',
        () async {
      final threeDaysAgo = DateTime.now().subtract(const Duration(days: 3));
      SharedPreferences.setMockInitialValues(<String, Object>{
        'adhkar_pro_streak_last_date': _isoDay(threeDaysAgo),
        'adhkar_pro_streak_current': 15,
        'adhkar_pro_streak_best': 15,
      });
      when(() => mockStatsRepo.getOrCreateToday()).thenAnswer(
        (_) async => makeDailyStats(day: DateTime.now(), morningDone: true),
      );

      final prefs = await SharedPreferences.getInstance();
      final service = StreakService(prefs, statsRepository: mockStatsRepo);

      await service.recordCompletion();

      expect(await service.getCurrentStreak(), 1);
      expect(await service.getBestStreak(), 15);
    });

    test('non-qualifying day (< 10 adhkar and no daily category) returns null',
        () async {
      when(() => mockStatsRepo.getOrCreateToday()).thenAnswer(
        (_) async => makeDailyStats(day: DateTime.now(), adhkarCompleted: 9),
      );
      final prefs = await SharedPreferences.getInstance();
      final service = StreakService(prefs, statsRepository: mockStatsRepo);

      expect(await service.recordCompletion(), isNull);
      expect(await service.getCurrentStreak(), 0);
    });

    test('milestone detection triggers once for 7, 30, 100, and 365', () async {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      when(() => mockStatsRepo.getOrCreateToday()).thenAnswer(
        (_) async => makeDailyStats(day: DateTime.now(), morningDone: true),
      );

      for (final milestone in const <int>[7, 30, 100, 365]) {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'adhkar_pro_streak_last_date': _isoDay(yesterday),
          'adhkar_pro_streak_current': milestone - 1,
          'adhkar_pro_streak_best': milestone - 1,
        });
        final prefs = await SharedPreferences.getInstance();
        final service = StreakService(prefs, statsRepository: mockStatsRepo);

        expect(await service.shouldCelebrateMilestone(milestone), isTrue);
        expect(await service.recordCompletion(), milestone);
        expect(await service.shouldCelebrateMilestone(milestone), isFalse);
      }
    });

    test('non-milestone counts return false for shouldCelebrateMilestone',
        () async {
      final prefs = await SharedPreferences.getInstance();
      final service = StreakService(prefs, statsRepository: mockStatsRepo);

      expect(await service.shouldCelebrateMilestone(1), isFalse);
      expect(await service.shouldCelebrateMilestone(14), isFalse);
      expect(await service.shouldCelebrateMilestone(50), isFalse);
    });
  });
}
