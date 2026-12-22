import 'package:adhkar_pro/features/adhkar/data/models/category_model.dart';
import 'package:adhkar_pro/features/adhkar/data/models/dhikr_model.dart';
import 'package:adhkar_pro/features/adhkar/data/models/dhikr_progress_model.dart';
import 'package:adhkar_pro/features/adhkar/data/repositories/adhkar_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_data.dart';
import '../../helpers/test_isar.dart';

void main() {
  late TestIsar testIsar;
  late AdhkarRepositoryImpl repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    testIsar = await TestIsar.open(namePrefix: 'adhkar_repo_test');
    await testIsar.seed(
      categories: <CategoryModel>[
        makeCategory(
          id: 2,
          slug: 'evening',
          nameAr: 'أذكار المساء',
          order: 2,
        ),
        makeCategory(
          id: 1,
          slug: 'morning',
          nameAr: 'أذكار الصباح',
          order: 1,
        ),
      ],
      adhkar: <DhikrModel>[
        makeDhikr(
          id: 20,
          categorySlug: 'morning',
          arabicText: 'الذكر الثاني',
          order: 2,
        ),
        makeDhikr(
          id: 10,
          categorySlug: 'morning',
          arabicText: 'الذكر الأول',
          order: 1,
        ),
        makeDhikr(
          id: 30,
          categorySlug: 'evening',
          arabicText: 'ذكر المساء',
          order: 1,
        ),
      ],
    );
    repository = AdhkarRepositoryImpl(isar: testIsar.isar, prefs: prefs);
  });

  tearDown(() async {
    await testIsar.close();
  });

  group('AdhkarRepositoryImpl', () {
    test('getAllCategories returns categories ordered ascending by order',
        () async {
      final categories = await repository.getAllCategories();

      expect(categories.map((c) => c.slug).toList(), <String>[
        'morning',
        'evening',
      ]);
    });

    test('getByCategory returns ordered list for the requested slug',
        () async {
      final items = await repository.getByCategory('morning');

      expect(items.length, 2);
      expect(items.map((d) => d.order).toList(), <int>[1, 2]);
      expect(items.first.arabicText, 'الذكر الأول');
    });

    test('getById returns matching dhikr or null when absent', () async {
      expect((await repository.getById(10))?.arabicText, 'الذكر الأول');
      expect(await repository.getById(9999), isNull);
    });

    test('saveProgress persists and updates count for today', () async {
      final key = buildDhikrKey(
        categorySlug: 'morning',
        arabicText: 'الذكر الأول',
      );
      final today = DateTime.now();

      await repository.saveProgress(key, 1, today, categorySlug: 'morning');
      expect(await repository.getProgress(key, today), 1);

      await repository.saveProgress(key, 3, today, categorySlug: 'morning');
      expect(await repository.getProgress(key, today), 3);
    });

    test('getProgress returns 0 when no entry exists for that date', () async {
      final key = buildDhikrKey(
        categorySlug: 'morning',
        arabicText: 'الذكر الأول',
      );
      final yesterday = DateTime.now().subtract(const Duration(days: 1));

      await repository.saveProgress(key, 2, DateTime.now());

      expect(await repository.getProgress(key, yesterday), 0);
    });

    test('resetProgress clears today progress without affecting other days',
        () async {
      final key = buildDhikrKey(
        categorySlug: 'morning',
        arabicText: 'الذكر الأول',
      );
      final today = DateTime.now();
      final yesterday = today.subtract(const Duration(days: 1));

      await repository.saveProgress(key, 2, yesterday, categorySlug: 'morning');
      await repository.saveProgress(key, 3, today, categorySlug: 'morning');

      await repository.resetProgress(key);

      expect(await repository.getProgress(key, today), 0);
      expect(await repository.getProgress(key, yesterday), 2);
    });

    test('toggleFavorite persists and removes dhikr keys', () async {
      const key = 'morning_12345';

      await repository.toggleFavorite(key);
      expect(await repository.getFavorites(), <String>{key});

      await repository.toggleFavorite(key);
      expect(await repository.getFavorites(), isEmpty);
    });
  });
}
