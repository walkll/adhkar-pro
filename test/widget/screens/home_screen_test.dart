import 'dart:async';

import 'package:adhkar_pro/app/theme/app_theme.dart';
import 'package:adhkar_pro/app/theme/theme_provider.dart';
import 'package:adhkar_pro/core/widgets/app_empty_state.dart';
import 'package:adhkar_pro/features/adhkar/data/models/category_model.dart';
import 'package:adhkar_pro/features/adhkar/presentation/providers/adhkar_providers.dart';
import 'package:adhkar_pro/features/adhkar/presentation/providers/category_stats_provider.dart';
import 'package:adhkar_pro/features/adhkar/presentation/screens/home_screen.dart';
import 'package:adhkar_pro/features/adhkar/presentation/widgets/category_grid.dart';
import 'package:adhkar_pro/features/adhkar/presentation/widgets/greeting_header.dart';
import 'package:adhkar_pro/features/adhkar/presentation/widgets/streak_card.dart';
import 'package:adhkar_pro/features/statistics/presentation/providers/statistics_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_data.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    prefs = await SharedPreferences.getInstance();
  });

  Widget buildHome({
    required List<Override> extraOverrides,
    ValueChanged<String>? onOpenCategory,
  }) {
    return ProviderScope(
      overrides: <Override>[
        sharedPreferencesProvider.overrideWithValue(prefs),
        currentStreakProvider.overrideWith((_) async => 5),
        bestStreakProvider.overrideWith((_) async => 12),
        dailyDhikrProvider.overrideWith((_) async => sampleAdhkar().first),
        categoryStatsProvider.overrideWith(
          (_, __) async => const CategoryCompletionStats(completed: 1, total: 5),
        ),
        ...extraOverrides,
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: HomeScreen(onOpenCategory: onOpenCategory),
        ),
      ),
    );
  }

  group('HomeScreen', () {
    testWidgets('renders GreetingHeader, StreakCard, and CategoryGrid',
        (tester) async {
      final categories = sampleCategories();
      String? openedSlug;

      await tester.pumpWidget(
        buildHome(
          extraOverrides: <Override>[
            categoriesProvider.overrideWith((_) async => categories),
          ],
          onOpenCategory: (slug) => openedSlug = slug,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GreetingHeader), findsOneWidget);
      expect(find.byType(StreakCard), findsOneWidget);
      expect(find.byType(CategoryGrid), findsOneWidget);
      expect(find.text('أذكار الصباح'), findsWidgets);

      await tester.tap(find.text('أذكار الصباح').last);
      await tester.pump();
      expect(openedSlug, 'morning');
    });

    testWidgets('shows loading skeleton while categories load', (tester) async {
      final completer = Completer<List<CategoryModel>>();

      await tester.pumpWidget(
        buildHome(
          extraOverrides: <Override>[
            categoriesProvider.overrideWith((_) => completer.future),
          ],
        ),
      );
      await tester.pump();

      expect(find.byType(CategoryGridSkeleton), findsOneWidget);
      expect(find.byType(CategoryGrid), findsNothing);

      completer.complete(sampleCategories());
      await tester.pumpAndSettle();
      expect(find.byType(CategoryGrid), findsOneWidget);
    });

    testWidgets('shows error empty state when categories fail to load',
        (tester) async {
      await tester.pumpWidget(
        buildHome(
          extraOverrides: <Override>[
            categoriesProvider.overrideWith(
              (_) => Future<List<CategoryModel>>.error(
                Exception('database read failed'),
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppEmptyState), findsOneWidget);
      expect(find.text('تعذّر تحميل أقسام الأذكار'), findsOneWidget);
    });

    testWidgets('handles empty dhikr of the day gracefully', (tester) async {
      await tester.pumpWidget(
        buildHome(
          extraOverrides: <Override>[
            categoriesProvider.overrideWith((_) async => sampleCategories()),
            dailyDhikrProvider.overrideWith((_) async => null),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ذِكْر اليوم'), findsNothing);
      expect(find.byType(CategoryGrid), findsOneWidget);
    });
  });
}
