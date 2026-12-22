import 'package:adhkar_pro/features/adhkar/data/models/category_model.dart';
import 'package:adhkar_pro/features/adhkar/data/models/dhikr_model.dart';
import 'package:adhkar_pro/features/statistics/data/models/daily_stats_model.dart';
import 'package:adhkar_pro/features/tasbeeh/data/models/tasbeeh_session_model.dart';

/// Builds a [CategoryModel] fixture with sensible defaults.
CategoryModel makeCategory({
  int? id,
  String slug = 'morning',
  String nameAr = 'أذكار الصباح',
  String iconName = 'Icons.wb_sunny_outlined',
  int colorValue = 0xFF0F5132,
  int order = 1,
  bool isDaily = true,
}) {
  final model = CategoryModel()
    ..slug = slug
    ..nameAr = nameAr
    ..iconName = iconName
    ..colorValue = colorValue
    ..order = order
    ..isDaily = isDaily;
  if (id != null) {
    model.id = id;
  }
  return model;
}

/// Builds a [DhikrModel] fixture with sensible defaults.
DhikrModel makeDhikr({
  int? id,
  String categorySlug = 'morning',
  String arabicText = 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
  String? transliteration = 'SubhanAllahi wa bihamdihi',
  String? translationEn = 'Glory and praise be to Allah',
  int repetition = 3,
  String? reference = 'رواه مسلم',
  String? audioAsset,
  int order = 1,
}) {
  final model = DhikrModel()
    ..categorySlug = categorySlug
    ..arabicText = arabicText
    ..transliteration = transliteration
    ..translationEn = translationEn
    ..repetition = repetition
    ..reference = reference
    ..audioAsset = audioAsset
    ..order = order;
  if (id != null) {
    model.id = id;
  }
  return model;
}

/// Builds a [DailyStatsModel] fixture normalized to local midnight.
DailyStatsModel makeDailyStats({
  required DateTime day,
  int adhkarCompleted = 0,
  int tasbeehCount = 0,
  bool morningDone = false,
  bool eveningDone = false,
}) {
  return DailyStatsModel()
    ..day = normalizeDay(day)
    ..adhkarCompleted = adhkarCompleted
    ..tasbeehCount = tasbeehCount
    ..morningDone = morningDone
    ..eveningDone = eveningDone;
}

/// Builds a [TasbeehSessionModel] fixture.
TasbeehSessionModel makeTasbeehSession({
  String dhikrText = 'سُبْحَانَ اللَّهِ',
  int targetCount = 33,
  int completedCount = 33,
  DateTime? startedAt,
  DateTime? completedAt,
}) {
  final start = startedAt ?? DateTime.now();
  return TasbeehSessionModel()
    ..dhikrText = dhikrText
    ..targetCount = targetCount
    ..completedCount = completedCount
    ..startedAt = start
    ..completedAt = completedAt ?? start;
}

/// Returns all 14 canonical Adhkar Pro categories matching seed assets.
List<CategoryModel> sampleCategories() => <CategoryModel>[
      makeCategory(
        id: 1,
        slug: 'morning',
        nameAr: 'أذكار الصباح',
        iconName: 'Icons.wb_sunny_outlined',
        colorValue: 0xFF0F5132,
        order: 1,
        isDaily: true,
      ),
      makeCategory(
        id: 2,
        slug: 'evening',
        nameAr: 'أذكار المساء',
        iconName: 'Icons.nights_stay_outlined',
        colorValue: 0xFF1A4358,
        order: 2,
        isDaily: true,
      ),
      makeCategory(
        id: 3,
        slug: 'sleep',
        nameAr: 'أذكار النوم',
        iconName: 'Icons.bedtime_outlined',
        colorValue: 0xFF283593,
        order: 3,
        isDaily: true,
      ),
      makeCategory(
        id: 4,
        slug: 'wakeup',
        nameAr: 'أذكار الاستيقاظ',
        iconName: 'Icons.wb_twilight_outlined',
        colorValue: 0xFFBF7D21,
        order: 4,
        isDaily: true,
      ),
      makeCategory(
        id: 5,
        slug: 'after_prayer',
        nameAr: 'أذكار بعد الصلاة',
        iconName: 'Icons.mosque_outlined',
        colorValue: 0xFF0A6847,
        order: 5,
        isDaily: true,
      ),
      makeCategory(
        id: 6,
        slug: 'before_prayer',
        nameAr: 'أذكار قبل الصلاة',
        iconName: 'Icons.self_improvement_outlined',
        colorValue: 0xFF1B5E20,
        order: 6,
        isDaily: false,
      ),
      makeCategory(
        id: 7,
        slug: 'travel',
        nameAr: 'أذكار السفر',
        iconName: 'Icons.flight_takeoff_outlined',
        colorValue: 0xFF006064,
        order: 7,
        isDaily: false,
      ),
      makeCategory(
        id: 8,
        slug: 'food',
        nameAr: 'أذكار الطعام',
        iconName: 'Icons.restaurant_outlined',
        colorValue: 0xFF5D4037,
        order: 8,
        isDaily: false,
      ),
      makeCategory(
        id: 9,
        slug: 'sickness',
        nameAr: 'أذكار المرض',
        iconName: 'Icons.healing_outlined',
        colorValue: 0xFF8E24AA,
        order: 9,
        isDaily: false,
      ),
      makeCategory(
        id: 10,
        slug: 'distress',
        nameAr: 'أذكار الكرب',
        iconName: 'Icons.volunteer_activism_outlined',
        colorValue: 0xFF455A64,
        order: 10,
        isDaily: false,
      ),
      makeCategory(
        id: 11,
        slug: 'istighfar',
        nameAr: 'الاستغفار والتوبة',
        iconName: 'Icons.spa_outlined',
        colorValue: 0xFF2E7D32,
        order: 11,
        isDaily: false,
      ),
      makeCategory(
        id: 12,
        slug: 'ruqyah',
        nameAr: 'الرقية الشرعية',
        iconName: 'Icons.shield_outlined',
        colorValue: 0xFF4E342E,
        order: 12,
        isDaily: false,
      ),
      makeCategory(
        id: 13,
        slug: 'quranic_dua',
        nameAr: 'أدعية قرآنية',
        iconName: 'Icons.menu_book_outlined',
        colorValue: 0xFF0F5132,
        order: 13,
        isDaily: false,
      ),
      makeCategory(
        id: 14,
        slug: 'sunnah_dua',
        nameAr: 'أدعية نبوية',
        iconName: 'Icons.auto_awesome_outlined',
        colorValue: 0xFFA88A2A,
        order: 14,
        isDaily: false,
      ),
    ];

/// Returns 16 authentic-style morning adhkar plus a few evening entries
/// suitable for repository and integration tests.
List<DhikrModel> sampleAdhkar() => <DhikrModel>[
      for (var i = 1; i <= 16; i++)
        makeDhikr(
          id: i,
          categorySlug: 'morning',
          arabicText: i == 1
              ? 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ'
              : 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ ($i)',
          repetition: i == 1 ? 3 : 1,
          reference: 'رواه مسلم',
          order: i,
        ),
      makeDhikr(
        id: 17,
        categorySlug: 'evening',
        arabicText: 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ',
        repetition: 1,
        reference: 'رواه مسلم',
        order: 1,
      ),
      makeDhikr(
        id: 18,
        categorySlug: 'evening',
        arabicText: 'اللَّهُمَّ بِكَ أَمْسَيْنَا وَبِكَ أَصْبَحْنَا',
        repetition: 1,
        reference: 'رواه الترمذي',
        order: 2,
      ),
    ];
