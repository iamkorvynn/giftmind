import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/models/person.dart';
import 'package:giftmind/models/upcoming_occasion_item.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:giftmind/widgets/occasion_tile.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('OccasionTile renders title, countdown, and turning age', (tester) async {
    final person = Person(
      id: 1,
      name: 'Nora',
      birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1996, 12, 10)),
      relationship: 'Partner',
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
      nextOccurrenceLocal: DateTime(2026, 12, 10),
      daysUntil: 7,
      turningAge: 30,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OccasionTile(item: item),
        ),
      ),
    );
    await tester.pump();

    expect(find.text("Nora's Birthday"), findsOneWidget);
    expect(find.textContaining('Turning 30'), findsOneWidget);
    expect(find.text('In 7 days'), findsOneWidget);
  });
}
