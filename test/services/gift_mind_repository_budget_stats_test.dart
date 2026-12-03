import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('GiftMindRepository - Budgets & Stats Recomputation', () {
    late DatabaseHelper dbHelper;
    late GiftMindRepository repo;

    setUp(() {
      dbHelper = DatabaseHelper.inMemory(databaseFactoryFfi);
      repo = GiftMindRepository.create(dbHelper: dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('recomputes stats and budgets immediately after deleting person or occasion', () async {
      final ref = DateTime(2026, 12, 3);
      final alice = await repo.addPerson(
        name: 'Alice',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1995, 12, 10)),
        relationship: 'Friend',
        plannedBudget: 100.0,
      );
      final bob = await repo.addPerson(
        name: 'Bob',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1990, 12, 20)),
        relationship: 'Family',
        plannedBudget: 50.0,
      );

      final occ = await repo.addOccasion(
        personId: alice.id,
        title: 'Promotion Dinner',
        type: OccasionType.custom,
        dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 12, 15)),
        plannedBudget: 40.0,
      );

      await repo.addGiftIdea(
        personId: alice.id!,
        occasionId: occ.id,
        title: 'Champagne',
        estimatedPrice: 60.0,
        status: GiftStatus.given,
        givenAtMillis: DateTimeUtils.utcMillisFromLocalDate(ref),
      );
      await repo.addGiftIdea(
        personId: bob.id!,
        title: 'Watch Strap',
        estimatedPrice: 40.0,
        status: GiftStatus.bought,
      );

      final aliceBudget = await repo.getPersonBudgetSummary(alice.id!);
      expect(aliceBudget.spent, 60.0);
      expect(aliceBudget.remaining, 40.0);

      final occBudget = await repo.getOccasionBudgetSummary(occ.id!);
      expect(occBudget.spent, 60.0);
      expect(occBudget.isOverBudget, isTrue);
      expect(occBudget.overBy, 20.0);

      final statsBefore = await repo.getStats(referenceLocal: ref);
      expect(statsBefore.totalPeopleTracked, 2);
      expect(statsBefore.totalGiftsGiven, 1);
      expect(statsBefore.totalSpentGiven, 60.0);
      expect(statsBefore.upcomingOccasions30Days, 3);

      // Delete Alice -> her gifts & occasions are removed and stats recompute
      await repo.deletePerson(alice.id!);

      final statsAfter = await repo.getStats(referenceLocal: ref);
      expect(statsAfter.totalPeopleTracked, 1);
      expect(statsAfter.totalGiftsGiven, 0);
      expect(statsAfter.totalSpentGiven, 0.0);
      expect(statsAfter.upcomingOccasions30Days, 1);
      expect(statsAfter.averageGiftPrice, 40.0);
    });
  });
}
