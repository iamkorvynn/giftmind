import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/utils/date_time_utils.dart';

void main() {
  group('DateTimeUtils leap year and Feb 29 recurrence', () {
    const leapCases = [
      (1996, true),
      (2000, true),
      (1900, false),
      (2004, true),
      (2020, true),
      (2023, false),
      (2024, true),
      (2025, false),
      (2026, false),
      (2027, false),
      (2028, true),
      (2100, false),
    ];

    for (final (year, expected) in leapCases) {
      test('isLeapYear($year) returns $expected', () {
        expect(DateTimeUtils.isLeapYear(year), expected);
      });
    }

    const febDays = [
      (2024, 29),
      (2025, 28),
      (2026, 28),
      (2028, 29),
      (2100, 28),
      (2000, 29),
    ];

    for (final (year, days) in febDays) {
      test('daysInMonth($year, 2) returns $days', () {
        expect(DateTimeUtils.daysInMonth(year, 2), days);
      });
    }

    const feb29References = [
      (2024, 2, 28, 2024, 2, 29),
      (2024, 2, 29, 2024, 2, 29),
      (2024, 3, 1, 2025, 2, 28),
      (2025, 2, 28, 2025, 2, 28),
      (2025, 3, 1, 2026, 2, 28),
      (2027, 12, 31, 2028, 2, 29),
    ];

    for (final (ry, rm, rd, ey, em, ed) in feb29References) {
      test('Feb 29 next occurrence from $ry-$rm-$rd is $ey-$em-$ed', () {
        final next = DateTimeUtils.nextYearlyOccurrence(
          DateTime(2000, 2, 29),
          referenceLocal: DateTime(ry, rm, rd),
        );
        expect(next, DateTime(ey, em, ed));
      });
    }

    test('daysInMonth returns 30 or 31 for all non-February months', () {
      const expected = {
        1: 31,
        3: 31,
        4: 30,
        5: 31,
        6: 30,
        7: 31,
        8: 31,
        9: 30,
        10: 31,
        11: 30,
        12: 31,
      };
      for (final entry in expected.entries) {
        expect(DateTimeUtils.daysInMonth(2026, entry.key), entry.value);
      }
    });
  });
}
