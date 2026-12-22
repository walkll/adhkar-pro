import 'package:adhkar_pro/features/adhkar/data/models/dhikr_model.dart';
import 'package:adhkar_pro/features/adhkar/data/models/dhikr_progress_model.dart';
import 'package:adhkar_pro/features/adhkar/data/repositories/adhkar_repository.dart';
import 'package:adhkar_pro/features/adhkar/presentation/providers/adhkar_providers.dart';
import 'package:adhkar_pro/features/adhkar/presentation/providers/dhikr_progress_controller.dart';
import 'package:adhkar_pro/features/statistics/data/repositories/statistics_repository.dart';
import 'package:adhkar_pro/features/statistics/data/services/streak_service.dart';
import 'package:adhkar_pro/features/statistics/presentation/providers/statistics_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_data.dart';

class _MockAdhkarRepository extends Mock implements AdhkarRepository {}

class _MockStatisticsRepository extends Mock implements StatisticsRepository {}

class _MockStreakService extends Mock implements StreakService {}

Future<void> _pumpMicrotasks() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

void main() {
  late _MockAdhkarRepository mockAdhkarRepo;
  late _MockStatisticsRepository mockStatsRepo;
  late _MockStreakService mockStreakService;
  late DhikrModel dhikr;
  late String dhikrKey;
  late ProviderContainer container;

  setUpAll(() {
    registerFallbackValue(DateTime.now());
  });

  setUp(() {
    mockAdhkarRepo = _MockAdhkarRepository();
    mockStatsRepo = _MockStatisticsRepository();
    mockStreakService = _MockStreakService();
    dhikr = makeDhikr(
      id: 1,
      categorySlug: 'morning',
      arabicText: 'سُبْحَانَ اللَّهِ',
      repetition: 3,
    );
    dhikrKey = buildDhikrKey(
      categorySlug: dhikr.categorySlug,
      arabicText: dhikr.arabicText,
    );

    when(() => mockAdhkarRepo.getProgress(any(), any()))
        .thenAnswer((_) async => 0);
    when(
      () => mockAdhkarRepo.saveProgress(
        any(),
        any(),
        any(),
        categorySlug: any(named: 'categorySlug'),
      ),
    ).thenAnswer((_) async {});
    when(() => mockAdhkarRepo.resetProgress(any())).thenAnswer((_) async {});
    when(() => mockAdhkarRepo.getByCategory(any()))
        .thenAnswer((_) async => <DhikrModel>[dhikr]);
    when(() => mockStatsRepo.incrementAdhkarCompleted())
        .thenAnswer((_) async {});
    when(() => mockStatsRepo.markMorningDone()).thenAnswer((_) async {});
    when(() => mockStreakService.recordCompletion())
        .thenAnswer((_) async => null);

    container = ProviderContainer(
      overrides: <Override>[
        adhkarRepositoryProvider.overrideWithValue(mockAdhkarRepo),
        statisticsRepositoryProvider.overrideWithValue(mockStatsRepo),
        streakServiceProvider.overrideWithValue(mockStreakService),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  group('DhikrProgressNotifier', () {
    test('load hydrates saved count and clears loading state', () async {
      when(() => mockAdhkarRepo.getProgress(dhikrKey, any()))
          .thenAnswer((_) async => 2);

      final sub = container.listen(
        dhikrProgressNotifierProvider(dhikr),
        (_, __) {},
        fireImmediately: true,
      );
      addTearDown(sub.close);
      await _pumpMicrotasks();

      final state = container.read(dhikrProgressNotifierProvider(dhikr));
      expect(state.isLoading, isFalse);
      expect(state.currentCount, 2);
      expect(state.isCompleted, isFalse);
    });

    test('increment increases count and persists progress', () async {
      final sub = container.listen(
        dhikrProgressNotifierProvider(dhikr),
        (_, __) {},
        fireImmediately: true,
      );
      addTearDown(sub.close);
      await _pumpMicrotasks();

      final notifier =
          container.read(dhikrProgressNotifierProvider(dhikr).notifier);
      final completed = await notifier.increment();

      expect(completed, isFalse);
      expect(
        container.read(dhikrProgressNotifierProvider(dhikr)).currentCount,
        1,
      );
      verify(
        () => mockAdhkarRepo.saveProgress(
          dhikrKey,
          1,
          any(),
          categorySlug: 'morning',
        ),
      ).called(1);
    });

    test('increment stops at target and triggers stats + streak milestone',
        () async {
      when(() => mockAdhkarRepo.getProgress(dhikrKey, any()))
          .thenAnswer((_) async => 2);
      when(() => mockStreakService.recordCompletion())
          .thenAnswer((_) async => 7);

      final sub = container.listen(
        dhikrProgressNotifierProvider(dhikr),
        (_, __) {},
        fireImmediately: true,
      );
      addTearDown(sub.close);
      await _pumpMicrotasks();

      final notifier =
          container.read(dhikrProgressNotifierProvider(dhikr).notifier);
      final completed = await notifier.increment();
      final extraTap = await notifier.increment();

      expect(completed, isTrue);
      expect(extraTap, isFalse);
      expect(
        container.read(dhikrProgressNotifierProvider(dhikr)).currentCount,
        3,
      );
      expect(
        container.read(dhikrProgressNotifierProvider(dhikr)).isCompleted,
        isTrue,
      );
      expect(container.read(pendingMilestoneProvider), 7);
      verify(() => mockStatsRepo.incrementAdhkarCompleted()).called(1);
      verify(() => mockStreakService.recordCompletion()).called(1);
    });

    test('reset sets count to 0 and clears persisted progress', () async {
      when(() => mockAdhkarRepo.getProgress(dhikrKey, any()))
          .thenAnswer((_) async => 3);

      final sub = container.listen(
        dhikrProgressNotifierProvider(dhikr),
        (_, __) {},
        fireImmediately: true,
      );
      addTearDown(sub.close);
      await _pumpMicrotasks();

      final notifier =
          container.read(dhikrProgressNotifierProvider(dhikr).notifier);
      await notifier.reset();

      final state = container.read(dhikrProgressNotifierProvider(dhikr));
      expect(state.currentCount, 0);
      expect(state.isCompleted, isFalse);
      verify(() => mockAdhkarRepo.resetProgress(dhikrKey)).called(1);
    });
  });
}
