import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/widgets/status_badge.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('StatusBadge edge cases', () {
    const iconCases = [
      (GiftStatus.idea, Icons.lightbulb_outline, 'Idea'),
      (GiftStatus.bought, Icons.shopping_bag_outlined, 'Bought'),
      (GiftStatus.given, Icons.card_giftcard, 'Given'),
    ];

    for (final (status, icon, label) in iconCases) {
      testWidgets('renders $label badge with expected icon', (tester) async {
        await tester.pumpWidget(
          MaterialApp(home: Scaffold(body: StatusBadge(status: status))),
        );
        await tester.pump();
        expect(find.text(label), findsOneWidget);
        expect(find.byIcon(icon), findsOneWidget);
      });
    }
  });
}
