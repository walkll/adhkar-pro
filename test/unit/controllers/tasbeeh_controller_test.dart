import 'package:adhkar_pro/features/statistics/data/repositories/statistics_repository.dart';
import 'package:adhkar_pro/features/statistics/data/services/streak_service.dart';
import 'package:adhkar_pro/features/statistics/presentation/providers/statistics_providers.dart';
import 'package:adhkar_pro/features/tasbeeh/data/models/tasbeeh_session_model.dart';
import 'package:adhkar_pro/features/tasbeeh/data/repositories/tasbeeh_repository.dart';
import 'package:adhkar_pro/features/tasbeeh/presentation/providers/tasbeeh_controller.dart';
import 'package:adhkar_pro/features/tasbeeh/presentation/providers/tasbeeh_providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockTasbeehRepository extends Mock implements TasbeehRepository {}

class _MockStatisticsRepository extends Mock implements StatisticsRepository {}

class _MockStreakService extends Mock implements StreakService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const vibrationChannel = MethodChannel('vibration');
  late _MockTasbeehRepository mockTasbeehRepo;
  late _MockStatisticsRepository mockStatsRepo;
  late _MockStreakService mockStreakService;
  late ProviderContainer container;

  setUpAll(() {
    registerFallbackValue(
      TasbeehSessionModel()
        ..dhikrText = 'fallback'
        ..targetCount = 33
        ..completedCount = 1
        ..startedAt = DateTime.now()
        ..completedAt = DateTime.now(),
    );
  });

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(vibrationChannel, (call) async {
      if (call.method == 'hasVibrator') {
        return false;
      }
      return null;
    });

    mockTasbeehRepo = _MockTasbeehRepository();
    mockStatsRepo = _MockStatisticsRepository();
    mockStreakService = _MockStreakService();

    when(() => mockStatsRepo.addTasbeehCount(any())).thenAnswer((_) async {});
    when(() => mockStreakService.recordCompletion())
        .thenAnswer((_) async => null);
    when(() => mockTasbeehRepo.createSession(any()))
        .thenAnswer((_) async => 1);

    container = ProviderContainer(
      overrides: <Override>[
        tasbeehRepositoryProvider.overrideWithValue(mockTasbeehRepo),
        statisticsRepositoryProvider.overrideWithValue(mockStatsRepo),
        streakServiceProvider.overrideWithValue(mockStreakService),
      ],
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(vibrationChannel, null);
    container.dispose();
  });

  group('TasbeehController', () {
    test('initializes with first preset and count = 0', () {
      final state = container.read(tasbeehControllerProvider);

      expect(state.completedCount, 0);
      expect(state.targetCount, kTasbeehPresets.first.target);
      expect(state.dhikrText, kTasbeehPresets.first.text);
      expect(state.justCompleted, isFalse);
    });

    test('increment updates count and records daily tasbeeh stat', () async {
      final notifier = container.read(tasbeehControllerProvider.notifier);

      await notifier.increment();
      await notifier.increment();

      expect(container.read(tasbeehControllerProvider).completedCount, 2);
      verify(() => mockStatsRepo.addTasbeehCount(1)).called(2);
    });

    test('hitting target sets justCompleted and calls StreakService', () async {
      final notifier = container.read(tasbeehControllerProvider.notifier)
        ..setTarget(2);

      when(() => mockStreakService.recordCompletion())
          .thenAnswer((_) async => 30);

      await notifier.increment();
      await notifier.increment();

      final state = container.read(tasbeehControllerProvider);
      expect(state.completedCount, 2);
      expect(state.justCompleted, isTrue);
      expect(container.read(pendingMilestoneProvider), 30);
      verify(() => mockStreakService.recordCompletion()).called(1);
    });

    test('setTarget clamps values to 1..9999', () {
      final notifier = container.read(tasbeehControllerProvider.notifier)
        ..setTarget(0);
      expect(container.read(tasbeehControllerProvider).targetCount, 1);

      notifier.setTarget(50000);
      expect(container.read(tasbeehControllerProvider).targetCount, 9999);
    });

    test('reset(saveSession: true) archives session when count > 0', () async {
      final notifier = container.read(tasbeehControllerProvider.notifier);
      await notifier.increment();
      await notifier.increment();
      await notifier.reset(saveSession: true);

      expect(container.read(tasbeehControllerProvider).completedCount, 0);
      verify(() => mockTasbeehRepo.createSession(any())).called(1);
    });

    test('reset(saveSession: false) discards session without persisting',
        () async {
      final notifier = container.read(tasbeehControllerProvider.notifier);
      await notifier.increment();
      await notifier.reset(saveSession: false);

      expect(container.read(tasbeehControllerProvider).completedCount, 0);
      verifyNever(() => mockTasbeehRepo.createSession(any()));
    });
  });
}
