import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'reminder_service_test.dart';

void main() {
  sqfliteFfiInit();

  group('GiftMindRepository end-to-end integration', () {
    late DatabaseHelper dbHelper;
    late FakeNotificationClient fakeNotifications;
    late GiftMindRepository repo;

    setUp(() {
      dbHelper = DatabaseHelper.inMemory(databaseFactoryFfi);
      fakeNotifications = FakeNotificationClient();
      repo = GiftMindRepository.create(
        dbHelper: dbHelper,
        notificationClient: fakeNotifications,
      );
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('complete lifecycle: add people, occasions, gifts, advance statuses, delete, clear', () async {
      final ref = DateTime(2026, 12, 3);

      // 1. Starts empty
      expect((await repo.getStats(referenceLocal: ref)).totalPeopleTracked, 0);

      // 2. Add two people (auto birthdays created + notifications scheduled)
      final alice = await repo.addPerson(
        name: 'Alice',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1996, 12, 6)),
        relationship: 'Partner',
        plannedBudget: 200,
      );
      final bob = await repo.addPerson(
        name: 'Bob',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1990, 12, 20)),
        relationship: 'Mentor',
        plannedBudget: 50,
      );
      expect(fakeNotifications.scheduled.length, 2);

      // 3. Add standalone and person-linked occasions
      final anniv = await repo.addOccasion(
        personId: alice.id,
        title: 'Anniversary',
        type: OccasionType.anniversary,
        dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2022, 12, 15)),
        plannedBudget: 150,
      );
      await repo.addOccasion(
        title: 'Office Secret Santa',
        type: OccasionType.custom,
        dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 12, 18)),
        plannedBudget: 30,
      );
      expect(fakeNotifications.scheduled.length, 4);

      // 4. Add gift ideas and transition statuses
      final g1 = await repo.addGiftIdea(
        personId: alice.id!,
        occasionId: anniv.id,
        title: 'Necklace',
        estimatedPrice: 160,
      );
      final g2 = await repo.addGiftIdea(
        personId: bob.id!,
        title: 'Coffee Beans',
        estimatedPrice: 25,
      );
      await repo.addGiftIdea(
        personId: bob.id!,
        title: 'Bookmark',
        estimatedPrice: 0,
        status: GiftStatus.given,
        givenAtMillis: DateTimeUtils.utcMillisFromLocalDate(ref),
      );

      await repo.advanceGiftStatus(g1); // Bought
      await repo.advanceGiftStatus(g2); // Bought
      final g2Updated = (await repo.getGiftIdeas(personId: bob.id)).firstWhere((g) => g.id == g2.id);
      await repo.advanceGiftStatus(g2Updated, nowMillis: DateTimeUtils.utcMillisFromLocalDate(ref));

      // 5. Verify occasion over-budget and stats
      final annivBudget = await repo.getOccasionBudgetSummary(anniv.id!);
      expect(annivBudget.isOverBudget, isTrue);
      expect(annivBudget.overBy, 10);

      final stats1 = await repo.getStats(referenceLocal: ref);
      expect(stats1.totalPeopleTracked, 2);
      expect(stats1.totalGiftsGiven, 2);
      expect(stats1.totalSpentGiven, 25);
      expect(stats1.totalCommittedSpent, 185);
      expect(stats1.upcomingOccasions30Days, 4);
      expect(stats1.averageGiftPrice, 92.5);

      // 6. Delete occasion -> Necklace remains under Alice with occasionId == null
      await repo.deleteOccasion(anniv.id!);
      final aliceGifts = await repo.getGiftIdeas(personId: alice.id);
      expect(aliceGifts.length, 1);
      expect(aliceGifts.first.occasionId, isNull);
      expect(fakeNotifications.scheduled.length, 3);

      // 7. Delete Alice -> Alice's gifts & auto-birthday gone, stats recomputed
      await repo.deletePerson(alice.id!);
      final stats2 = await repo.getStats(referenceLocal: ref);
      expect(stats2.totalPeopleTracked, 1);
      expect(stats2.totalCommittedSpent, 25);
      expect(stats2.upcomingOccasions30Days, 2);
      expect(fakeNotifications.scheduled.length, 2);

      // 8. Clear all data -> everything empty
      await repo.clearAllData();
      final stats3 = await repo.getStats(referenceLocal: ref);
      expect(stats3.totalPeopleTracked, 0);
      expect(stats3.totalGiftsGiven, 0);
      expect(stats3.upcomingOccasions30Days, 0);
      expect(fakeNotifications.scheduled, isEmpty);
    });
  });
}
