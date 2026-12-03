import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/budget_summary.dart';
import 'package:giftmind/widgets/budget_progress_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('BudgetProgressCard shows remaining when under budget', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BudgetProgressCard(
            title: 'Person Budget',
            summary: BudgetSummary(
              planned: 100,
              spent: 40,
              ideaCount: 1,
              boughtCount: 1,
              givenCount: 0,
            ),
            currencySymbol: r'$',
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text(r'Spent: $40.00'), findsOneWidget);
    expect(find.text(r'Planned: $100.00'), findsOneWidget);
    expect(find.text(r'Remaining: $60.00'), findsOneWidget);
  });

  testWidgets('BudgetProgressCard shows over-budget warning when exceeded', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BudgetProgressCard(
            title: 'Birthday Budget',
            summary: BudgetSummary(
              planned: 50,
              spent: 75,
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

    expect(find.text(r'Over budget by $25.00'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
  });
}
