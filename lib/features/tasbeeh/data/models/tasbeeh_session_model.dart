import 'package:isar/isar.dart';

part 'tasbeeh_session_model.g.dart';

/// Isar collection recording a free-mode electronic Tasbeeh session.
@collection
class TasbeehSessionModel {
  /// Auto-incrementing Isar primary key.
  Id id = Isar.autoIncrement;

  /// Arabic text of the dhikr recited during the session.
  late String dhikrText;

  /// User-selected repetition goal (e.g. 33, 99, 100, or custom).
  late int targetCount;

  /// Total taps completed in this session.
  late int completedCount;

  /// Timestamp when the session began.
  late DateTime startedAt;

  /// Optional timestamp when the session reached its target or was saved.
  DateTime? completedAt;
}
