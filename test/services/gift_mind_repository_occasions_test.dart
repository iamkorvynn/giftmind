import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'reminder_service_test.dart';

void main() {
  sqfliteFfiInit();

  group('GiftMindRepository occasions', () {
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

    test('updateOccasion clamps negative budget and resyncs reminders', () async {
      final occ = await repo.addOccasion(
        title: 'Gala',
        type: OccasionType.custom,
        dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 12, 22)),
        plannedBudget: 100,
      );
      await repo.updateOccasion(occ.copyWith(plannedBudget: -40, title: 'Winter Gala'));

      final updated = (await repo.getOccasions(typeFilter: OccasionType.custom)).single;
      expect(updated.title, 'Winter Gala');
      expect(updated.plannedBudget, 0.0);
      expect(fakeClient.scheduled.single.title, 'Winter Gala');
    });

    test('getUpcomingOccasions filters by OccasionType', () async {
      await repo.addPerson(
        name: 'Sam',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1994, 12, 10)),
        relationship: 'Friend',
      );
      await repo.addOccasion(
        title: 'Anniversary',
        type: OccasionType.anniversary,
        dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2020, 12, 12)),
      );

      final all = await repo.getUpcomingOccasions(referenceLocal: DateTime(2026, 12, 3));
      expect(all.length, 2);

      final annivs = await repo.getUpcomingOccasions(
        typeFilter: OccasionType.anniversary,
        referenceLocal: DateTime(2026, 12, 3),
      );
      expect(annivs.length, 1);
      expect(annivs.single.occasion.title, 'Anniversary');
    });
  });
}
