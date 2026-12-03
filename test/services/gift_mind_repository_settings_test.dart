import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/models/app_settings.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'reminder_service_test.dart';

void main() {
  sqfliteFfiInit();

  group('GiftMindRepository - Settings & Clear All Data', () {
    late DatabaseHelper dbHelper;
    late FakeNotificationClient fakeClient;
    late GiftMindRepository repo;

    setUp(() {
      dbHelper = DatabaseHelper.inMemory(databaseFactoryFfi);
      fakeClient = FakeNotificationClient();
      repo = GiftMindRepository.create(
        dbHelper: dbHelper,
        notificationClient: fakeClient,
      );
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('saveSettings persists preferences and resyncs scheduled reminders', () async {
      await repo.addPerson(
        name: 'Tessa',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1998, 12, 28)),
        relationship: 'Sister',
      );
      expect(fakeClient.scheduled, isNotEmpty);

      await repo.saveSettings(
        const AppSettings(
          remindersEnabled: false,
          reminderLeadDays: 7,
          currencySymbol: '€',
        ),
      );

      final loaded = await repo.getSettings();
      expect(loaded.remindersEnabled, isFalse);
      expect(loaded.reminderLeadDays, 7);
      expect(loaded.currencySymbol, '€');
      expect(fakeClient.scheduled, isEmpty);
    });

    test('clearAllData wipes user records and cancels notifications', () async {
      final p = await repo.addPerson(
        name: 'Omar',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1991, 12, 25)),
        relationship: 'Friend',
      );
      await repo.addGiftIdea(personId: p.id!, title: 'Book', estimatedPrice: 20);

      await repo.clearAllData();

      expect(await repo.getPeople(), isEmpty);
      expect(await repo.getOccasions(), isEmpty);
      expect(await repo.getGiftIdeas(), isEmpty);
      expect(fakeClient.scheduled, isEmpty);
    });
  });
}
