import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/utils/date_time_utils.dart';

void main() {
  group('DateTimeUtils calendar days and UTC roundtrips', () {
    final sampleDates = [
      DateTime(1950, 1, 1),
      DateTime(1975, 6, 15),
      DateTime(1988, 10, 31),
      DateTime(2000, 2, 29),
      DateTime(2015, 3, 8),
      DateTime(2020, 11, 1),
      DateTime(2026, 12, 3),
      DateTime(2026, 12, 31),
    ];

    for (final date in sampleDates) {
      test('UTC millis roundtrip preserves ${date.year}-${date.month}-${date.day}', () {
        final millis = DateTimeUtils.utcMillisFromLocalDate(date);
        final decoded = DateTimeUtils.localDateFromUtcMillis(millis);
        expect(decoded, date);
      });
    }

    const countdownCases = [
      (2026, 12, 3, 2026, 12, 3, 0),
      (2026, 12, 3, 2026, 12, 4, 1),
      (2026, 12, 3, 2026, 12, 10, 7),
      (2026, 12, 3, 2027, 1, 2, 30),
      (2026, 12, 3, 2027, 1, 3, 31),
      (2026, 12, 31, 2027, 1, 1, 1),
      (2024, 2, 28, 2024, 3, 1, 2),
      (2025, 2, 28, 2025, 3, 1, 1),
    ];

    for (final (ry, rm, rd, ty, tm, td, expectedDays) in countdownCases) {
      test('daysUntil from $ry-$rm-$rd to $ty-$tm-$td is $expectedDays', () {
        expect(
          DateTimeUtils.daysUntil(
            DateTime(ty, tm, td),
            referenceLocal: DateTime(ry, rm, rd),
          ),
          expectedDays,
        );
      });
    }

    const ageCases = [
      (1990, 2026, 36),
      (2000, 2026, 26),
      (2026, 2026, 0),
      (2030, 2026, 0),
    ];

    for (final (birthYear, occYear, expectedAge) in ageCases) {
      test('turningAge from $birthYear to $occYear is $expectedAge', () {
        expect(
          DateTimeUtils.turningAge(
            DateTime(birthYear, 5, 10),
            DateTime(occYear, 5, 10),
          ),
          expectedAge,
        );
      });
    }
  });
}
