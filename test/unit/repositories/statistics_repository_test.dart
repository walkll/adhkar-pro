import 'package:adhkar_pro/features/statistics/data/models/daily_stats_model.dart';
import 'package:adhkar_pro/features/statistics/data/repositories/statistics_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_data.dart';
import '../../helpers/test_isar.dart';

void main() {
  late TestIsar testIsar;
  late StatisticsRepositoryImpl repository;

  setUp(() async {
    testIsar = await TestIsar.open(namePrefix: 'stats_repo_test');
    repository = StatisticsRepositoryImpl(isar: testIsar.isar);
  });

  tearDown(() async {
    await testIsar.close();
  });

  group('StatisticsRepositoryImpl', () {
    test('getOrCreateToday creates a single zeroed row and reuses it',
        () async {
      final first = await repository.getOrCreateToday();
      final second = await repository.getOrCreateToday();

      expect(second.id, first.id);
      expect(second.adhkarCompleted, 0);
      expect(second.tasbeehCount, 0);
      expect(second.morningDone, isFalse);
      expect(second.eveningDone, isFalse);
    });

    test('incrementAdhkarCompleted, markMorningDone, markEveningDone persist',
        () async {
      await repository.incrementAdhkarCompleted();
      await repository.incrementAdhkarCompleted();
      await repository.markMorningDone();
      await repository.markEveningDone();

      final today = await repository.getOrCreateToday();
      expect(today.adhkarCompleted, 2);
      expect(today.morningDone, isTrue);
      expect(today.eveningDone, isTrue);
    });

    test('addTasbeehCount accumulates positive values and ignores <= 0',
        () async {
      await repository.addTasbeehCount(33);
      await repository.addTasbeehCount(0);
      await repository.addTasbeehCount(-5);
      await repository.addTasbeehCount(10);

      final today = await repository.getOrCreateToday();
      expect(today.tasbeehCount, 43);
    });

    test('getLastNDays returns ordered list with zero-filled gaps', () async {
      final today = DateTime.now();
      await testIsar.seed(
        stats: <DailyStatsModel>[
          makeDailyStats(day: today, adhkarCompleted: 5),
          makeDailyStats(
            day: today.subtract(const Duration(days: 2)),
            adhkarCompleted: 8,
          ),
        ],
      );

      final week = await repository.getLastNDays(7);

      expect(week.length, 7);
      expect(week.last.adhkarCompleted, 5);
      expect(week[5].adhkarCompleted, 0);
      expect(week[4].adhkarCompleted, 8);
    });

    test('getCurrentStreak and getBestStreak compute consecutive ranges',
        () async {
      final today = DateTime.now();
      await testIsar.seed(
        stats: <DailyStatsModel>[
          makeDailyStats(day: today, morningDone: true),
          makeDailyStats(
            day: today.subtract(const Duration(days: 1)),
            adhkarCompleted: 3,
          ),
          // gap at day -2
          makeDailyStats(
            day: today.subtract(const Duration(days: 3)),
            eveningDone: true,
          ),
          makeDailyStats(
            day: today.subtract(const Duration(days: 4)),
            adhkarCompleted: 2,
          ),
          makeDailyStats(
            day: today.subtract(const Duration(days: 5)),
            morningDone: true,
          ),
        ],
      );

      expect(await repository.getCurrentStreak(), 2);
      expect(await repository.getBestStreak(), 3);
    });
  });
}
