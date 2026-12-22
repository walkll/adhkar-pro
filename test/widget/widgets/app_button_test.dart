import 'package:adhkar_pro/app/theme/app_theme.dart';
import 'package:adhkar_pro/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.light(),
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(body: Center(child: child)),
    ),
  );
}

void main() {
  group('AppButton', () {
    testWidgets('renders label text', (tester) async {
      await tester.pumpWidget(
        _wrap(
          AppButton(
            label: 'ابدأ الآن',
            onPressed: () {},
          ),
        ),
      );

      expect(find.text('ابدأ الآن'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('shows loading spinner and blocks taps when isLoading is true',
        (tester) async {
      var tapCount = 0;
      await tester.pumpWidget(
        _wrap(
          AppButton(
            label: 'حفظ',
            isLoading: true,
            onPressed: () => tapCount++,
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('حفظ'), findsNothing);

      await tester.tap(find.byType(InkWell));
      await tester.pump();
      expect(tapCount, 0);
    });

    testWidgets('calls onPressed when tapped', (tester) async {
      var tapCount = 0;
      await tester.pumpWidget(
        _wrap(
          AppButton(
            label: 'التالي',
            onPressed: () => tapCount++,
          ),
        ),
      );

      await tester.tap(find.text('التالي'));
      await tester.pump();

      expect(tapCount, 1);
    });

    testWidgets('is disabled when onPressed is null', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const AppButton(
            label: 'غير متاح',
            onPressed: null,
          ),
        ),
      );

      final inkWell = tester.widget<InkWell>(find.byType(InkWell));
      expect(inkWell.onTap, isNull);
    });

    testWidgets('renders icon variant with tooltip', (tester) async {
      await tester.pumpWidget(
        _wrap(
          AppButton(
            variant: AppButtonVariant.icon,
            icon: Icons.share_rounded,
            tooltip: 'مشاركة',
            onPressed: () {},
          ),
        ),
      );

      expect(find.byIcon(Icons.share_rounded), findsOneWidget);
      expect(find.byTooltip('مشاركة'), findsOneWidget);
    });
  });
}
