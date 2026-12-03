import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/gift_stats.dart';

void main() {
  group('GiftStats', () {
    test('empty has zeroed counts and empty monthly list', () {
      expect(GiftStats.empty.totalGiftsGiven, 0);
      expect(GiftStats.empty.totalSpentGiven, 0.0);
      expect(GiftStats.empty.totalCommittedSpent, 0.0);
      expect(GiftStats.empty.totalPeopleTracked, 0);
      expect(GiftStats.empty.upcomingOccasions30Days, 0);
      expect(GiftStats.empty.averageGiftPrice, 0.0);
      expect(GiftStats.empty.giftsPerMonth, isEmpty);
    });

    test('MonthlyGiftStat equality compares all fields', () {
      const a = MonthlyGiftStat(year: 2026, month: 12, giftCount: 2, totalSpent: 80);
      const b = MonthlyGiftStat(year: 2026, month: 12, giftCount: 2, totalSpent: 80);
      const c = MonthlyGiftStat(year: 2026, month: 11, giftCount: 2, totalSpent: 80);
      expect(a, equals(b));
      expect(a, isNot(equals(c)));
    });
  });
}
