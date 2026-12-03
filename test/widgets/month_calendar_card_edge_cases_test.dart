import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/models/upcoming_occasion_item.dart';
import 'package:giftmind/widgets/month_calendar_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('MonthCalendarCard edge cases', () {
    testWidgets('shows 28 days in Feb 2026 and 29 days in leap Feb 2028', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MonthCalendarCard(
              focusedMonth: DateTime(2026, 2),
              selectedDate: null,
              occasions: const [],
              onPreviousMonth: () {},
              onNextMonth: () {},
              onSelectDate: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Feb 2026'), findsOneWidget);
      expect(find.text('28'), findsOneWidget);
      expect(find.text('29'), findsNothing);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MonthCalendarCard(
              focusedMonth: DateTime(2028, 2),
              selectedDate: null,
              occasions: const [],
              onPreviousMonth: () {},
              onNextMonth: () {},
              onSelectDate: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Feb 2028'), findsOneWidget);
      expect(find.text('29'), findsOneWidget);
    });

    testWidgets('triggers previous and next month navigation callbacks', (tester) async {
      var prev = 0;
      var next = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MonthCalendarCard(
              focusedMonth: DateTime(2026, 12),
              selectedDate: null,
              occasions: [
                UpcomingOccasionItem(
                  occasion: const Occasion(
                    id: 1,
                    title: 'Party',
                    type: OccasionType.custom,
                    dateMillis: 0,
                    createdAtMillis: 0,
                  ),
                  nextOccurrenceLocal: DateTime(2026, 12, 20),
                  daysUntil: 17,
                ),
              ],
              onPreviousMonth: () => prev++,
              onNextMonth: () => next++,
              onSelectDate: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byTooltip('Previous month'));
      await tester.tap(find.byTooltip('Next month'));
      await tester.pump();
      expect(prev, 1);
      expect(next, 1);
    });
  });
}
