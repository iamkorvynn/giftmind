import 'package:timezone/timezone.dart' as tz;

import '../models/app_settings.dart';
import '../models/occasion.dart';
import '../models/occasion_type.dart';
import '../models/person.dart';
import '../utils/app_constants.dart';
import '../utils/date_time_utils.dart';
import 'notification_client.dart';
import 'timezone_service.dart';

/// Computes and schedules local notification reminders for upcoming occasions.
class ReminderService {
  ReminderService(this._client);

  final NotificationClient _client;

  static const int _notificationIdOffset = 10000;

  /// Stable notification ID for a persisted [Occasion].
  static int notificationIdForOccasion(int occasionId) =>
      _notificationIdOffset + occasionId;

  /// Computes the next future local [tz.TZDateTime] to fire a reminder for
  /// [occasion] with [leadDays] before the occasion at 09:00 AM local time.
  tz.TZDateTime computeNextTriggerDate({
    required Occasion occasion,
    required int leadDays,
    DateTime? nowOverride,
  }) {
    TimezoneService.ensureInitialized(nowOverride: nowOverride);
    final nowLocal = nowOverride ?? DateTime.now();
    final nowTz = TimezoneService.toLocalTz(nowLocal);

    final originalLocal = DateTimeUtils.localDateFromUtcMillis(occasion.dateMillis);
    var occurrence = DateTimeUtils.nextYearlyOccurrence(
      originalLocal,
      referenceLocal: nowLocal,
    );

    final safeLeadDays = leadDays < 0 ? 0 : leadDays;
    var triggerDate = occurrence.subtract(Duration(days: safeLeadDays));
    var triggerTz = tz.TZDateTime(
      tz.local,
      triggerDate.year,
      triggerDate.month,
      triggerDate.day,
      AppConstants.defaultReminderHour,
      AppConstants.defaultReminderMinute,
    );

    if (!triggerTz.isAfter(nowTz)) {
      // If the lead-time reminder already passed, try the occasion morning itself.
      final occasionMorning = tz.TZDateTime(
        tz.local,
        occurrence.year,
        occurrence.month,
        occurrence.day,
        AppConstants.defaultReminderHour,
        AppConstants.defaultReminderMinute,
      );
      if (occasionMorning.isAfter(nowTz)) {
        return occasionMorning;
      }

      // Otherwise schedule for next year's occurrence.
      final nextYearOcc = DateTimeUtils.resolveYearlyDate(
        occurrence.year + 1,
        originalLocal.month,
        originalLocal.day,
      );
      triggerDate = nextYearOcc.subtract(Duration(days: safeLeadDays));
      triggerTz = tz.TZDateTime(
        tz.local,
        triggerDate.year,
        triggerDate.month,
        triggerDate.day,
        AppConstants.defaultReminderHour,
        AppConstants.defaultReminderMinute,
      );
    }

    return triggerTz;
  }

  /// Builds notification title and body for [occasion] and optional [person].
  ({String title, String body}) buildNotificationContent({
    required Occasion occasion,
    Person? person,
    required int leadDays,
    required DateTime nextOccurrenceLocal,
  }) {
    final dateStr = DateTimeUtils.formatMonthDay(nextOccurrenceLocal);
    if (occasion.type == OccasionType.birthday && person != null) {
      final birthLocal = DateTimeUtils.localDateFromUtcMillis(person.birthdayMillis);
      final age = DateTimeUtils.turningAge(birthLocal, nextOccurrenceLocal);
      final leadPhrase = leadDays == 0
          ? 'today'
          : AppConstants.leadTimeLabel(leadDays).replaceAll(' before', ' away');
      return (
        title: "${person.name}'s Birthday",
        body: age > 0
            ? '${person.name} turns $age on $dateStr ($leadPhrase).'
            : '${person.name}\'s birthday is on $dateStr ($leadPhrase).',
      );
    }

    final prefix = person != null ? '${person.name}: ' : '';
    final whenText = leadDays == 0 ? 'is today ($dateStr)' : 'is coming up on $dateStr';
    return (
      title: '$prefix${occasion.title}',
      body: '${occasion.title} $whenText.',
    );
  }

  /// Cancels all scheduled reminders and reschedules active ones if enabled.
  Future<void> syncReminders({
    required AppSettings settings,
    required List<Occasion> occasions,
    required List<Person> people,
    DateTime? nowOverride,
  }) async {
    TimezoneService.ensureInitialized(nowOverride: nowOverride);
    await _client.initialize();
    await _client.cancelAll();

    if (!settings.remindersEnabled) {
      return;
    }

    final personById = <int, Person>{
      for (final p in people)
        if (p.id != null) p.id!: p,
    };

    for (final occasion in occasions) {
      final id = occasion.id;
      if (id == null) continue;

      final person = occasion.personId != null ? personById[occasion.personId!] : null;
      final triggerTz = computeNextTriggerDate(
        occasion: occasion,
        leadDays: settings.reminderLeadDays,
        nowOverride: nowOverride,
      );
      final originalLocal = DateTimeUtils.localDateFromUtcMillis(occasion.dateMillis);
      final occurrence = DateTimeUtils.nextYearlyOccurrence(
        originalLocal,
        referenceLocal: triggerTz,
      );
      final content = buildNotificationContent(
        occasion: occasion,
        person: person,
        leadDays: settings.reminderLeadDays,
        nextOccurrenceLocal: occurrence,
      );

      await _client.zonedSchedule(
        id: notificationIdForOccasion(id),
        title: content.title,
        body: content.body,
        scheduledDate: triggerTz,
        payload: 'occasion:$id',
      );
    }
  }

  Future<bool> requestPermissions() => _client.requestPermissions();

  Future<void> cancelAll() => _client.cancelAll();
}
