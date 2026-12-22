import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/reminder_model.dart';

/// Persists morning and evening [ReminderModel] settings in `SharedPreferences`.
class ReminderRepository {
  /// Creates a [ReminderRepository].
  ReminderRepository(this._prefs);

  static const String _kMorningKey = 'adhkar_pro_reminder_morning';
  static const String _kEveningKey = 'adhkar_pro_reminder_evening';

  final SharedPreferences _prefs;

  /// Loads the saved morning reminder, falling back to defaults.
  ReminderModel loadMorning() =>
      _load(_kMorningKey, ReminderModel.defaultMorning);

  /// Loads the saved evening reminder, falling back to defaults.
  ReminderModel loadEvening() =>
      _load(_kEveningKey, ReminderModel.defaultEvening);

  /// Saves the morning reminder configuration.
  Future<void> saveMorning(ReminderModel model) =>
      _save(_kMorningKey, model);

  /// Saves the evening reminder configuration.
  Future<void> saveEvening(ReminderModel model) =>
      _save(_kEveningKey, model);

  ReminderModel _load(String key, ReminderModel fallback) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) {
      return fallback;
    }
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return ReminderModel.fromJson(map);
    } on Object {
      return fallback;
    }
  }

  Future<void> _save(String key, ReminderModel model) =>
      _prefs.setString(key, jsonEncode(model.toJson()));
}
