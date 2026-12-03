import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/budget_summary.dart';

void main() {
  group('BudgetSummary', () {
    test('calculates remaining, overBy, and progressRatio within budget', () {
      const summary = BudgetSummary(
        planned: 200,
        spent: 75,
        ideaCount: 2,
        boughtCount: 1,
        givenCount: 1,
      );
      expect(summary.hasBudget, isTrue);
      expect(summary.isOverBudget, isFalse);
      expect(summary.remaining, 125);
      expect(summary.overBy, 0);
      expect(summary.progressRatio, 0.375);
      expect(summary.totalGifts, 4);
    });

    test('flags over-budget when spent exceeds positive planned budget', () {
      const summary = BudgetSummary(
        planned: 100,
        spent: 135,
        ideaCount: 0,
        boughtCount: 1,
        givenCount: 2,
      );
      expect(summary.isOverBudget, isTrue);
      expect(summary.remaining, -35);
      expect(summary.overBy, 35);
      expect(summary.progressRatio, 1.0);
    });

    test('does not flag over-budget when no budget is configured', () {
      const summary = BudgetSummary(
        planned: 0,
        spent: 50,
        ideaCount: 0,
        boughtCount: 1,
        givenCount: 0,
      );
      expect(summary.hasBudget, isFalse);
      expect(summary.isOverBudget, isFalse);
      expect(summary.overBy, 0);
      expect(summary.progressRatio, 0);
    });
  });
}
