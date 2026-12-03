import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/models/upcoming_occasion_item.dart';
import 'package:giftmind/widgets/month_calendar_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('MonthCalendarCard renders month header and triggers date selection', (tester) async {
    DateTime? selected;
    final item = UpcomingOccasionItem(
      occasion: const Occasion(
        id: 1,
        title: 'Holiday Party',
        type: OccasionType.custom,
        dateMillis: 0,
        createdAtMillis: 0,
      ),
      nextOccurrenceLocal: DateTime(2026, 12, 15),
      daysUntil: 12,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MonthCalendarCard(
            focusedMonth: DateTime(2026, 12),
            selectedDate: DateTime(2026, 12, 3),
            occasions: [item],
            onPreviousMonth: () {},
            onNextMonth: () {},
            onSelectDate: (d) => selected = d,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Dec 2026'), findsOneWidget);
    await tester.tap(find.text('15'));
    await tester.pump();
    expect(selected, DateTime(2026, 12, 15));
  });
}
