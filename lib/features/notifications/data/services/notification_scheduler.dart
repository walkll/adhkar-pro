import 'package:flutter/material.dart';

import 'notification_service.dart';

/// High-level scheduler managing Adhkar Pro's recurring morning and evening
/// reminders with stable notification IDs.
class NotificationScheduler {
  NotificationScheduler({NotificationService? service})
      : _service = service ?? NotificationService.instance;

  /// Fixed notification ID for Morning Adhkar.
  static const int morningId = 1001;

  /// Fixed notification ID for Evening Adhkar.
  static const int eveningId = 1002;

  /// Fixed notification ID used for 10-minute snoozes.
  static const int snoozeId = 1099;

  final NotificationService _service;

  /// Schedules daily Morning Adhkar reminder at [time].
  Future<void> scheduleMorningReminder(TimeOfDay time) =>
      _service.scheduleDaily(
        id: morningId,
        title: 'أذكار المسلم',
        body: 'حان وقت أذكار الصباح ☀️',
        time: time,
        payload: 'category:morning',
      );

  /// Schedules daily Evening Adhkar reminder at [time].
  Future<void> scheduleEveningReminder(TimeOfDay time) =>
      _service.scheduleDaily(
        id: eveningId,
        title: 'أذكار المسلم',
        body: 'حان وقت أذكار المساء 🌙',
        time: time,
        payload: 'category:evening',
      );

  /// Cancels the Morning Adhkar reminder.
  Future<void> cancelMorning() => _service.cancel(morningId);

  /// Cancels the Evening Adhkar reminder.
  Future<void> cancelEvening() => _service.cancel(eveningId);

  /// Triggers an instant test notification previewing [categorySlug].
  Future<void> sendPreview({required String categorySlug}) =>
      _service.showInstant(
        id: snoozeId,
        title: 'أذكار المسلم',
        body: categorySlug == 'evening'
            ? 'حان وقت أذكار المساء 🌙'
            : 'حان وقت أذكار الصباح ☀️',
        payload: 'category:$categorySlug',
      );
}
