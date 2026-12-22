import 'package:adhkar_pro/core/utils/date_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isSameDay', () {
    test('returns true for identical calendar dates at different times', () {
      final a = DateTime(2026, 12, 21, 5, 10);
      final b = DateTime(2026, 12, 21, 23, 59, 59);
      expect(isSameDay(a, b), isTrue);
    });

    test('returns false for different days, months, or years', () {
      final base = DateTime(2026, 12, 21, 12);
      expect(isSameDay(base, DateTime(2026, 12, 22, 12)), isFalse);
      expect(isSameDay(base, DateTime(2026, 11, 21, 12)), isFalse);
      expect(isSameDay(base, DateTime(2025, 12, 21, 12)), isFalse);
    });
  });

  group('isMorning', () {
    test('returns true at 06:00 and within 04:00..11:59', () {
      expect(isMorning(DateTime(2026, 12, 21, 4)), isTrue);
      expect(isMorning(DateTime(2026, 12, 21, 6)), isTrue);
      expect(isMorning(DateTime(2026, 12, 21, 11, 59)), isTrue);
    });

    test('returns false outside morning window', () {
      expect(isMorning(DateTime(2026, 12, 21, 3, 59)), isFalse);
      expect(isMorning(DateTime(2026, 12, 21, 12)), isFalse);
      expect(isMorning(DateTime(2026, 12, 21, 15)), isFalse);
    });
  });

  group('isEvening', () {
    test('returns true at 18:00 and within 16:00..21:59', () {
      expect(isEvening(DateTime(2026, 12, 21, 16)), isTrue);
      expect(isEvening(DateTime(2026, 12, 21, 18)), isTrue);
      expect(isEvening(DateTime(2026, 12, 21, 21, 59)), isTrue);
    });

    test('returns false outside evening window', () {
      expect(isEvening(DateTime(2026, 12, 21, 15, 59)), isFalse);
      expect(isEvening(DateTime(2026, 12, 21, 22)), isFalse);
      expect(isEvening(DateTime(2026, 12, 21, 6)), isFalse);
    });
  });

  group('getGreetingKey and getArabicGreeting', () {
    test('returns correct key for each time period', () {
      expect(getGreetingKey(DateTime(2026, 12, 21, 7)), 'morning');
      expect(getGreetingKey(DateTime(2026, 12, 21, 14)), 'afternoon');
      expect(getGreetingKey(DateTime(2026, 12, 21, 19)), 'evening');
      expect(getGreetingKey(DateTime(2026, 12, 21, 23)), 'night');
      expect(getGreetingKey(DateTime(2026, 12, 21, 2)), 'night');
    });

    test('returns localized Arabic greeting matching period', () {
      expect(getArabicGreeting(DateTime(2026, 12, 21, 7)), 'صباح الخير والبركة');
      expect(getArabicGreeting(DateTime(2026, 12, 21, 14)), 'طاب يومك بذكر الله');
      expect(getArabicGreeting(DateTime(2026, 12, 21, 19)), 'مساء الخير والسكينة');
      expect(getArabicGreeting(DateTime(2026, 12, 21, 23)), 'طابت ليلتك بذكر الله');
    });
  });
}
