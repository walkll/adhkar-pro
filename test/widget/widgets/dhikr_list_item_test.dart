import 'package:adhkar_pro/app/theme/app_theme.dart';
import 'package:adhkar_pro/features/adhkar/data/models/dhikr_model.dart';
import 'package:adhkar_pro/features/adhkar/data/repositories/adhkar_repository.dart';
import 'package:adhkar_pro/features/adhkar/presentation/providers/adhkar_providers.dart';
import 'package:adhkar_pro/features/adhkar/presentation/widgets/dhikr_list_item.dart';
import 'package:adhkar_pro/features/statistics/data/repositories/statistics_repository.dart';
import 'package:adhkar_pro/features/statistics/presentation/providers/statistics_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_data.dart';

class _MockAdhkarRepository extends Mock implements AdhkarRepository {}

class _MockStatisticsRepository extends Mock implements StatisticsRepository {}

void main() {
  late _MockAdhkarRepository mockAdhkarRepo;
  late _MockStatisticsRepository mockStatsRepo;
  late DhikrModel dhikr;

  setUpAll(() {
    registerFallbackValue(DateTime.now());
  });

  setUp(() {
    mockAdhkarRepo = _MockAdhkarRepository();
    mockStatsRepo = _MockStatisticsRepository();
    dhikr = makeDhikr(
      id: 1,
      arabicText: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      reference: 'رواه مسلم',
      repetition: 3,
    );
    when(() => mockAdhkarRepo.resetProgress(any())).thenAnswer((_) async {});
  });

  Widget buildSubject({required VoidCallback onTap}) {
    return ProviderScope(
      overrides: <Override>[
        adhkarRepositoryProvider.overrideWithValue(mockAdhkarRepo),
        statisticsRepositoryProvider.overrideWithValue(mockStatsRepo),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: DhikrListItem(
              dhikr: dhikr,
              onTap: onTap,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders dhikr text, reference, progress pill, and handles tap',
      (tester) async {
    when(() => mockAdhkarRepo.getProgress(any(), any()))
        .thenAnswer((_) async => 1);
    var tapped = false;

    await tester.pumpWidget(buildSubject(onTap: () => tapped = true));
    await tester.pumpAndSettle();

    expect(find.text('سُبْحَانَ اللَّهِ وَبِحَمْدِهِ'), findsOneWidget);
    expect(find.text('رواه مسلم'), findsOneWidget);
    expect(find.text('١ / ٣'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);

    await tester.tap(find.byType(DhikrListItem));
    expect(tapped, isTrue);
  });

  testWidgets('shows completion icon when count reaches target',
      (tester) async {
    when(() => mockAdhkarRepo.getProgress(any(), any()))
        .thenAnswer((_) async => 3);

    await tester.pumpWidget(buildSubject(onTap: () {}));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    expect(find.text('٣ / ٣'), findsOneWidget);
  });

  testWidgets('long-press resets progress when count > 0', (tester) async {
    when(() => mockAdhkarRepo.getProgress(any(), any()))
        .thenAnswer((_) async => 2);

    await tester.pumpWidget(buildSubject(onTap: () {}));
    await tester.pumpAndSettle();

    await tester.longPress(find.byType(InkWell).first);
    await tester.pumpAndSettle();

    verify(() => mockAdhkarRepo.resetProgress(any())).called(1);
    expect(find.text('تم تصفير العدّاد لهذا الذكر'), findsOneWidget);
  });
}
