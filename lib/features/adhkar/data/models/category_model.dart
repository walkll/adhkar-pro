import 'package:isar/isar.dart';

part 'category_model.g.dart';

/// Isar collection representing an adhkar category (e.g. Morning, Evening).
@collection
class CategoryModel {
  /// Auto-incrementing Isar primary key.
  Id id = Isar.autoIncrement;

  /// Unique stable identifier matching the seed JSON (e.g. `"morning"`).
  @Index(unique: true)
  late String slug;

  /// Localized Arabic display name (e.g. `"أذكار الصباح"`).
  late String nameAr;

  /// Material icon lookup key (e.g. `"Icons.wb_sunny_outlined"`).
  late String iconName;

  /// ARGB 32-bit color integer (e.g. `0xFF0F5132`).
  late int colorValue;

  /// Display sort order ascending.
  late int order;

  /// Whether completing this category contributes to the daily streak.
  late bool isDaily;
}
