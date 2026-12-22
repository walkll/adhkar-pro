import 'package:isar/isar.dart';

part 'favorite_model.g.dart';

/// Isar collection storing user-favorited dhikr IDs without altering
/// [DhikrModel]'s schema.
@collection
class FavoriteModel {
  /// Auto-incrementing Isar primary key.
  Id id = Isar.autoIncrement;

  /// Unique reference to `DhikrModel.id`.
  @Index(unique: true)
  late int dhikrId;

  /// Timestamp when the dhikr was starred.
  late DateTime createdAt;
}
