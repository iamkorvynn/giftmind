import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/models/upcoming_occasion_item.dart';
import 'package:giftmind/widgets/occasion_tile.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('OccasionTile edge cases', () {
    testWidgets('renders Today! and anniversary icon for same-day anniversary', (tester) async {
      final item = UpcomingOccasionItem(
        occasion: const Occasion(
          id: 1,
          title: 'Wedding Anniversary',
          type: OccasionType.anniversary,
          dateMillis: 0,
          createdAtMillis: 0,
        ),
        nextOccurrenceLocal: DateTime(2026, 12, 3),
        daysUntil: 0,
      );

      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: OccasionTile(item: item))),
      );
      await tester.pump();

      expect(find.text('Wedding Anniversary'), findsOneWidget);
      expect(find.text('Today!'), findsOneWidget);
      expect(find.byIcon(Icons.favorite_outline), findsOneWidget);
    });

    testWidgets('renders custom occasion celebration icon and Tomorrow badge', (tester) async {
      final item = UpcomingOccasionItem(
        occasion: const Occasion(
          id: 2,
          title: 'Graduation',
          type: OccasionType.custom,
          dateMillis: 0,
          createdAtMillis: 0,
        ),
        nextOccurrenceLocal: DateTime(2026, 12, 4),
        daysUntil: 1,
      );

      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: OccasionTile(item: item))),
      );
      await tester.pump();

      expect(find.text('Graduation'), findsOneWidget);
      expect(find.text('Tomorrow'), findsOneWidget);
      expect(find.byIcon(Icons.celebration_outlined), findsOneWidget);
    });
  });
}
