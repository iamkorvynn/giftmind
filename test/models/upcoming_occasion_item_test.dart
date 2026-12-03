import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/models/person.dart';
import 'package:giftmind/models/upcoming_occasion_item.dart';

void main() {
  group('UpcomingOccasionItem', () {
    final person = Person(
      id: 1,
      name: 'Samira',
      birthdayMillis: DateTime.utc(1998, 12, 10).millisecondsSinceEpoch,
      relationship: 'Sister',
      createdAtMillis: 1000,
    );

    final birthdayOccasion = Occasion(
      id: 10,
      personId: 1,
      title: 'Birthday',
      type: OccasionType.birthday,
      dateMillis: person.birthdayMillis,
      isAutoBirthday: true,
      createdAtMillis: 1000,
    );

    test('formats auto-birthday displayTitle using person name', () {
      final item = UpcomingOccasionItem(
        occasion: birthdayOccasion,
        person: person,
        nextOccurrenceLocal: DateTime(2026, 12, 10),
        daysUntil: 7,
        turningAge: 28,
      );
      expect(item.displayTitle, "Samira's Birthday");
      expect(item.countdownLabel, 'In 7 days');
      expect(item.isWithin7Days, isTrue);
      expect(item.isWithin30Days, isTrue);
    });

    test('countdownLabel formats today and tomorrow accurately', () {
      final todayItem = UpcomingOccasionItem(
        occasion: birthdayOccasion.copyWith(isAutoBirthday: false, title: 'Party'),
        nextOccurrenceLocal: DateTime(2026, 12, 3),
        daysUntil: 0,
      );
      final tomorrowItem = UpcomingOccasionItem(
        occasion: birthdayOccasion.copyWith(isAutoBirthday: false, title: 'Dinner'),
        nextOccurrenceLocal: DateTime(2026, 12, 4),
        daysUntil: 1,
      );
      expect(todayItem.displayTitle, 'Party');
      expect(todayItem.countdownLabel, 'Today!');
      expect(todayItem.isToday, isTrue);
      expect(tomorrowItem.countdownLabel, 'Tomorrow');
    });
  });
}
