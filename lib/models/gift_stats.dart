/// Aggregated gift-giving statistics for a single calendar month.
class MonthlyGiftStat {
  const MonthlyGiftStat({
    required this.year,
    required this.month,
    required this.giftCount,
    required this.totalSpent,
  });

  final int year;
  final int month;
  final int giftCount;
  final double totalSpent;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is MonthlyGiftStat &&
            other.year == year &&
            other.month == month &&
            other.giftCount == giftCount &&
            other.totalSpent == totalSpent;
  }

  @override
  int get hashCode => Object.hash(year, month, giftCount, totalSpent);
}

/// Overall statistics computed dynamically from local SQLite records.
class GiftStats {
  const GiftStats({
    required this.totalGiftsGiven,
    required this.totalSpentGiven,
    required this.totalCommittedSpent,
    required this.totalPeopleTracked,
    required this.upcomingOccasions30Days,
    required this.averageGiftPrice,
    required this.pricedGiftCount,
    required this.giftsPerMonth,
  });

  static const GiftStats empty = GiftStats(
    totalGiftsGiven: 0,
    totalSpentGiven: 0.0,
    totalCommittedSpent: 0.0,
    totalPeopleTracked: 0,
    upcomingOccasions30Days: 0,
    averageGiftPrice: 0.0,
    pricedGiftCount: 0,
    giftsPerMonth: [],
  );

  final int totalGiftsGiven;
  final double totalSpentGiven;
  final double totalCommittedSpent;
  final int totalPeopleTracked;
  final int upcomingOccasions30Days;
  final double averageGiftPrice;
  final int pricedGiftCount;
  final List<MonthlyGiftStat> giftsPerMonth;
}
