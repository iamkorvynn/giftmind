import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/data/person_dao.dart';
import 'package:giftmind/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('PersonDao sorting and retrieval', () {
    late DatabaseHelper dbHelper;
    late PersonDao dao;

    setUp(() {
      dbHelper = DatabaseHelper.inMemory(databaseFactoryFfi);
      dao = PersonDao(dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('orders people alphabetically case-insensitively', () async {
      await dao.insert(const Person(
        name: 'zoe',
        birthdayMillis: 1,
        relationship: 'Friend',
        createdAtMillis: 1,
      ));
      await dao.insert(const Person(
        name: 'Alice',
        birthdayMillis: 2,
        relationship: 'Friend',
        createdAtMillis: 2,
      ));
      await dao.insert(const Person(
        name: 'bob',
        birthdayMillis: 3,
        relationship: 'Friend',
        createdAtMillis: 3,
      ));

      final list = await dao.getAll();
      expect(list.map((p) => p.name).toList(), ['Alice', 'bob', 'zoe']);
    });

    test('getById returns null for absent id', () async {
      expect(await dao.getById(404), isNull);
    });
  });
}
