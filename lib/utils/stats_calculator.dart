import '../models/gift_idea.dart';
import '../models/gift_stats.dart';
import '../models/gift_status.dart';
import '../models/occasion.dart';
import '../models/person.dart';
import 'app_constants.dart';
import 'date_time_utils.dart';

/// Pure calculation helper for aggregate GiftMind statistics.
class StatsCalculator {
  StatsCalculator._();

  /// Computes [GiftStats] dynamically from current people, occasions, and gifts.
  static GiftStats calculate({
    required List<Person> people,
    required List<Occasion> occasions,
    required List<GiftIdea> gifts,
    DateTime? referenceLocal,
  }) {
    final nowLocal = DateTimeUtils.dateOnlyLocal(referenceLocal ?? DateTime.now());

    var totalGiftsGiven = 0;
    var totalSpentGiven = 0.0;
    var totalCommittedSpent = 0.0;
    var pricedSum = 0.0;
    var pricedCount = 0;

    final monthlyTotals = <(int, int), _MonthAccum>{};

    for (final gift in gifts) {
      final price = gift.estimatedPrice < 0 ? 0.0 : gift.estimatedPrice;
      if (price > 0) {
        pricedSum += price;
        pricedCount++;
      }
      if (gift.status == GiftStatus.bought || gift.status == GiftStatus.given) {
        totalCommittedSpent += price;
      }
      if (gift.status == GiftStatus.given) {
        totalGiftsGiven++;
        totalSpentGiven += price;

        final givenMillis = gift.givenAtMillis ?? gift.createdAtMillis;
        final givenDate = DateTimeUtils.localDateFromUtcMillis(givenMillis);
        final key = (givenDate.year, givenDate.month);
        final accum = monthlyTotals.putIfAbsent(key, _MonthAccum.new);
        accum.count++;
        accum.spent += price;
      }
    }

    var upcomingCount = 0;
    for (final occasion in occasions) {
      final originalLocal = DateTimeUtils.localDateFromUtcMillis(occasion.dateMillis);
      final nextDate = DateTimeUtils.nextYearlyOccurrence(
        originalLocal,
        referenceLocal: nowLocal,
      );
      final days = DateTimeUtils.daysUntil(nextDate, referenceLocal: nowLocal);
      if (days >= 0 && days <= AppConstants.mediumUpcomingWindowDays) {
        upcomingCount++;
      }
    }

    final monthlyList = monthlyTotals.entries.map((entry) {
      return MonthlyGiftStat(
        year: entry.key.$1,
        month: entry.key.$2,
        giftCount: entry.value.count,
        totalSpent: entry.value.spent,
      );
    }).toList()
      ..sort((a, b) {
        final yearCmp = b.year.compareTo(a.year);
        if (yearCmp != 0) return yearCmp;
        return b.month.compareTo(a.month);
      });

    return GiftStats(
      totalGiftsGiven: totalGiftsGiven,
      totalSpentGiven: totalSpentGiven,
      totalCommittedSpent: totalCommittedSpent,
      totalPeopleTracked: people.length,
      upcomingOccasions30Days: upcomingCount,
      averageGiftPrice: pricedCount == 0 ? 0.0 : pricedSum / pricedCount,
      pricedGiftCount: pricedCount,
      giftsPerMonth: monthlyList,
    );
  }
}

class _MonthAccum {
  int count = 0;
  double spent = 0.0;
}
