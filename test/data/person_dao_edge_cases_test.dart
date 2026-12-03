import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/data/person_dao.dart';
import 'package:giftmind/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('PersonDao edge cases', () {
    late DatabaseHelper dbHelper;
    late PersonDao dao;

    setUp(() {
      dbHelper = DatabaseHelper.inMemory(databaseFactoryFfi);
      dao = PersonDao(dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('handles quotes and apostrophes in person names safely via parameterized SQL', () async {
      final p = await dao.insert(const Person(
        name: "O'Connor \"Bob\"",
        birthdayMillis: 1000,
        relationship: 'Friend',
        createdAtMillis: 1000,
      ));
      final results = await dao.getAll(searchQuery: "o'connor");
      expect(results.length, 1);
      expect(results.first.id, p.id);
    });

    test('returns 0 when deleting or updating non-existent id', () async {
      expect(await dao.delete(99999), 0);
      expect(
        await dao.update(const Person(
          id: 99999,
          name: 'Ghost',
          birthdayMillis: 1,
          relationship: 'Other',
          createdAtMillis: 1,
        )),
        0,
      );
    });

    test('combines searchQuery and relationshipFilter simultaneously', () async {
      await dao.insert(const Person(
        name: 'Alice Smith',
        birthdayMillis: 1,
        relationship: 'Friend',
        createdAtMillis: 1,
      ));
      await dao.insert(const Person(
        name: 'Alice Jones',
        birthdayMillis: 2,
        relationship: 'Family',
        createdAtMillis: 2,
      ));

      final filtered = await dao.getAll(
        searchQuery: 'alice',
        relationshipFilter: 'Family',
      );
      expect(filtered.map((p) => p.name), ['Alice Jones']);
    });
  });
}
