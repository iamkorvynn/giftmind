import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/models/person.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:giftmind/utils/upcoming_calculator.dart';

void main() {
  group('UpcomingCalculator edge cases', () {
    test('breaks ties alphabetically when daysUntil are equal', () {
      final ref = DateTime(2026, 12, 3);
      final date = DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 12, 10));

      final items = UpcomingCalculator.buildUpcoming(
        occasions: [
          Occasion(
            id: 1,
            title: 'Zebra Party',
            type: OccasionType.custom,
            dateMillis: date,
            createdAtMillis: 0,
          ),
          Occasion(
            id: 2,
            title: 'Alpha Dinner',
            type: OccasionType.custom,
            dateMillis: date,
            createdAtMillis: 0,
          ),
        ],
        people: const [],
        referenceLocal: ref,
      );

      expect(items.map((i) => i.displayTitle), ['Alpha Dinner', 'Zebra Party']);
    });

    test('withinDays includes day 7 and excludes day 8', () {
      final ref = DateTime(2026, 12, 3);
      final items = UpcomingCalculator.buildUpcoming(
        occasions: [
          Occasion(
            id: 1,
            title: 'Day 7',
            type: OccasionType.custom,
            dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 12, 10)),
            createdAtMillis: 0,
          ),
          Occasion(
            id: 2,
            title: 'Day 8',
            type: OccasionType.custom,
            dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 12, 11)),
            createdAtMillis: 0,
          ),
        ],
        people: const [],
        referenceLocal: ref,
      );

      final within7 = UpcomingCalculator.withinDays(items, 7);
      expect(within7.map((i) => i.displayTitle), ['Day 7']);
    });

    test('computes turningAge on Feb 29 birthday in non-leap year', () {
      final ref = DateTime(2026, 2, 1);
      final bday = DateTimeUtils.utcMillisFromLocalDate(DateTime(2000, 2, 29));
      final person = Person(
        id: 1,
        name: 'Leaper',
        birthdayMillis: bday,
        relationship: 'Friend',
        createdAtMillis: 0,
      );
      final occ = Occasion(
        id: 1,
        personId: 1,
        title: 'Birthday',
        type: OccasionType.birthday,
        dateMillis: bday,
        isAutoBirthday: true,
        createdAtMillis: 0,
      );

      final items = UpcomingCalculator.buildUpcoming(
        occasions: [occ],
        people: [person],
        referenceLocal: ref,
      );

      expect(items.first.nextOccurrenceLocal, DateTime(2026, 2, 28));
      expect(items.first.daysUntil, 27);
      expect(items.first.turningAge, 26);
    });
  });
}
