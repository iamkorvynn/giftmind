import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/widgets/status_badge.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('StatusBadge edge cases', () {
    const iconCases = [
      (GiftStatus.idea, Icons.lightbulb_outline_rounded, 'Idea'),
      (GiftStatus.bought, Icons.shopping_bag_outlined, 'Bought'),
      (GiftStatus.given, Icons.card_giftcard_outlined, 'Given'),
    ];

    for (final (status, icon, label) in iconCases) {
      testWidgets('renders $label badge with expected Material Rounded icon', (tester) async {
        await tester.pumpWidget(
          MaterialApp(home: Scaffold(body: StatusBadge(status: status))),
        );
        await tester.pumpAndSettle();
        expect(find.text(label), findsOneWidget);
        expect(find.byIcon(icon), findsOneWidget);
      });
    }

    testWidgets('GiftStatusJourneyTracker displays all 3 steps and triggers selection', (tester) async {
      GiftStatus? selected;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GiftStatusJourneyTracker(
              currentStatus: GiftStatus.idea,
              onSelectStatus: (st) => selected = st,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Idea'), findsOneWidget);
      expect(find.text('Bought'), findsOneWidget);
      expect(find.text('Given'), findsOneWidget);

      await tester.tap(find.text('Bought'));
      await tester.pumpAndSettle();
      expect(selected, GiftStatus.bought);

      await tester.tap(find.text('Given'));
      await tester.pumpAndSettle();
      expect(selected, GiftStatus.given);
    });
  });
}
