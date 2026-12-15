import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/gift_idea.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/widgets/gift_idea_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('GiftIdeaCard edge cases', () {
    testWidgets('renders personName, occasionTitle, notes, and delete callback', (tester) async {
      var tapped = false;
      var deleted = false;
      const gift = GiftIdea(
        id: 1,
        personId: 1,
        title: 'Vintage Vinyl',
        estimatedPrice: 45,
        status: GiftStatus.bought,
        notes: 'Limited edition pressing',
        createdAtMillis: 0,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GiftIdeaCard(
              gift: gift,
              currencySymbol: '€',
              personName: 'Maya',
              occasionTitle: 'Birthday',
              onTap: () => tapped = true,
              onAdvanceStatus: () {},
              onDelete: () => deleted = true,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Maya • Birthday'), findsOneWidget);
      expect(find.text('€45.00'), findsOneWidget);
      expect(find.text('Limited edition pressing'), findsOneWidget);
      expect(find.text('Idea'), findsOneWidget);
      expect(find.text('Bought'), findsOneWidget);
      expect(find.text('Given'), findsOneWidget);

      await tester.tap(find.text('Vintage Vinyl'));
      await tester.tap(find.byTooltip('Delete gift idea'));
      await tester.pump();
      expect(tapped, isTrue);
      expect(deleted, isTrue);
    });
  });
}
