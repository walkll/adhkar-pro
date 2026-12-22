import 'package:isar/isar.dart';

part 'dhikr_progress_model.g.dart';

/// Isar collection storing per-day recitation progress for a single dhikr.
@collection
class DhikrProgressModel {
  /// Auto-incrementing Isar primary key.
  Id id = Isar.autoIncrement;

  /// Deterministic hash key derived from `categorySlug` and `arabicText`.
  @Index()
  late String dhikrKey;

  /// Category slug owning this dhikr.
  late String categorySlug;

  /// Completed repetition count recorded for [date].
  late int currentCount;

  /// Calendar date normalized to local midnight (`00:00:00`).
  late DateTime date;

  /// Timestamp of the latest increment or reset.
  late DateTime updatedAt;
}

/// Computes a stable deterministic key for a dhikr across database re-seeds.
String buildDhikrKey({
  required String categorySlug,
  required String arabicText,
}) {
  final input = '$categorySlug::${arabicText.trim()}';
  var hash = 0x811c9dc5;
  for (final codeUnit in input.codeUnits) {
    hash ^= codeUnit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return '${categorySlug}_${hash.toRadixString(16).padLeft(8, '0')}';
}
