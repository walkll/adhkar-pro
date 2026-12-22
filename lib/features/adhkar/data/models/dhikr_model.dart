import 'package:isar/isar.dart';

part 'dhikr_model.g.dart';

/// Isar collection representing a single authentic dhikr or dua entry.
@collection
class DhikrModel {
  /// Auto-incrementing Isar primary key.
  Id id = Isar.autoIncrement;

  /// Indexed category slug linking to [CategoryModel.slug].
  @Index()
  late String categorySlug;

  /// Fully vocalized (تشكيل كامل) Arabic text.
  late String arabicText;

  /// Optional Latin transliteration for non-Arabic readers.
  String? transliteration;

  /// Optional English translation.
  String? translationEn;

  /// Recommended repetition count (e.g. 1, 3, 7, 33, 100).
  late int repetition;

  /// Authentic source reference (e.g. `"رواه البخاري"`).
  String? reference;

  /// Optional bundled or cached audio asset path.
  String? audioAsset;

  /// Sort order within its category.
  late int order;
}
