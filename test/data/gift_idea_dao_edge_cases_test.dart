import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/data/gift_idea_dao.dart';
import 'package:giftmind/data/person_dao.dart';
import 'package:giftmind/models/gift_idea.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('GiftIdeaDao edge cases', () {
    late DatabaseHelper dbHelper;
    late PersonDao personDao;
    late GiftIdeaDao giftDao;
    late int p1;
    late int p2;

    setUp(() async {
      dbHelper = DatabaseHelper.inMemory(databaseFactoryFfi);
      personDao = PersonDao(dbHelper);
      giftDao = GiftIdeaDao(dbHelper);
      p1 = (await personDao.insert(const Person(
        name: 'A',
        birthdayMillis: 1,
        relationship: 'Friend',
        createdAtMillis: 1,
      )))
          .id!;
      p2 = (await personDao.insert(const Person(
        name: 'B',
        birthdayMillis: 2,
        relationship: 'Family',
        createdAtMillis: 2,
      )))
          .id!;
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('deleteForPerson leaves other people gifts intact', () async {
      await giftDao.insert(GiftIdea(personId: p1, title: 'G1', createdAtMillis: 1));
      await giftDao.insert(GiftIdea(personId: p2, title: 'G2', createdAtMillis: 2));

      await giftDao.deleteForPerson(p1);
      expect(await giftDao.getAll(personId: p1), isEmpty);
      expect((await giftDao.getAll(personId: p2)).length, 1);
    });

    test('searches across title, storeOrLink, and notes with statusFilter', () async {
      await giftDao.insert(GiftIdea(
        personId: p1,
        title: 'Watch',
        storeOrLink: 'https://watch.shop',
        notes: 'Leather strap',
        status: GiftStatus.bought,
        createdAtMillis: 10,
      ));
      await giftDao.insert(GiftIdea(
        personId: p1,
        title: 'Strap',
        status: GiftStatus.idea,
        createdAtMillis: 20,
      ));

      final boughtLeather = await giftDao.getAll(
        searchQuery: 'leather',
        statusFilter: GiftStatus.bought,
      );
      expect(boughtLeather.length, 1);
      expect(boughtLeather.first.title, 'Watch');
    });

    test('throws ArgumentError when updating gift idea without id', () async {
      expect(
        () => giftDao.update(GiftIdea(personId: p1, title: 'X', createdAtMillis: 1)),
        throwsArgumentError,
      );
    });
  });
}
