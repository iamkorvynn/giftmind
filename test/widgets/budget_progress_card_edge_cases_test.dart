import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/budget_summary.dart';
import 'package:giftmind/utils/app_constants.dart';
import 'package:giftmind/widgets/budget_progress_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('BudgetProgressCard edge cases', () {
    testWidgets('shows No budget set and Set budget button when planned is 0', (tester) async {
      var editTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BudgetProgressCard(
              title: 'Gift Budget',
              summary: BudgetSummary.empty,
              currencySymbol: r'$',
              onEditBudget: () => editTapped = true,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('No budget set'), findsOneWidget);
      expect(find.text('Set budget'), findsOneWidget);
      await tester.tap(find.text('Set budget'));
      await tester.pump();
      expect(editTapped, isTrue);
    });

    testWidgets('shows Remaining 0.00 without warning when exactly at budget', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: BudgetProgressCard(
              title: 'Birthday Budget',
              summary: BudgetSummary(
                planned: 100,
                spent: 100,
                ideaCount: 0,
                boughtCount: 1,
                givenCount: 0,
              ),
              currencySymbol: r'$',
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text(r'Remaining: $0.00'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
    });

    for (final symbol in AppConstants.supportedCurrencies) {
      testWidgets('formats amounts with $symbol', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: BudgetProgressCard(
                title: 'Budget',
                summary: const BudgetSummary(
                  planned: 80,
                  spent: 30,
                  ideaCount: 0,
                  boughtCount: 1,
                  givenCount: 0,
                ),
                currencySymbol: symbol,
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.text('Spent: ${symbol}30.00'), findsOneWidget);
        expect(find.text('Planned: ${symbol}80.00'), findsOneWidget);
      });
    }
  });
}
