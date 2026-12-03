import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/app_settings.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/models/person.dart';
import 'package:giftmind/services/reminder_service.dart';
import 'package:giftmind/utils/app_constants.dart';
import 'package:giftmind/utils/date_time_utils.dart';

import 'reminder_service_test.dart';

void main() {
  group('ReminderService edge cases', () {
    late FakeNotificationClient client;
    late ReminderService service;

    setUp(() {
      client = FakeNotificationClient();
      service = ReminderService(client);
    });

    for (final leadDays in AppConstants.leadTimeOptionsDays) {
      test('schedules reminder $leadDays days before Dec 25 birthday', () async {
        final person = Person(
          id: 1,
          name: 'Liam',
          birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1996, 12, 25)),
          relationship: 'Friend',
          createdAtMillis: 0,
        );
        final occ = Occasion(
          id: 10,
          personId: 1,
          title: 'Birthday',
          type: OccasionType.birthday,
          dateMillis: person.birthdayMillis,
          isAutoBirthday: true,
          createdAtMillis: 0,
        );

        await service.syncReminders(
          settings: AppSettings(remindersEnabled: true, reminderLeadDays: leadDays),
          occasions: [occ],
          people: [person],
          nowOverride: DateTime(2026, 12, 3, 8, 0),
        );

        expect(client.scheduled.length, 1);
        final expectedDay = 25 - leadDays;
        expect(client.scheduled.first.scheduledDate.day, expectedDay);
        expect(client.scheduled.first.scheduledDate.hour, 9);
      });
    }

    test('rolls over to next year when today is occasion day after 09:00', () async {
      final occ = Occasion(
        id: 22,
        title: 'Annual Party',
        type: OccasionType.custom,
        dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2025, 12, 3)),
        createdAtMillis: 0,
      );

      await service.syncReminders(
        settings: const AppSettings(remindersEnabled: true, reminderLeadDays: 0),
        occasions: [occ],
        people: const [],
        nowOverride: DateTime(2026, 12, 3, 10, 30),
      );

      expect(client.scheduled.length, 1);
      expect(client.scheduled.first.scheduledDate.year, 2027);
      expect(client.scheduled.first.scheduledDate.month, 12);
      expect(client.scheduled.first.scheduledDate.day, 3);
    });

    test('handles Feb 29 occasion in non-leap year without crashing', () async {
      final occ = Occasion(
        id: 33,
        title: 'Leap Day',
        type: OccasionType.custom,
        dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2020, 2, 29)),
        createdAtMillis: 0,
      );

      await service.syncReminders(
        settings: const AppSettings(remindersEnabled: true, reminderLeadDays: 1),
        occasions: [occ],
        people: const [],
        nowOverride: DateTime(2026, 2, 1, 8, 0),
      );

      expect(client.scheduled.length, 1);
      expect(client.scheduled.first.scheduledDate.year, 2026);
      expect(client.scheduled.first.scheduledDate.month, 2);
      expect(client.scheduled.first.scheduledDate.day, 27);
    });

    test('skips unsaved occasions with null id', () async {
      final unsaved = Occasion(
        title: 'Draft',
        type: OccasionType.custom,
        dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 12, 20)),
        createdAtMillis: 0,
      );
      await service.syncReminders(
        settings: const AppSettings(),
        occasions: [unsaved],
        people: const [],
        nowOverride: DateTime(2026, 12, 3, 8, 0),
      );
      expect(client.scheduled, isEmpty);
    });
  });
}
