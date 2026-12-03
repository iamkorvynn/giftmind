import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/gift_idea.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:giftmind/utils/stats_calculator.dart';

void main() {
  group('StatsCalculator edge cases', () {
    test('counts occasion at exactly 30 days away and excludes day 31', () {
      final ref = DateTime(2026, 12, 3);
      final day30 = DateTimeUtils.utcMillisFromLocalDate(DateTime(2027, 1, 2));
      final day31 = DateTimeUtils.utcMillisFromLocalDate(DateTime(2027, 1, 3));

      final stats = StatsCalculator.calculate(
        people: const [],
        occasions: [
          Occasion(
            id: 1,
            title: 'Day 30',
            type: OccasionType.custom,
            dateMillis: day30,
            createdAtMillis: 0,
          ),
          Occasion(
            id: 2,
            title: 'Day 31',
            type: OccasionType.custom,
            dateMillis: day31,
            createdAtMillis: 0,
          ),
        ],
        gifts: const [],
        referenceLocal: ref,
      );

      expect(stats.upcomingOccasions30Days, 1);
    });

    test('sorts monthly gift stats across multiple years newest first', () {
      final jan2027 = DateTimeUtils.utcMillisFromLocalDate(DateTime(2027, 1, 10));
      final dec2026 = DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 12, 5));
      final jan2026 = DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 1, 20));

      final stats = StatsCalculator.calculate(
        people: const [],
        occasions: const [],
        gifts: [
          GiftIdea(
            id: 1,
            personId: 1,
            title: 'G1',
            estimatedPrice: 10,
            status: GiftStatus.given,
            givenAtMillis: jan2026,
            createdAtMillis: 0,
          ),
          GiftIdea(
            id: 2,
            personId: 1,
            title: 'G2',
            estimatedPrice: 20,
            status: GiftStatus.given,
            givenAtMillis: jan2027,
            createdAtMillis: 0,
          ),
          GiftIdea(
            id: 3,
            personId: 1,
            title: 'G3',
            estimatedPrice: 30,
            status: GiftStatus.given,
            givenAtMillis: dec2026,
            createdAtMillis: 0,
          ),
        ],
        referenceLocal: DateTime(2027, 1, 15),
      );

      expect(stats.giftsPerMonth.map((m) => (m.year, m.month)).toList(), [
        (2027, 1),
        (2026, 12),
        (2026, 1),
      ]);
    });

    test('averageGiftPrice is 0 when all gifts have zero price', () {
      final stats = StatsCalculator.calculate(
        people: const [],
        occasions: const [],
        gifts: const [
          GiftIdea(
            id: 1,
            personId: 1,
            title: 'Hug',
            estimatedPrice: 0,
            status: GiftStatus.given,
            givenAtMillis: 1000,
            createdAtMillis: 1000,
          ),
        ],
      );
      expect(stats.totalGiftsGiven, 1);
      expect(stats.pricedGiftCount, 0);
      expect(stats.averageGiftPrice, 0.0);
    });
  });
}
