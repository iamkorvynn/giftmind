import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('GiftMind release invariants', () {
    test('app starts completely empty with zero seeded demo records', () async {
      final db = DatabaseHelper.inMemory(databaseFactoryFfi);
      final repo = GiftMindRepository.create(dbHelper: db);
      expect(await repo.getPeople(), isEmpty);
      expect(await repo.getOccasions(), isEmpty);
      expect(await repo.getGiftIdeas(), isEmpty);
      final stats = await repo.getStats();
      expect(stats.totalPeopleTracked, 0);
      expect(stats.totalGiftsGiven, 0);
      expect(stats.totalSpentGiven, 0.0);
      expect(stats.averageGiftPrice, 0.0);
      await db.close();
    });

    test('zero-price gifts are excluded from average price while counted in given stats', () async {
      final db = DatabaseHelper.inMemory(databaseFactoryFfi);
      final repo = GiftMindRepository.create(dbHelper: db);
      final p = await repo.addPerson(
        name: 'Elena',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1995, 12, 10)),
        relationship: 'Friend',
      );
      await repo.addGiftIdea(
        personId: p.id!,
        title: 'Handmade Note',
        estimatedPrice: 0,
        status: GiftStatus.given,
      );
      await repo.addGiftIdea(
        personId: p.id!,
        title: 'Book',
        estimatedPrice: 30,
        status: GiftStatus.given,
      );
      final stats = await repo.getStats();
      expect(stats.totalGiftsGiven, 2);
      expect(stats.averageGiftPrice, 30.0);
      await db.close();
    });
  });
}
