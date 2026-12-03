import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/utils/date_time_utils.dart';

void main() {
  group('DateTimeUtils', () {
    test('utcMillisFromLocalDate and localDateFromUtcMillis roundtrip calendar day', () {
      final local = DateTime(1994, 8, 27);
      final millis = DateTimeUtils.utcMillisFromLocalDate(local);
      final decoded = DateTimeUtils.localDateFromUtcMillis(millis);
      expect(decoded, DateTime(1994, 8, 27));
    });

    test('isLeapYear handles 4, 100, and 400 divisibility rules', () {
      expect(DateTimeUtils.isLeapYear(2024), isTrue);
      expect(DateTimeUtils.isLeapYear(2000), isTrue);
      expect(DateTimeUtils.isLeapYear(1900), isFalse);
      expect(DateTimeUtils.isLeapYear(2026), isFalse);
    });

    test('resolveYearlyDate falls back from Feb 29 to Feb 28 in non-leap years', () {
      expect(DateTimeUtils.resolveYearlyDate(2026, 2, 29), DateTime(2026, 2, 28));
      expect(DateTimeUtils.resolveYearlyDate(2028, 2, 29), DateTime(2028, 2, 29));
      expect(DateTimeUtils.resolveYearlyDate(2026, 12, 3), DateTime(2026, 12, 3));
    });

    test('nextYearlyOccurrence handles same day, future date, past date, and Feb 29', () {
      final today = DateTime(2026, 12, 3);
      expect(
        DateTimeUtils.nextYearlyOccurrence(DateTime(1995, 12, 3), referenceLocal: today),
        DateTime(2026, 12, 3),
      );
      expect(
        DateTimeUtils.nextYearlyOccurrence(DateTime(1995, 12, 20), referenceLocal: today),
        DateTime(2026, 12, 20),
      );
      expect(
        DateTimeUtils.nextYearlyOccurrence(DateTime(1995, 11, 1), referenceLocal: today),
        DateTime(2027, 11, 1),
      );
      expect(
        DateTimeUtils.nextYearlyOccurrence(DateTime(2000, 2, 29), referenceLocal: DateTime(2026, 2, 1)),
        DateTime(2026, 2, 28),
      );
      expect(
        DateTimeUtils.nextYearlyOccurrence(DateTime(2000, 2, 29), referenceLocal: DateTime(2026, 3, 1)),
        DateTime(2027, 2, 28),
      );
      expect(
        DateTimeUtils.nextYearlyOccurrence(DateTime(2000, 2, 29), referenceLocal: DateTime(2027, 3, 1)),
        DateTime(2028, 2, 29),
      );
    });

    test('daysUntil computes exact calendar-day difference', () {
      final ref = DateTime(2026, 12, 3);
      expect(DateTimeUtils.daysUntil(DateTime(2026, 12, 3), referenceLocal: ref), 0);
      expect(DateTimeUtils.daysUntil(DateTime(2026, 12, 4), referenceLocal: ref), 1);
      expect(DateTimeUtils.daysUntil(DateTime(2027, 1, 2), referenceLocal: ref), 30);
    });

    test('turningAge computes non-negative age on occurrence year', () {
      expect(DateTimeUtils.turningAge(DateTime(1996, 5, 10), DateTime(2026, 5, 10)), 30);
      expect(DateTimeUtils.turningAge(DateTime(2028, 1, 1), DateTime(2026, 1, 1)), 0);
    });

    test('formatting helpers return readable intl strings', () {
      final date = DateTime(2026, 12, 3);
      expect(DateTimeUtils.formatFullDate(date), contains('2026'));
      expect(DateTimeUtils.formatMonthDay(date), contains('Dec'));
      expect(DateTimeUtils.formatMonthYear(2026, 12), contains('2026'));
    });
  });
}
