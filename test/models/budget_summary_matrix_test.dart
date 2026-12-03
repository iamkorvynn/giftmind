import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/budget_summary.dart';

void main() {
  group('BudgetSummary progressRatio matrix', () {
    const cases = [
      (0.0, 50.0, 0.0, false),
      (100.0, 0.0, 0.0, false),
      (100.0, 25.0, 0.25, false),
      (100.0, 50.0, 0.5, false),
      (100.0, 100.0, 1.0, false),
      (100.0, 150.0, 1.0, true),
    ];

    for (final (planned, spent, expectedRatio, expectedOver) in cases) {
      test('planned=$planned, spent=$spent -> ratio=$expectedRatio, over=$expectedOver', () {
        final summary = BudgetSummary(
          planned: planned,
          spent: spent,
          ideaCount: 0,
          boughtCount: 1,
          givenCount: 0,
        );
        expect(summary.progressRatio, expectedRatio);
        expect(summary.isOverBudget, expectedOver);
      });
    }
  });
}
