import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/budget_summary.dart';
import 'package:giftmind/models/person.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:giftmind/widgets/person_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('PersonCard edge cases', () {
    final person = Person(
      id: 1,
      name: 'Liam Carter',
      birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1995, 5, 14)),
      relationship: 'Mentor',
      createdAtMillis: 0,
    );

    testWidgets('hides budget fraction when no planned budget is set', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PersonCard(
              person: person,
              budgetSummary: const BudgetSummary(
                planned: 0,
                spent: 0,
                ideaCount: 1,
                boughtCount: 0,
                givenCount: 0,
              ),
              currencySymbol: r'$',
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('1 gift'), findsOneWidget);
      expect(find.textContaining('Over by'), findsNothing);
    });

    testWidgets('displays spent/planned ratio when under budget and triggers delete', (tester) async {
      var deleted = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PersonCard(
              person: person,
              budgetSummary: const BudgetSummary(
                planned: 100,
                spent: 40,
                ideaCount: 0,
                boughtCount: 1,
                givenCount: 0,
              ),
              currencySymbol: r'$',
              onDelete: () => deleted = true,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text(r'$40.00 / $100.00'), findsOneWidget);
      await tester.tap(find.byTooltip('Delete person'));
      await tester.pump();
      expect(deleted, isTrue);
    });
  });
}
