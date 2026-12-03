import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:giftmind/utils/upcoming_calculator.dart';

void main() {
  group('UpcomingCalculator type filter and window matrix', () {
    final ref = DateTime(2026, 12, 3);
    final occasions = [
      Occasion(
        id: 1,
        title: 'Bday',
        type: OccasionType.birthday,
        dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1995, 12, 4)),
        createdAtMillis: 0,
      ),
      Occasion(
        id: 2,
        title: 'Anniv',
        type: OccasionType.anniversary,
        dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2020, 12, 10)),
        createdAtMillis: 0,
      ),
      Occasion(
        id: 3,
        title: 'CustomSoon',
        type: OccasionType.custom,
        dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 12, 25)),
        createdAtMillis: 0,
      ),
      Occasion(
        id: 4,
        title: 'CustomLater',
        type: OccasionType.custom,
        dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2027, 2, 1)),
        createdAtMillis: 0,
      ),
    ];

    const filterCases = [
      (null, 4),
      (OccasionType.birthday, 1),
      (OccasionType.anniversary, 1),
      (OccasionType.custom, 2),
    ];

    for (final (filter, expectedCount) in filterCases) {
      test('buildUpcoming with typeFilter=$filter returns $expectedCount items', () {
        final items = UpcomingCalculator.buildUpcoming(
          occasions: occasions,
          people: const [],
          typeFilter: filter,
          referenceLocal: ref,
        );
        expect(items.length, expectedCount);
      });
    }

    const windowCases = [
      (0, 0),
      (1, 1),
      (7, 2),
      (30, 3),
      (90, 4),
    ];

    for (final (days, expectedCount) in windowCases) {
      test('withinDays($days) returns $expectedCount items', () {
        final items = UpcomingCalculator.buildUpcoming(
          occasions: occasions,
          people: const [],
          referenceLocal: ref,
        );
        expect(UpcomingCalculator.withinDays(items, days).length, expectedCount);
      });
    }
  });
}
