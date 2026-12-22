import 'package:adhkar_pro/app/theme/app_theme.dart';
import 'package:adhkar_pro/features/adhkar/presentation/widgets/circular_progress_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  group('CircularProgressRing', () {
    testWidgets('shows center child widget and renders CustomPaint',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const CircularProgressRing(
            current: 2,
            total: 3,
            child: Text('٢ / ٣'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('٢ / ٣'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('animates smoothly when progress value changes',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const CircularProgressRing(
            current: 0,
            total: 4,
            child: Text('0'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _wrap(
          const CircularProgressRing(
            current: 3,
            total: 4,
            child: Text('3'),
          ),
        ),
      );

      // Mid-animation frame verifies TweenAnimationBuilder is actively running.
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(TweenAnimationBuilder<double>), findsOneWidget);
      expect(find.text('3'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('handles zero total safely without errors', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const CircularProgressRing(
            current: 5,
            total: 0,
            child: Text('0%'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('0%'), findsOneWidget);
    });
  });
}
