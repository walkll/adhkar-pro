import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/theme_provider.dart';
import '../../data/models/reminder_model.dart';
import '../../data/repositories/reminder_repository.dart';
import '../../data/services/notification_scheduler.dart';

/// Provides [ReminderRepository] backed by `SharedPreferences`.
final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ReminderRepository(prefs);
});

/// Provides the [NotificationScheduler] service.
final notificationSchedulerProvider = Provider<NotificationScheduler>(
  (ref) => NotificationScheduler(),
);

/// Manages morning and evening reminder configurations and keeps OS schedules
/// synchronized with persisted preferences.
class RemindersNotifier
    extends StateNotifier<({ReminderModel morning, ReminderModel evening})> {
  /// Creates a [RemindersNotifier] hydrated from [ReminderRepository].
  RemindersNotifier(this._repo, this._scheduler)
      : super((morning: _repo.loadMorning(), evening: _repo.loadEvening()));

  final ReminderRepository _repo;
  final NotificationScheduler _scheduler;

  /// Updates the morning reminder and reschedules or cancels it.
  Future<void> updateMorning(ReminderModel updated) async {
    state = (morning: updated, evening: state.evening);
    await _repo.saveMorning(updated);
    if (updated.enabled) {
      await _scheduler.scheduleMorningReminder(updated.timeOfDay);
    } else {
      await _scheduler.cancelMorning();
    }
  }

  /// Updates the evening reminder and reschedules or cancels it.
  Future<void> updateEvening(ReminderModel updated) async {
    state = (morning: state.morning, evening: updated);
    await _repo.saveEvening(updated);
    if (updated.enabled) {
      await _scheduler.scheduleEveningReminder(updated.timeOfDay);
    } else {
      await _scheduler.cancelEvening();
    }
  }

  /// Helper to update a reminder's scheduled [TimeOfDay].
  Future<void> setTime({
    required bool isMorning,
    required TimeOfDay time,
  }) async {
    if (isMorning) {
      await updateMorning(
        state.morning.copyWith(hour: time.hour, minute: time.minute),
      );
    } else {
      await updateEvening(
        state.evening.copyWith(hour: time.hour, minute: time.minute),
      );
    }
  }
}

/// Exposes both morning and evening [ReminderModel] states.
final remindersProvider = StateNotifierProvider<RemindersNotifier,
    ({ReminderModel morning, ReminderModel evening})>((ref) {
  final repo = ref.watch(reminderRepositoryProvider);
  final scheduler = ref.watch(notificationSchedulerProvider);
  return RemindersNotifier(repo, scheduler);
});
