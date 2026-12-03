import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/models/person.dart';
import 'package:giftmind/services/notification_client.dart';
import 'package:giftmind/services/reminder_service.dart';
import 'package:giftmind/utils/app_constants.dart';
import 'package:giftmind/utils/date_time_utils.dart';

void main() {
  group('ReminderService notification content formatting', () {
    final service = ReminderService(NoopNotificationClient());

    for (final leadDays in AppConstants.leadTimeOptionsDays) {
      test('formats birthday notification content for leadDays=$leadDays', () {
        final bday = DateTimeUtils.utcMillisFromLocalDate(DateTime(1996, 12, 20));
        final person = Person(
          id: 1,
          name: 'Aria',
          birthdayMillis: bday,
          relationship: 'Friend',
          createdAtMillis: 0,
        );
        final occ = Occasion(
          id: 2,
          personId: 1,
          title: 'Birthday',
          type: OccasionType.birthday,
          dateMillis: bday,
          isAutoBirthday: true,
          createdAtMillis: 0,
        );

        final content = service.buildNotificationContent(
          occasion: occ,
          person: person,
          leadDays: leadDays,
          nextOccurrenceLocal: DateTime(2026, 12, 20),
        );

        expect(content.title, "Aria's Birthday");
        expect(content.body, contains('turns 30'));
        expect(content.body, contains('Dec 20'));
      });
    }

    test('omits turning age when baby birthday age is 0', () {
      final bday = DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 12, 20));
      final person = Person(
        id: 1,
        name: 'Baby Leo',
        birthdayMillis: bday,
        relationship: 'Family',
        createdAtMillis: 0,
      );
      final occ = Occasion(
        id: 3,
        personId: 1,
        title: 'Birthday',
        type: OccasionType.birthday,
        dateMillis: bday,
        isAutoBirthday: true,
        createdAtMillis: 0,
      );

      final content = service.buildNotificationContent(
        occasion: occ,
        person: person,
        leadDays: 0,
        nextOccurrenceLocal: DateTime(2026, 12, 20),
      );
      expect(content.body, isNot(contains('turns 0')));
      expect(content.body, contains('today'));
    });

    test('formats standalone and person-linked custom occasions', () {
      const standalone = Occasion(
        id: 4,
        title: 'Holiday Swap',
        type: OccasionType.custom,
        dateMillis: 0,
        createdAtMillis: 0,
      );
      final c1 = service.buildNotificationContent(
        occasion: standalone,
        leadDays: 3,
        nextOccurrenceLocal: DateTime(2026, 12, 24),
      );
      expect(c1.title, 'Holiday Swap');
      expect(c1.body, contains('Dec 24'));

      const person = Person(
        id: 9,
        name: 'Elena',
        birthdayMillis: 0,
        relationship: 'Partner',
        createdAtMillis: 0,
      );
      final c2 = service.buildNotificationContent(
        occasion: standalone.copyWith(personId: 9, title: 'Anniversary'),
        person: person,
        leadDays: 0,
        nextOccurrenceLocal: DateTime(2026, 12, 24),
      );
      expect(c2.title, 'Elena: Anniversary');
      expect(c2.body, contains('today'));
    });
  });
}
