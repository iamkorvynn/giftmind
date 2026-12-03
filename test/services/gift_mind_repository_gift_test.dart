import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('GiftMindRepository - Gift Ideas', () {
    late DatabaseHelper dbHelper;
    late GiftMindRepository repo;
    late int personId;

    setUp(() async {
      dbHelper = DatabaseHelper.inMemory(databaseFactoryFfi);
      repo = GiftMindRepository.create(dbHelper: dbHelper);
      final person = await repo.addPerson(
        name: 'Nadia',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1995, 8, 12)),
        relationship: 'Partner',
      );
      personId = person.id!;
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('advanceGiftStatus records givenAtMillis when marked Given', () async {
      final idea = await repo.addGiftIdea(
        personId: personId,
        title: 'Silk Scarf',
        estimatedPrice: 60.0,
        storeOrLink: 'Boutique',
      );
      expect(idea.status, GiftStatus.idea);
      expect(idea.givenAtMillis, isNull);

      final bought = await repo.advanceGiftStatus(idea, nowMillis: 10000);
      expect(bought.status, GiftStatus.bought);
      expect(bought.givenAtMillis, isNull);

      final given = await repo.advanceGiftStatus(bought, nowMillis: 20000);
      expect(given.status, GiftStatus.given);
      expect(given.givenAtMillis, 20000);

      final persisted = (await repo.getGiftIdeas(personId: personId)).first;
      expect(persisted.status, GiftStatus.given);
      expect(persisted.givenAtMillis, 20000);
    });

    test('clamps negative prices to zero and supports search + status filter', () async {
      await repo.addGiftIdea(
        personId: personId,
        title: 'Handwritten Letter',
        estimatedPrice: -10.0,
      );
      await repo.addGiftIdea(
        personId: personId,
        title: 'Kindle Paperwhite',
        estimatedPrice: 140.0,
        storeOrLink: 'Amazon',
        status: GiftStatus.bought,
      );

      final all = await repo.getGiftIdeas(personId: personId);
      expect(all.firstWhere((g) => g.title == 'Handwritten Letter').estimatedPrice, 0.0);

      final boughtOnly = await repo.getGiftIdeas(statusFilter: GiftStatus.bought);
      expect(boughtOnly.length, 1);
      expect(boughtOnly.first.title, 'Kindle Paperwhite');

      final searchAmazon = await repo.getGiftIdeas(searchQuery: 'amazon');
      expect(searchAmazon.length, 1);
    });
  });
}
