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

  group('GiftIdeaDao sorting and multi-filter queries', () {
    late DatabaseHelper dbHelper;
    late PersonDao personDao;
    late GiftIdeaDao giftDao;
    late int pid;

    setUp(() async {
      dbHelper = DatabaseHelper.inMemory(databaseFactoryFfi);
      personDao = PersonDao(dbHelper);
      giftDao = GiftIdeaDao(dbHelper);
      pid = (await personDao.insert(const Person(
        name: 'Alex',
        birthdayMillis: 1,
        relationship: 'Friend',
        createdAtMillis: 1,
      )))
          .id!;
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('orders newest createdAtMillis first', () async {
      await giftDao.insert(GiftIdea(personId: pid, title: 'Old', createdAtMillis: 10));
      await giftDao.insert(GiftIdea(personId: pid, title: 'New', createdAtMillis: 50));
      await giftDao.insert(GiftIdea(personId: pid, title: 'Mid', createdAtMillis: 30));

      final list = await giftDao.getAll();
      expect(list.map((g) => g.title).toList(), ['New', 'Mid', 'Old']);
    });

    test('combines personId, statusFilter, and searchQuery', () async {
      await giftDao.insert(GiftIdea(
        personId: pid,
        title: 'Blue Mug',
        status: GiftStatus.idea,
        createdAtMillis: 1,
      ));
      await giftDao.insert(GiftIdea(
        personId: pid,
        title: 'Blue Scarf',
        status: GiftStatus.bought,
        createdAtMillis: 2,
      ));

      final res = await giftDao.getAll(
        personId: pid,
        statusFilter: GiftStatus.bought,
        searchQuery: 'blue',
      );
      expect(res.length, 1);
      expect(res.first.title, 'Blue Scarf');
    });
  });
}
