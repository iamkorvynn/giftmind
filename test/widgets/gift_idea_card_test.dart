import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/gift_idea.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:giftmind/widgets/gift_idea_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('GiftIdeaCard displays Mark Bought for idea and triggers callback', (tester) async {
    var advanced = false;
    final gift = GiftIdea(
      id: 1,
      personId: 1,
      title: 'Ceramic Pour Over',
      estimatedPrice: 42.0,
      storeOrLink: 'Blue Bottle',
      status: GiftStatus.idea,
      createdAtMillis: 0,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GiftIdeaCard(
            gift: gift,
            currencySymbol: r'$',
            onAdvanceStatus: () => advanced = true,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Ceramic Pour Over'), findsOneWidget);
    expect(find.text(r'$42.00'), findsOneWidget);
    expect(find.text('Blue Bottle'), findsOneWidget);
    await tester.tap(find.text('Mark Bought'));
    await tester.pump();
    expect(advanced, isTrue);
  });

  testWidgets('GiftIdeaCard shows given date when status is Given', (tester) async {
    final gift = GiftIdea(
      id: 2,
      personId: 1,
      title: 'Sketchbook',
      estimatedPrice: 0.0,
      status: GiftStatus.given,
      givenAtMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 12, 3)),
      createdAtMillis: 0,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GiftIdeaCard(
            gift: gift,
            currencySymbol: r'$',
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('No price'), findsOneWidget);
    expect(find.textContaining('Given '), findsOneWidget);
    expect(find.text('Mark Bought'), findsNothing);
    expect(find.text('Mark Given'), findsNothing);
  });
}
