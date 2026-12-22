import 'package:adhkar_pro/core/utils/hijri_helper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('toArabicIndicNumerals', () {
    test('converts "1234" to "١٢٣٤"', () {
      expect(toArabicIndicNumerals('1234'), '١٢٣٤');
    });

    test('converts all ASCII digits while leaving non-digits untouched', () {
      expect(
        toArabicIndicNumerals('0123456789 / يوم'),
        '٠١٢٣٤٥٦٧٨٩ / يوم',
      );
    });
  });

  group('getHijriDate', () {
    test('formats Hijri date with Arabic month and Arabic-Indic numerals', () {
      final formatted = getHijriDate(DateTime(2026, 12, 21));
      final pattern = RegExp(r'^[٠-٩]{1,2}\s+[\u0600-\u06FF\s]+\s+[٠-٩]{4}$');

      expect(formatted, matches(pattern));
    });
  });

  group('getGregorianArabicDate', () {
    test('formats Gregorian date with Arabic month and Arabic-Indic numerals',
        () {
      final formatted = getGregorianArabicDate(DateTime(2026, 12, 21));

      expect(formatted, '٢١ ديسمبر ٢٠٢٦');
    });
  });
}
