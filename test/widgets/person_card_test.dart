import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/budget_summary.dart';
import 'package:giftmind/models/person.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:giftmind/widgets/person_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('PersonCard renders name, initials, relationship, and budget warning', (tester) async {
    final person = Person(
      id: 1,
      name: 'Clara Oswald',
      birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1995, 5, 14)),
      relationship: 'Friend',
      plannedBudget: 50,
      createdAtMillis: 0,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PersonCard(
            person: person,
            budgetSummary: const BudgetSummary(
              planned: 50,
              spent: 70,
              ideaCount: 0,
              boughtCount: 1,
              givenCount: 1,
            ),
            currencySymbol: r'$',
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Clara Oswald'), findsOneWidget);
    expect(find.text('CO'), findsOneWidget);
    expect(find.text('Friend'), findsOneWidget);
    expect(find.text('2 gifts'), findsOneWidget);
    expect(find.text(r'Over by $20.00'), findsOneWidget);
  });
}
