import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/models/person.dart';
import 'package:giftmind/models/upcoming_occasion_item.dart';
import 'package:giftmind/widgets/who_is_next_banner.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('WhoIsNextBanner edge cases', () {
    testWidgets('triggers onTap when non-null item is tapped', (tester) async {
      var tapped = false;
      final item = UpcomingOccasionItem(
        occasion: const Occasion(
          id: 1,
          title: 'Anniversary',
          type: OccasionType.anniversary,
          dateMillis: 0,
          createdAtMillis: 0,
        ),
        nextOccurrenceLocal: DateTime(2026, 12, 3),
        daysUntil: 0,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WhoIsNextBanner(
              nextItem: item,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Today!'), findsOneWidget);
      await tester.tap(find.text('Anniversary'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('omits Turning text when turningAge is zero', (tester) async {
      final item = UpcomingOccasionItem(
        occasion: const Occasion(
          id: 2,
          personId: 1,
          title: 'Birthday',
          type: OccasionType.birthday,
          dateMillis: 0,
          isAutoBirthday: true,
          createdAtMillis: 0,
        ),
        person: const Person(
          id: 1,
          name: 'Leo',
          birthdayMillis: 0,
          relationship: 'Family',
          createdAtMillis: 0,
        ),
        nextOccurrenceLocal: DateTime(2026, 12, 5),
        daysUntil: 2,
        turningAge: 0,
      );

      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: WhoIsNextBanner(nextItem: item))),
      );
      await tester.pump();

      expect(find.text("Leo's Birthday"), findsOneWidget);
      expect(find.textContaining('Turning'), findsNothing);
    });
  });
}
