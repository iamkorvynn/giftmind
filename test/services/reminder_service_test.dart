import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/app_settings.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/models/person.dart';
import 'package:giftmind/services/notification_client.dart';
import 'package:giftmind/services/reminder_service.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:timezone/timezone.dart' as tz;

class FakeNotificationClient implements NotificationClient {
  bool initialized = false;
  int cancelAllCount = 0;
  final List<int> cancelledIds = [];
  final List<({int id, String title, String body, tz.TZDateTime scheduledDate, String? payload})> scheduled = [];

  @override
  Future<void> initialize() async {
    initialized = true;
  }

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<void> zonedSchedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    String? payload,
  }) async {
    scheduled.add((
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      payload: payload,
    ));
  }

  @override
  Future<void> cancel(int id) async {
    cancelledIds.add(id);
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCount++;
    scheduled.clear();
  }
}

void main() {
  group('ReminderService', () {
    late FakeNotificationClient client;
    late ReminderService service;

    setUp(() {
      client = FakeNotificationClient();
      service = ReminderService(client);
    });

    test('schedules reminder leadDays before occasion at 09:00 local time', () async {
      final person = Person(
        id: 1,
        name: 'Maya',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1996, 12, 20)),
        relationship: 'Friend',
        createdAtMillis: 0,
      );
      final occasion = Occasion(
        id: 5,
        personId: 1,
        title: 'Birthday',
        type: OccasionType.birthday,
        dateMillis: person.birthdayMillis,
        isAutoBirthday: true,
        createdAtMillis: 0,
      );

      await service.syncReminders(
        settings: const AppSettings(remindersEnabled: true, reminderLeadDays: 3),
        occasions: [occasion],
        people: [person],
        nowOverride: DateTime(2026, 12, 3, 8, 0),
      );

      expect(client.initialized, isTrue);
      expect(client.cancelAllCount, 1);
      expect(client.scheduled.length, 1);

      final item = client.scheduled.first;
      expect(item.id, ReminderService.notificationIdForOccasion(5));
      expect(item.scheduledDate.year, 2026);
      expect(item.scheduledDate.month, 12);
      expect(item.scheduledDate.day, 17);
      expect(item.scheduledDate.hour, 9);
      expect(item.title, "Maya's Birthday");
      expect(item.body, contains('turns 30'));
    });

    test('falls back to occasion morning if lead date is already in the past', () async {
      final occasion = Occasion(
        id: 8,
        title: 'Holiday Swap',
        type: OccasionType.custom,
        dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 12, 5)),
        createdAtMillis: 0,
      );

      await service.syncReminders(
        settings: const AppSettings(remindersEnabled: true, reminderLeadDays: 7),
        occasions: [occasion],
        people: const [],
        nowOverride: DateTime(2026, 12, 3, 10, 0),
      );

      expect(client.scheduled.length, 1);
      expect(client.scheduled.first.scheduledDate.year, 2026);
      expect(client.scheduled.first.scheduledDate.month, 12);
      expect(client.scheduled.first.scheduledDate.day, 5);
      expect(client.scheduled.first.scheduledDate.hour, 9);
    });

    test('cancels all and schedules nothing when reminders are disabled', () async {
      final occasion = Occasion(
        id: 9,
        title: 'Anniversary',
        type: OccasionType.anniversary,
        dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2022, 12, 25)),
        createdAtMillis: 0,
      );

      await service.syncReminders(
        settings: const AppSettings(remindersEnabled: false, reminderLeadDays: 3),
        occasions: [occasion],
        people: const [],
        nowOverride: DateTime(2026, 12, 3, 8, 0),
      );

      expect(client.cancelAllCount, 1);
      expect(client.scheduled, isEmpty);
    });
  });
}
