import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/gift_idea.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/models/person.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:giftmind/utils/stats_calculator.dart';

void main() {
  group('StatsCalculator', () {
    test('returns empty stats when no records exist', () {
      final stats = StatsCalculator.calculate(
        people: const [],
        occasions: const [],
        gifts: const [],
        referenceLocal: DateTime(2026, 12, 3),
      );
      expect(stats.totalGiftsGiven, 0);
      expect(stats.totalSpentGiven, 0.0);
      expect(stats.totalPeopleTracked, 0);
      expect(stats.upcomingOccasions30Days, 0);
      expect(stats.averageGiftPrice, 0.0);
      expect(stats.giftsPerMonth, isEmpty);
    });

    test('excludes zero-price gifts from average and counts only Given for spent/monthly', () {
      final dec3 = DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 12, 3));
      final nov15 = DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 11, 15));
      final dec10 = DateTimeUtils.utcMillisFromLocalDate(DateTime(1995, 12, 10));
      final feb10 = DateTimeUtils.utcMillisFromLocalDate(DateTime(1995, 2, 10));

      final people = [
        Person(
          id: 1,
          name: 'Alex',
          birthdayMillis: dec10,
          relationship: 'Friend',
          createdAtMillis: dec3,
        ),
        Person(
          id: 2,
          name: 'Bea',
          birthdayMillis: feb10,
          relationship: 'Family',
          createdAtMillis: dec3,
        ),
      ];

      final occasions = [
        Occasion(
          id: 1,
          personId: 1,
          title: 'Birthday',
          type: OccasionType.birthday,
          dateMillis: dec10,
          isAutoBirthday: true,
          createdAtMillis: dec3,
        ),
        Occasion(
          id: 2,
          personId: 2,
          title: 'Birthday',
          type: OccasionType.birthday,
          dateMillis: feb10,
          isAutoBirthday: true,
          createdAtMillis: dec3,
        ),
      ];

      final gifts = [
        GiftIdea(
          id: 1,
          personId: 1,
          title: 'Book',
          estimatedPrice: 20.0,
          status: GiftStatus.given,
          givenAtMillis: dec3,
          createdAtMillis: dec3,
        ),
        GiftIdea(
          id: 2,
          personId: 1,
          title: 'Card (free)',
          estimatedPrice: 0.0,
          status: GiftStatus.given,
          givenAtMillis: nov15,
          createdAtMillis: nov15,
        ),
        GiftIdea(
          id: 3,
          personId: 2,
          title: 'Headphones',
          estimatedPrice: 80.0,
          status: GiftStatus.bought,
          createdAtMillis: dec3,
        ),
        GiftIdea(
          id: 4,
          personId: 2,
          title: 'Zero Price Idea',
          estimatedPrice: 0.0,
          status: GiftStatus.idea,
          createdAtMillis: dec3,
        ),
      ];

      final stats = StatsCalculator.calculate(
        people: people,
        occasions: occasions,
        gifts: gifts,
        referenceLocal: DateTime(2026, 12, 3),
      );

      expect(stats.totalGiftsGiven, 2);
      expect(stats.totalSpentGiven, 20.0);
      expect(stats.totalCommittedSpent, 100.0);
      expect(stats.totalPeopleTracked, 2);
      expect(stats.upcomingOccasions30Days, 1);
      // Priced gifts: Book ($20) + Headphones ($80) -> avg $50
      expect(stats.pricedGiftCount, 2);
      expect(stats.averageGiftPrice, 50.0);
      // Monthly sorted newest first: Dec 2026 then Nov 2026
      expect(stats.giftsPerMonth.length, 2);
      expect(stats.giftsPerMonth[0].year, 2026);
      expect(stats.giftsPerMonth[0].month, 12);
      expect(stats.giftsPerMonth[0].giftCount, 1);
      expect(stats.giftsPerMonth[0].totalSpent, 20.0);
      expect(stats.giftsPerMonth[1].month, 11);
      expect(stats.giftsPerMonth[1].giftCount, 1);
      expect(stats.giftsPerMonth[1].totalSpent, 0.0);
    });
  });
}
