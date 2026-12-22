import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../statistics/data/repositories/statistics_repository.dart';
import '../../../statistics/presentation/providers/statistics_providers.dart';
import '../../data/models/dhikr_model.dart';
import '../../data/models/dhikr_progress_model.dart';
import '../../data/repositories/adhkar_repository.dart';
import 'adhkar_providers.dart';
import 'category_stats_provider.dart';

/// Immutable state representing a single dhikr's progress for today.
@immutable
class DhikrProgressState {
  /// Creates a [DhikrProgressState].
  const DhikrProgressState({
    this.currentCount = 0,
    this.isCompleted = false,
    this.isLoading = true,
  });

  /// Number of repetitions completed today.
  final int currentCount;

  /// Whether [currentCount] has reached the target repetition count.
  final bool isCompleted;

  /// Whether the initial count is still being loaded from Isar.
  final bool isLoading;

  /// Returns a copy with updated fields.
  DhikrProgressState copyWith({
    int? currentCount,
    bool? isCompleted,
    bool? isLoading,
  }) {
    return DhikrProgressState(
      currentCount: currentCount ?? this.currentCount,
      isCompleted: isCompleted ?? this.isCompleted,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Manages daily repetition progress for a specific [DhikrModel].
class DhikrProgressNotifier extends StateNotifier<DhikrProgressState> {
  /// Creates a [DhikrProgressNotifier] and immediately hydrates from Isar.
  DhikrProgressNotifier({
    required DhikrModel dhikr,
    required AdhkarRepository repository,
    required StatisticsRepository statisticsRepository,
    required Ref ref,
  })  : _dhikr = dhikr,
        _repository = repository,
        _statisticsRepository = statisticsRepository,
        _ref = ref,
        _dhikrKey = buildDhikrKey(
          categorySlug: dhikr.categorySlug,
          arabicText: dhikr.arabicText,
        ),
        super(const DhikrProgressState()) {
    _load();
  }

  final DhikrModel _dhikr;
  final AdhkarRepository _repository;
  final StatisticsRepository _statisticsRepository;
  final Ref _ref;
  final String _dhikrKey;

  Future<void> _load() async {
    try {
      final count = await _repository.getProgress(_dhikrKey, DateTime.now());
      state = DhikrProgressState(
        currentCount: count,
        isCompleted: count >= _dhikr.repetition,
        isLoading: false,
      );
    } on Object {
      state = const DhikrProgressState(isLoading: false);
    }
  }

  /// Increments today's count up to [DhikrModel.repetition] and records stats.
  Future<bool> increment() async {
    if (state.isLoading || state.isCompleted) {
      return false;
    }
    final next = state.currentCount + 1;
    final completed = next >= _dhikr.repetition;
    state = state.copyWith(currentCount: next, isCompleted: completed);

    await _repository.saveProgress(
      _dhikrKey,
      next,
      DateTime.now(),
      categorySlug: _dhikr.categorySlug,
    );

    if (completed) {
      await _statisticsRepository.incrementAdhkarCompleted();
      await _checkCategoryCompletion();
      final milestone =
          await _ref.read(streakServiceProvider).recordCompletion();
      if (milestone != null) {
        _ref.read(pendingMilestoneProvider.notifier).state = milestone;
      }
      _ref
        ..invalidate(categoryStatsProvider(_dhikr.categorySlug))
        ..invalidate(todayStatsProvider)
        ..invalidate(currentStreakProvider)
        ..invalidate(bestStreakProvider);
    }
    return completed;
  }

  /// Resets today's repetition count back to zero.
  Future<void> reset() async {
    state = state.copyWith(currentCount: 0, isCompleted: false);
    await _repository.resetProgress(_dhikrKey);
    _ref.invalidate(categoryStatsProvider(_dhikr.categorySlug));
  }

  Future<void> _checkCategoryCompletion() async {
    final categoryItems = await _repository.getByCategory(_dhikr.categorySlug);
    if (categoryItems.isEmpty) {
      return;
    }
    final today = DateTime.now();
    var allDone = true;
    for (final item in categoryItems) {
      final key = buildDhikrKey(
        categorySlug: item.categorySlug,
        arabicText: item.arabicText,
      );
      final count = await _repository.getProgress(key, today);
      if (count < item.repetition) {
        allDone = false;
        break;
      }
    }
    if (!allDone) {
      return;
    }
    if (_dhikr.categorySlug == 'morning') {
      await _statisticsRepository.markMorningDone();
    } else if (_dhikr.categorySlug == 'evening') {
      await _statisticsRepository.markEveningDone();
    }
  }
}

/// Family provider creating a scoped [DhikrProgressNotifier] per [DhikrModel].
final dhikrProgressNotifierProvider = StateNotifierProvider.autoDispose
    .family<DhikrProgressNotifier, DhikrProgressState, DhikrModel>(
  (ref, dhikr) {
    final adhkarRepo = ref.watch(adhkarRepositoryProvider);
    final statsRepo = ref.watch(statisticsRepositoryProvider);
    return DhikrProgressNotifier(
      dhikr: dhikr,
      repository: adhkarRepo,
      statisticsRepository: statsRepo,
      ref: ref,
    );
  },
);
