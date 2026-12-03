import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/models/person.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:giftmind/utils/upcoming_calculator.dart';

void main() {
  group('UpcomingCalculator', () {
    final ref = DateTime(2026, 12, 3);
    final p1 = Person(
      id: 1,
      name: 'Liam',
      birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1996, 12, 8)),
      relationship: 'Friend',
      createdAtMillis: 0,
    );
    final p2 = Person(
      id: 2,
      name: 'Nora',
      birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1990, 12, 20)),
      relationship: 'Partner',
      createdAtMillis: 0,
    );

    final occasions = [
      Occasion(
        id: 1,
        personId: 2,
        title: 'Birthday',
        type: OccasionType.birthday,
        dateMillis: p2.birthdayMillis,
        isAutoBirthday: true,
        createdAtMillis: 0,
      ),
      Occasion(
        id: 2,
        personId: 1,
        title: 'Birthday',
        type: OccasionType.birthday,
        dateMillis: p1.birthdayMillis,
        isAutoBirthday: true,
        createdAtMillis: 0,
      ),
      Occasion(
        id: 3,
        title: 'Anniversary',
        type: OccasionType.anniversary,
        dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2021, 12, 5)),
        createdAtMillis: 0,
      ),
    ];

    test('sorts upcoming occasions by soonest and computes turningAge', () {
      final items = UpcomingCalculator.buildUpcoming(
        occasions: occasions,
        people: [p1, p2],
        referenceLocal: ref,
      );
      expect(items.length, 3);
      expect(items[0].occasion.title, 'Anniversary');
      expect(items[0].daysUntil, 2);
      expect(items[0].turningAge, isNull);

      expect(items[1].displayTitle, "Liam's Birthday");
      expect(items[1].daysUntil, 5);
      expect(items[1].turningAge, 30);

      expect(items[2].displayTitle, "Nora's Birthday");
      expect(items[2].daysUntil, 17);
      expect(items[2].turningAge, 36);
    });

    test('filters by OccasionType and withinDays window', () {
      final birthdays = UpcomingCalculator.buildUpcoming(
        occasions: occasions,
        people: [p1, p2],
        typeFilter: OccasionType.birthday,
        referenceLocal: ref,
      );
      expect(birthdays.length, 2);
      expect(UpcomingCalculator.withinDays(birthdays, 7).length, 1);
      expect(UpcomingCalculator.withinDays(birthdays, 30).length, 2);
    });
  });
}
