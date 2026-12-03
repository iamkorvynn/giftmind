/// Planned vs actual gift spending summary for a person or occasion.
class BudgetSummary {
  const BudgetSummary({
    required this.planned,
    required this.spent,
    required this.ideaCount,
    required this.boughtCount,
    required this.givenCount,
  });

  static const BudgetSummary empty = BudgetSummary(
    planned: 0.0,
    spent: 0.0,
    ideaCount: 0,
    boughtCount: 0,
    givenCount: 0,
  );

  final double planned;

  /// Sum of prices of gifts marked Bought or Given.
  final double spent;

  final int ideaCount;
  final int boughtCount;
  final int givenCount;

  /// Remaining budget; negative when over budget.
  double get remaining => planned - spent;

  /// Amount exceeded above [planned], or 0 when within budget or no budget set.
  double get overBy => isOverBudget ? spent - planned : 0.0;

  /// Whether a planned budget was configured (> 0).
  bool get hasBudget => planned > 0;

  /// Whether spent exceeds a configured positive budget.
  bool get isOverBudget => hasBudget && spent > planned;

  /// Clamped 0..1 ratio of spent / planned for progress bars.
  double get progressRatio {
    if (!hasBudget) return 0.0;
    final ratio = spent / planned;
    if (ratio < 0) return 0.0;
    if (ratio > 1) return 1.0;
    return ratio;
  }

  int get totalGifts => ideaCount + boughtCount + givenCount;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is BudgetSummary &&
            other.planned == planned &&
            other.spent == spent &&
            other.ideaCount == ideaCount &&
            other.boughtCount == boughtCount &&
            other.givenCount == givenCount;
  }

  @override
  int get hashCode =>
      Object.hash(planned, spent, ideaCount, boughtCount, givenCount);
}
