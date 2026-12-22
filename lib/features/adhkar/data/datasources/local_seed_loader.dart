import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/category_model.dart';
import '../models/dhikr_model.dart';
import 'isar_database.dart';

/// Loads bundled Hisn Almuslim JSON seed assets into Isar on first launch.
class LocalSeedLoader {
  LocalSeedLoader._();

  /// Path to the bundled categories JSON asset.
  static const String categoriesAssetPath = 'assets/data/categories.json';

  /// Path to the bundled adhkar JSON asset.
  static const String adhkarAssetPath = 'assets/data/adhkar.json';

  /// Seeds categories and adhkar inside a single batch transaction if empty.
  ///
  /// Skips seeding immediately when at least one [CategoryModel] already exists.
  static Future<void> loadIfEmpty() async {
    final isar = IsarDatabase.instance;
    final existingCategoryCount = await isar.categoryModels.count();
    if (existingCategoryCount > 0) {
      return;
    }

    final categoriesRaw = await rootBundle.loadString(categoriesAssetPath);
    final adhkarRaw = await rootBundle.loadString(adhkarAssetPath);

    final categoriesJson = jsonDecode(categoriesRaw) as List<dynamic>;
    final adhkarJson = jsonDecode(adhkarRaw) as List<dynamic>;

    final categories = categoriesJson.map((dynamic entry) {
      final map = entry as Map<String, dynamic>;
      return CategoryModel()
        ..slug = map['slug'] as String
        ..nameAr = map['nameAr'] as String
        ..iconName = map['iconName'] as String
        ..colorValue = map['colorValue'] as int
        ..order = map['order'] as int
        ..isDaily = map['isDaily'] as bool;
    }).toList(growable: false);

    final adhkar = adhkarJson.map((dynamic entry) {
      final map = entry as Map<String, dynamic>;
      return DhikrModel()
        ..categorySlug = map['categorySlug'] as String
        ..arabicText = map['arabicText'] as String
        ..transliteration = map['transliteration'] as String?
        ..translationEn = map['translationEn'] as String?
        ..repetition = map['repetition'] as int
        ..reference = map['reference'] as String?
        ..audioAsset = map['audioAsset'] as String?
        ..order = map['order'] as int;
    }).toList(growable: false);

    await isar.writeTxn(() async {
      await isar.categoryModels.putAll(categories);
      await isar.dhikrModels.putAll(adhkar);
    });
  }
}
