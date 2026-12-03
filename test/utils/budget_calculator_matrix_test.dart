import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/gift_idea.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/utils/budget_calculator.dart';

void main() {
  group('BudgetCalculator matrix', () {
    const scenarios = [
      (100.0, [20.0, 30.0], 50.0, false, 0.5),
      (100.0, [60.0, 40.0], 0.0, false, 1.0),
      (100.0, [60.0, 50.0], -10.0, true, 1.0),
      (0.0, [25.0], -25.0, false, 0.0),
      (200.0, <double>[], 200.0, false, 0.0),
    ];

    for (var i = 0; i < scenarios.length; i++) {
      final (planned, prices, expectedRemaining, expectedOver, expectedRatio) =
          scenarios[i];
      test('scenario #$i: planned=$planned, prices=$prices', () {
        final gifts = [
          for (var j = 0; j < prices.length; j++)
            GiftIdea(
              id: j,
              personId: 1,
              title: 'Gift $j',
              estimatedPrice: prices[j],
              status: j.isEven ? GiftStatus.bought : GiftStatus.given,
              givenAtMillis: 100,
              createdAtMillis: 0,
            ),
        ];
        final summary = BudgetCalculator.calculate(planned: planned, gifts: gifts);
        expect(summary.remaining, expectedRemaining);
        expect(summary.isOverBudget, expectedOver);
        expect(summary.progressRatio, expectedRatio);
      });
    }
  });
}
