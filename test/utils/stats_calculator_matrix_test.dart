import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/gift_idea.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:giftmind/utils/stats_calculator.dart';

void main() {
  group('StatsCalculator monthly and average matrix', () {
    for (var count = 1; count <= 6; count++) {
      test('aggregates $count given gifts in single month and ignores zero-price in average', () {
        final date = DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, count, 15));
        final gifts = [
          for (var i = 0; i < count; i++)
            GiftIdea(
              id: i,
              personId: 1,
              title: 'Priced $i',
              estimatedPrice: 20.0 * (i + 1),
              status: GiftStatus.given,
              givenAtMillis: date,
              createdAtMillis: date,
            ),
          GiftIdea(
            id: 99,
            personId: 1,
            title: 'Zero Price',
            estimatedPrice: 0.0,
            status: GiftStatus.given,
            givenAtMillis: date,
            createdAtMillis: date,
          ),
        ];

        final stats = StatsCalculator.calculate(
          people: const [],
          occasions: const [],
          gifts: gifts,
          referenceLocal: DateTime(2026, 12, 3),
        );

        expect(stats.totalGiftsGiven, count + 1);
        expect(stats.pricedGiftCount, count);
        final expectedAvg = 10.0 * (count + 1);
        expect(stats.averageGiftPrice, expectedAvg);
        expect(stats.giftsPerMonth.single.giftCount, count + 1);
      });
    }
  });
}
