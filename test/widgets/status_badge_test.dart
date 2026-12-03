import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/widgets/status_badge.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('StatusBadge renders Idea, Bought, and Given labels', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              StatusBadge(status: GiftStatus.idea),
              StatusBadge(status: GiftStatus.bought),
              StatusBadge(status: GiftStatus.given),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Idea'), findsOneWidget);
    expect(find.text('Bought'), findsOneWidget);
    expect(find.text('Given'), findsOneWidget);
  });
}
