import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart';

import '../../../statistics/data/repositories/statistics_repository.dart';
import '../../../statistics/presentation/providers/statistics_providers.dart';
import '../../data/models/tasbeeh_session_model.dart';
import '../../data/repositories/tasbeeh_repository.dart';
import 'tasbeeh_providers.dart';

/// Built-in preset dhikrs for the free-mode electronic Tasbeeh.
const List<({String text, int target})> kTasbeehPresets =
    <({String text, int target})>[
  (text: 'سُبْحَانَ اللَّهِ', target: 33),
  (text: 'الْحَمْدُ لِلَّهِ', target: 33),
  (text: 'اللَّهُ أَكْبَرُ', target: 34),
  (text: 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ', target: 100),
  (text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', target: 100),
  (text: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ', target: 33),
  (text: 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ', target: 100),
];

/// Immutable state for the active free-mode Tasbeeh session.
@immutable
class TasbeehState {
  /// Creates a [TasbeehState].
  const TasbeehState({
    required this.dhikrText,
    required this.targetCount,
    required this.completedCount,
    required this.startedAt,
    this.justCompleted = false,
  });

  /// Active dhikr phrase displayed on the screen.
  final String dhikrText;

  /// Current repetition goal (e.g. `33`, `99`, `100`, or custom).
  final int targetCount;

  /// Current tap count in the active session.
  final int completedCount;

  /// Timestamp when the session began.
  final DateTime startedAt;

  /// Flag raised briefly when [completedCount] hits [targetCount].
  final bool justCompleted;

  /// Returns a copy with updated fields.
  TasbeehState copyWith({
    String? dhikrText,
    int? targetCount,
    int? completedCount,
    DateTime? startedAt,
    bool? justCompleted,
  }) {
    return TasbeehState(
      dhikrText: dhikrText ?? this.dhikrText,
      targetCount: targetCount ?? this.targetCount,
      completedCount: completedCount ?? this.completedCount,
      startedAt: startedAt ?? this.startedAt,
      justCompleted: justCompleted ?? this.justCompleted,
    );
  }
}

/// Manages active Tasbeeh counting, haptic/vibration feedback, and persistence
/// to Isar via [TasbeehRepository] and [StatisticsRepository].
class TasbeehController extends StateNotifier<TasbeehState> {
  /// Creates a [TasbeehController].
  TasbeehController({
    required TasbeehRepository tasbeehRepository,
    required StatisticsRepository statisticsRepository,
    required Ref ref,
  })  : _tasbeehRepo = tasbeehRepository,
        _statsRepo = statisticsRepository,
        _ref = ref,
        super(
          TasbeehState(
            dhikrText: kTasbeehPresets.first.text,
            targetCount: kTasbeehPresets.first.target,
            completedCount: 0,
            startedAt: DateTime.now(),
          ),
        );

  final TasbeehRepository _tasbeehRepo;
  final StatisticsRepository _statsRepo;
  final Ref _ref;

  /// Increments the counter, triggers haptics, and vibrates on target hit.
  Future<void> increment() async {
    final next = state.completedCount + 1;
    final hitTarget = next == state.targetCount;
    state = state.copyWith(
      completedCount: next,
      justCompleted: hitTarget,
    );

    if (hitTarget) {
      await HapticFeedback.heavyImpact();
      final hasVibrator = await Vibration.hasVibrator() ?? false;
      if (hasVibrator) {
        await Vibration.vibrate(duration: 240);
      }
      final milestone =
          await _ref.read(streakServiceProvider).recordCompletion();
      if (milestone != null) {
        _ref.read(pendingMilestoneProvider.notifier).state = milestone;
      }
      _ref
        ..invalidate(currentStreakProvider)
        ..invalidate(bestStreakProvider);
    } else {
      await HapticFeedback.lightImpact();
    }

    await _statsRepo.addTasbeehCount(1);
    _ref.invalidate(todayStatsProvider);
  }

  /// Switches the active preset dhikr and resets the tap count.
  void selectPreset({required String text, required int target}) {
    state = TasbeehState(
      dhikrText: text,
      targetCount: target,
      completedCount: 0,
      startedAt: DateTime.now(),
    );
  }

  /// Updates the active target count (`1..9999`).
  void setTarget(int target) {
    state = state.copyWith(
      targetCount: target.clamp(1, 9999),
      justCompleted: false,
    );
  }

  /// Resets the counter, optionally archiving the session to Isar first.
  Future<void> reset({required bool saveSession}) async {
    if (saveSession && state.completedCount > 0) {
      final session = TasbeehSessionModel()
        ..dhikrText = state.dhikrText
        ..targetCount = state.targetCount
        ..completedCount = state.completedCount
        ..startedAt = state.startedAt
        ..completedAt = DateTime.now();
      await _tasbeehRepo.createSession(session);
      _ref
        ..invalidate(recentTasbeehSessionsProvider)
        ..invalidate(totalTasbeehCountProvider);
    }

    state = state.copyWith(
      completedCount: 0,
      startedAt: DateTime.now(),
      justCompleted: false,
    );
  }
}

/// Exposes the active [TasbeehController] and its [TasbeehState].
final tasbeehControllerProvider =
    StateNotifierProvider<TasbeehController, TasbeehState>((ref) {
  final tasbeehRepo = ref.watch(tasbeehRepositoryProvider);
  final statsRepo = ref.watch(statisticsRepositoryProvider);
  return TasbeehController(
    tasbeehRepository: tasbeehRepo,
    statisticsRepository: statsRepo,
    ref: ref,
  );
});
