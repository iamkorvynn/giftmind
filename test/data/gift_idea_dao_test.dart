import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/data/gift_idea_dao.dart';
import 'package:giftmind/data/occasion_dao.dart';
import 'package:giftmind/data/person_dao.dart';
import 'package:giftmind/models/gift_idea.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('GiftIdeaDao', () {
    late DatabaseHelper dbHelper;
    late PersonDao personDao;
    late OccasionDao occasionDao;
    late GiftIdeaDao giftDao;
    late int personId;
    late int occasionId;

    setUp(() async {
      dbHelper = DatabaseHelper.inMemory(databaseFactoryFfi);
      personDao = PersonDao(dbHelper);
      occasionDao = OccasionDao(dbHelper);
      giftDao = GiftIdeaDao(dbHelper);

      final person = await personDao.insert(const Person(
        name: 'Kira',
        birthdayMillis: 1000,
        relationship: 'Friend',
        createdAtMillis: 1000,
      ));
      personId = person.id!;
      final occ = await occasionDao.insert(Occasion(
        personId: personId,
        title: 'Birthday',
        type: OccasionType.birthday,
        dateMillis: 1000,
        isAutoBirthday: true,
        createdAtMillis: 1000,
      ));
      occasionId = occ.id!;
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('inserts, searches by title/store/notes, and filters by status', () async {
      await giftDao.insert(GiftIdea(
        personId: personId,
        occasionId: occasionId,
        title: 'Espresso Grinder',
        estimatedPrice: 120.0,
        storeOrLink: 'CoffeeGear',
        status: GiftStatus.idea,
        createdAtMillis: 10,
      ));
      await giftDao.insert(GiftIdea(
        personId: personId,
        occasionId: occasionId,
        title: 'Wool Blanket',
        estimatedPrice: 65.0,
        storeOrLink: 'NordicShop',
        status: GiftStatus.bought,
        notes: 'Warm oat color',
        createdAtMillis: 20,
      ));
      await giftDao.insert(GiftIdea(
        personId: personId,
        title: 'Ceramic Mug',
        estimatedPrice: 22.0,
        status: GiftStatus.given,
        givenAtMillis: 5000,
        createdAtMillis: 30,
      ));

      expect((await giftDao.getAll(personId: personId)).length, 3);
      expect((await giftDao.getAll(occasionId: occasionId)).length, 2);
      expect((await giftDao.getAll(statusFilter: GiftStatus.bought)).length, 1);
      expect((await giftDao.getAll(searchQuery: 'coffee')).length, 1);
      expect((await giftDao.getAll(searchQuery: 'oat')).length, 1);
    });

    test('updates status and deletes gift idea', () async {
      final gift = await giftDao.insert(GiftIdea(
        personId: personId,
        title: 'Journal',
        estimatedPrice: 18.0,
        createdAtMillis: 100,
      ));

      await giftDao.update(
        gift.copyWith(status: GiftStatus.given, givenAtMillis: 9000),
      );
      final updated = await giftDao.getById(gift.id!);
      expect(updated?.status, GiftStatus.given);
      expect(updated?.givenAtMillis, 9000);

      await giftDao.delete(gift.id!);
      expect(await giftDao.getById(gift.id!), isNull);
    });

    test('deleting linked occasion sets gift occasionId to null', () async {
      final gift = await giftDao.insert(GiftIdea(
        personId: personId,
        occasionId: occasionId,
        title: 'Poster',
        createdAtMillis: 100,
      ));
      await occasionDao.delete(occasionId);
      final afterDelete = await giftDao.getById(gift.id!);
      expect(afterDelete, isNotNull);
      expect(afterDelete?.occasionId, isNull);
    });
  });
}
