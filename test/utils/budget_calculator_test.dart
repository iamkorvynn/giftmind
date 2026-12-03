import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/gift_idea.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/models/person.dart';
import 'package:giftmind/utils/budget_calculator.dart';

void main() {
  group('BudgetCalculator', () {
    final person = Person(
      id: 1,
      name: 'Elena',
      birthdayMillis: 0,
      relationship: 'Friend',
      plannedBudget: 100.0,
      createdAtMillis: 0,
    );

    final occasion = Occasion(
      id: 10,
      personId: 1,
      title: 'Birthday',
      type: OccasionType.birthday,
      dateMillis: 0,
      plannedBudget: 60.0,
      createdAtMillis: 0,
    );

    final gifts = [
      const GiftIdea(
        id: 1,
        personId: 1,
        occasionId: 10,
        title: 'Scarf',
        estimatedPrice: 40.0,
        status: GiftStatus.bought,
        createdAtMillis: 0,
      ),
      const GiftIdea(
        id: 2,
        personId: 1,
        occasionId: 10,
        title: 'Candle',
        estimatedPrice: 30.0,
        status: GiftStatus.given,
        givenAtMillis: 100,
        createdAtMillis: 0,
      ),
      const GiftIdea(
        id: 3,
        personId: 1,
        occasionId: 10,
        title: 'Unbought Idea',
        estimatedPrice: 90.0,
        status: GiftStatus.idea,
        createdAtMillis: 0,
      ),
      const GiftIdea(
        id: 4,
        personId: 2,
        title: 'Other Person Gift',
        estimatedPrice: 500.0,
        status: GiftStatus.given,
        givenAtMillis: 100,
        createdAtMillis: 0,
      ),
    ];

    test('forPerson sums only Bought and Given gifts belonging to that person', () {
      final summary = BudgetCalculator.forPerson(person, gifts);
      expect(summary.planned, 100.0);
      expect(summary.spent, 70.0);
      expect(summary.remaining, 30.0);
      expect(summary.isOverBudget, isFalse);
      expect(summary.ideaCount, 1);
      expect(summary.boughtCount, 1);
      expect(summary.givenCount, 1);
    });

    test('forOccasion flags over-budget when linked Bought/Given exceed budget', () {
      final summary = BudgetCalculator.forOccasion(occasion, gifts);
      expect(summary.planned, 60.0);
      expect(summary.spent, 70.0);
      expect(summary.isOverBudget, isTrue);
      expect(summary.overBy, 10.0);
    });
  });
}
