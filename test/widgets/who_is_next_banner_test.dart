import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/models/person.dart';
import 'package:giftmind/models/upcoming_occasion_item.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:giftmind/widgets/who_is_next_banner.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('WhoIsNextBanner renders empty prompt when nextItem is null', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: WhoIsNextBanner(nextItem: null),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Ready to plan thoughtful gifts'), findsOneWidget);
  });

  testWidgets('WhoIsNextBanner renders next person birthday and countdown', (tester) async {
    final person = Person(
      id: 1,
      name: 'Liam',
      birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1996, 12, 5)),
      relationship: 'Friend',
      createdAtMillis: 0,
    );
    final item = UpcomingOccasionItem(
      occasion: Occasion(
        id: 1,
        personId: 1,
        title: 'Birthday',
        type: OccasionType.birthday,
        dateMillis: person.birthdayMillis,
        isAutoBirthday: true,
        createdAtMillis: 0,
      ),
      person: person,
      nextOccurrenceLocal: DateTime(2026, 12, 5),
      daysUntil: 2,
      turningAge: 30,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WhoIsNextBanner(nextItem: item),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('WHO IS NEXT'), findsOneWidget);
    expect(find.text("Liam's Birthday"), findsOneWidget);
    expect(find.text('In 2 days'), findsOneWidget);
    expect(find.textContaining('Turning 30'), findsOneWidget);
  });
}
