import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/gift_idea.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/models/person.dart';
import 'package:giftmind/utils/budget_calculator.dart';

void main() {
  group('BudgetCalculator edge cases', () {
    const person = Person(
      id: 1,
      name: 'Sam',
      birthdayMillis: 0,
      relationship: 'Friend',
      plannedBudget: 120.0,
      createdAtMillis: 0,
    );

    const occ1 = Occasion(
      id: 10,
      personId: 1,
      title: 'Birthday',
      type: OccasionType.birthday,
      dateMillis: 0,
      plannedBudget: 50.0,
      createdAtMillis: 0,
    );

    const occ2 = Occasion(
      id: 11,
      personId: 1,
      title: 'Graduation',
      type: OccasionType.custom,
      dateMillis: 0,
      plannedBudget: 70.0,
      createdAtMillis: 0,
    );

    test('negative planned budget clamps to zero', () {
      final summary = BudgetCalculator.calculate(
        planned: -50,
        gifts: const [
          GiftIdea(
            personId: 1,
            title: 'Book',
            estimatedPrice: 20,
            status: GiftStatus.bought,
            createdAtMillis: 0,
          ),
        ],
      );
      expect(summary.planned, 0.0);
      expect(summary.hasBudget, isFalse);
      expect(summary.isOverBudget, isFalse);
      expect(summary.spent, 20.0);
    });

    test('ideas alone never add to spent regardless of price', () {
      final summary = BudgetCalculator.calculate(
        planned: 100,
        gifts: const [
          GiftIdea(
            personId: 1,
            title: 'Laptop',
            estimatedPrice: 999,
            status: GiftStatus.idea,
            createdAtMillis: 0,
          ),
        ],
      );
      expect(summary.spent, 0.0);
      expect(summary.remaining, 100.0);
      expect(summary.ideaCount, 1);
    });

    test('separates occasion budgets cleanly from person budget', () {
      const gifts = [
        GiftIdea(
          id: 1,
          personId: 1,
          occasionId: 10,
          title: 'Cake',
          estimatedPrice: 30,
          status: GiftStatus.given,
          givenAtMillis: 1,
          createdAtMillis: 0,
        ),
        GiftIdea(
          id: 2,
          personId: 1,
          occasionId: 11,
          title: 'Pen',
          estimatedPrice: 80,
          status: GiftStatus.bought,
          createdAtMillis: 0,
        ),
        GiftIdea(
          id: 3,
          personId: 1,
          title: 'General Gift',
          estimatedPrice: 15,
          status: GiftStatus.bought,
          createdAtMillis: 0,
        ),
      ];

      final b1 = BudgetCalculator.forOccasion(occ1, gifts);
      expect(b1.spent, 30);
      expect(b1.isOverBudget, isFalse);

      final b2 = BudgetCalculator.forOccasion(occ2, gifts);
      expect(b2.spent, 80);
      expect(b2.isOverBudget, isTrue);
      expect(b2.overBy, 10);

      final pSummary = BudgetCalculator.forPerson(person, gifts);
      expect(pSummary.spent, 125);
      expect(pSummary.isOverBudget, isTrue);
      expect(pSummary.overBy, 5);
    });

    test('handles zero-price bought/given gifts cleanly', () {
      final summary = BudgetCalculator.calculate(
        planned: 25,
        gifts: const [
          GiftIdea(
            personId: 1,
            title: 'DIY',
            estimatedPrice: 0,
            status: GiftStatus.given,
            givenAtMillis: 1,
            createdAtMillis: 0,
          ),
        ],
      );
      expect(summary.spent, 0);
      expect(summary.givenCount, 1);
      expect(summary.remaining, 25);
    });
  });
}
