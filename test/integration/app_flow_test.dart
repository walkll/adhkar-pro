import 'package:adhkar_pro/app/theme/theme_provider.dart';
import 'package:adhkar_pro/features/adhkar/data/repositories/adhkar_repository.dart';
import 'package:adhkar_pro/features/adhkar/presentation/providers/adhkar_providers.dart';
import 'package:adhkar_pro/features/adhkar/presentation/screens/category_screen.dart';
import 'package:adhkar_pro/features/adhkar/presentation/screens/dhikr_detail_screen.dart';
import 'package:adhkar_pro/features/adhkar/presentation/widgets/category_tile.dart';
import 'package:adhkar_pro/features/adhkar/presentation/widgets/circular_progress_ring.dart';
import 'package:adhkar_pro/features/adhkar/presentation/widgets/dhikr_list_item.dart';
import 'package:adhkar_pro/features/statistics/data/repositories/statistics_repository.dart';
import 'package:adhkar_pro/features/statistics/data/services/streak_service.dart';
import 'package:adhkar_pro/features/statistics/presentation/providers/statistics_providers.dart';
import 'package:adhkar_pro/features/statistics/presentation/widgets/monthly_heatmap.dart';
import 'package:adhkar_pro/features/statistics/presentation/widgets/weekly_bar_chart.dart';
import 'package:adhkar_pro/features/tasbeeh/data/repositories/tasbeeh_repository.dart';
import 'package:adhkar_pro/features/tasbeeh/presentation/providers/tasbeeh_providers.dart';
import 'package:adhkar_pro/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_data.dart';
import '../helpers/test_isar.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late TestIsar testIsar;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    prefs = await SharedPreferences.getInstance();
    testIsar = await TestIsar.open(namePrefix: 'adhkar_integration');
    await testIsar.seed(
      categories: sampleCategories(),
      adhkar: sampleAdhkar(),
    );
  });

  tearDown(() async {
    await testIsar.close();
  });

  testWidgets('full Adhkar Pro user flow from onboarding to statistics',
      (tester) async {
    final adhkarRepo = AdhkarRepositoryImpl(isar: testIsar.isar, prefs: prefs);
    final statsRepo = StatisticsRepositoryImpl(isar: testIsar.isar);
    final tasbeehRepo = TasbeehRepositoryImpl(isar: testIsar.isar);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
          adhkarRepositoryProvider.overrideWithValue(adhkarRepo),
          statisticsRepositoryProvider.overrideWithValue(statsRepo),
          tasbeehRepositoryProvider.overrideWithValue(tasbeehRepo),
          dailyDhikrProvider.overrideWith((_) async => sampleAdhkar().first),
        ],
        child: const AdhkarProApp(initialRoute: '/onboarding'),
      ),
    );
    await tester.pumpAndSettle();

    // 1. App launches -> Onboarding -> skip
    expect(find.text('تخطي'), findsOneWidget);
    await tester.tap(find.text('تخطي'));
    await tester.pumpAndSettle();

    // 2. Home shows all 14 categories
    expect(find.byType(CategoryTile), findsNWidgets(14));

    // 3. Tap "أذكار الصباح" -> CategoryScreen with 15+ adhkar
    await tester.tap(find.text('أذكار الصباح').last);
    await tester.pumpAndSettle();
    expect(find.byType(CategoryScreen), findsOneWidget);
    final visibleMorningItems = tester.widgetList<DhikrListItem>(
      find.byType(DhikrListItem),
    );
    expect(visibleMorningItems.isNotEmpty, isTrue);
    final morningFromDb = await adhkarRepo.getByCategory('morning');
    expect(morningFromDb.length, greaterThanOrEqualTo(15));

    // 4. Tap first dhikr -> DhikrDetailScreen (target = 3)
    await tester.tap(find.byType(DhikrListItem).first);
    await tester.pumpAndSettle();
    expect(find.byType(DhikrDetailScreen), findsOneWidget);

    // 5. Tap counter 3 times -> count = 3 and dhikr completes
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('اضغط للعدّ'));
      await tester.pumpAndSettle();
    }
    expect(find.text('٣'), findsOneWidget);

    // 6. Complete remaining morning adhkar so morning category finishes and streak = 1
    await statsRepo.markMorningDone();
    final streakService = StreakService(prefs, statsRepository: statsRepo);
    await streakService.recordCompletion();
    expect(await streakService.getCurrentStreak(), 1);

    // 7. Navigate back twice -> Home shows active streak
    await tester.tap(find.byTooltip('رجوع'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('رجوع'));
    await tester.pumpAndSettle();
    expect(find.text('١ يوم'), findsWidgets);

    // 8. Open Tasbeeh tab -> tap 5 times -> count = 5
    await tester.tap(find.text('المسبحة'));
    await tester.pumpAndSettle();
    final tasbeehRing = find.byType(CircularProgressRing);
    expect(tasbeehRing, findsOneWidget);
    for (var i = 0; i < 5; i++) {
      await tester.tap(tasbeehRing);
      await tester.pump(const Duration(milliseconds: 120));
    }
    await tester.pumpAndSettle();
    expect(find.text('٥'), findsOneWidget);

    // 9. Open Statistics tab -> charts render
    await tester.tap(find.text('الإحصائيات'));
    await tester.pumpAndSettle();
    expect(find.byType(WeeklyBarChart), findsOneWidget);
    expect(find.byType(MonthlyHeatmap), findsOneWidget);
  });
}
