import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/budget_summary.dart';

void main() {
  group('BudgetSummary edge cases', () {
    test('handles exact 100% budget utilization without over-budget warning', () {
      const summary = BudgetSummary(
        planned: 100.0,
        spent: 100.0,
        ideaCount: 1,
        boughtCount: 1,
        givenCount: 1,
      );
      expect(summary.hasBudget, isTrue);
      expect(summary.isOverBudget, isFalse);
      expect(summary.remaining, 0.0);
      expect(summary.overBy, 0.0);
      expect(summary.progressRatio, 1.0);
    });

    test('handles fractional cents accurately', () {
      const summary = BudgetSummary(
        planned: 50.0,
        spent: 50.01,
        ideaCount: 0,
        boughtCount: 1,
        givenCount: 0,
      );
      expect(summary.isOverBudget, isTrue);
      expect(summary.overBy, closeTo(0.01, 0.0001));
    });

    test('empty constant has zeroed values', () {
      expect(BudgetSummary.empty.hasBudget, isFalse);
      expect(BudgetSummary.empty.totalGifts, 0);
      expect(BudgetSummary.empty.spent, 0.0);
    });

    test('equality and hashCode match identical summaries', () {
      const a = BudgetSummary(
        planned: 80,
        spent: 40,
        ideaCount: 2,
        boughtCount: 1,
        givenCount: 0,
      );
      const b = BudgetSummary(
        planned: 80,
        spent: 40,
        ideaCount: 2,
        boughtCount: 1,
        givenCount: 0,
      );
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });
  });
}
