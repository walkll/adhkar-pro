import 'package:isar/isar.dart';

part 'daily_stats_model.g.dart';

/// Isar collection aggregating daily adhkar and tasbeeh activity.
@collection
class DailyStatsModel {
  /// Auto-incrementing Isar primary key.
  Id id = Isar.autoIncrement;

  /// Unique calendar day normalized to local midnight (`00:00:00`).
  @Index(unique: true)
  late DateTime day;

  /// Number of individual adhkar completed on [day].
  late int adhkarCompleted;

  /// Total tasbeeh taps recorded on [day].
  late int tasbeehCount;

  /// Whether the full Morning adhkar category was completed on [day].
  late bool morningDone;

  /// Whether the full Evening adhkar category was completed on [day].
  late bool eveningDone;
}

/// Normalizes any [DateTime] to local midnight for consistent daily indexing.
DateTime normalizeDay(DateTime dateTime) =>
    DateTime(dateTime.year, dateTime.month, dateTime.day);
