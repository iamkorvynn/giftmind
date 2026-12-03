import '../models/budget_summary.dart';
import '../models/gift_idea.dart';
import '../models/gift_status.dart';
import '../models/occasion.dart';
import '../models/person.dart';

/// Pure calculation helpers for person and occasion gift budgets.
class BudgetCalculator {
  BudgetCalculator._();

  /// Computes a [BudgetSummary] for an arbitrary [planned] budget and [gifts].
  static BudgetSummary calculate({
    required double planned,
    required List<GiftIdea> gifts,
  }) {
    final safePlanned = planned < 0 ? 0.0 : planned;
    var spent = 0.0;
    var ideaCount = 0;
    var boughtCount = 0;
    var givenCount = 0;

    for (final gift in gifts) {
      final price = gift.estimatedPrice < 0 ? 0.0 : gift.estimatedPrice;
      switch (gift.status) {
        case GiftStatus.idea:
          ideaCount++;
        case GiftStatus.bought:
          boughtCount++;
          spent += price;
        case GiftStatus.given:
          givenCount++;
          spent += price;
      }
    }

    return BudgetSummary(
      planned: safePlanned,
      spent: spent,
      ideaCount: ideaCount,
      boughtCount: boughtCount,
      givenCount: givenCount,
    );
  }

  /// Computes the budget summary for a [person] across all of their gifts.
  static BudgetSummary forPerson(Person person, List<GiftIdea> allGifts) {
    final personGifts = allGifts.where((g) => g.personId == person.id).toList();
    return calculate(planned: person.plannedBudget, gifts: personGifts);
  }

  /// Computes the budget summary for an [occasion] across gifts linked to it.
  static BudgetSummary forOccasion(
    Occasion occasion,
    List<GiftIdea> allGifts,
  ) {
    final occasionGifts = allGifts.where((g) => g.occasionId == occasion.id).toList();
    return calculate(planned: occasion.plannedBudget, gifts: occasionGifts);
  }
}
