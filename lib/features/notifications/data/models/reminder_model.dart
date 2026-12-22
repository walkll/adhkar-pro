import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Immutable reminder configuration stored in `SharedPreferences` (not Isar).
@immutable
class ReminderModel {
  /// Creates a [ReminderModel].
  const ReminderModel({
    required this.type,
    required this.enabled,
    required this.hour,
    required this.minute,
    this.snoozeEnabled = true,
  });

  /// Restores a [ReminderModel] from decoded JSON.
  factory ReminderModel.fromJson(Map<String, dynamic> json) {
    return ReminderModel(
      type: json['type'] as String? ?? 'morning',
      enabled: json['enabled'] as bool? ?? false,
      hour: (json['hour'] as int? ?? 6).clamp(0, 23),
      minute: (json['minute'] as int? ?? 30).clamp(0, 59),
      snoozeEnabled: json['snoozeEnabled'] as bool? ?? true,
    );
  }

  /// Reminder identifier: `'morning'` or `'evening'`.
  final String type;

  /// Whether daily scheduled notifications are active.
  final bool enabled;

  /// Hour of day in 24-hour format (`0..23`).
  final int hour;

  /// Minute of hour (`0..59`).
  final int minute;

  /// Whether the 10-minute snooze option is enabled for this reminder.
  final bool snoozeEnabled;

  /// Default morning reminder (`06:30`).
  static const ReminderModel defaultMorning = ReminderModel(
    type: 'morning',
    enabled: true,
    hour: 6,
    minute: 30,
  );

  /// Default evening reminder (`17:30`).
  static const ReminderModel defaultEvening = ReminderModel(
    type: 'evening',
    enabled: true,
    hour: 17,
    minute: 30,
  );

  /// Converts [hour] and [minute] into a Flutter [TimeOfDay].
  TimeOfDay get timeOfDay => TimeOfDay(hour: hour, minute: minute);

  /// Serializes this reminder to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'type': type,
        'enabled': enabled,
        'hour': hour,
        'minute': minute,
        'snoozeEnabled': snoozeEnabled,
      };

  /// Returns a copy with selectively updated fields.
  ReminderModel copyWith({
    String? type,
    bool? enabled,
    int? hour,
    int? minute,
    bool? snoozeEnabled,
  }) {
    return ReminderModel(
      type: type ?? this.type,
      enabled: enabled ?? this.enabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      snoozeEnabled: snoozeEnabled ?? this.snoozeEnabled,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReminderModel &&
          other.type == type &&
          other.enabled == enabled &&
          other.hour == hour &&
          other.minute == minute &&
          other.snoozeEnabled == snoozeEnabled;

  @override
  int get hashCode => Object.hash(type, enabled, hour, minute, snoozeEnabled);
}
