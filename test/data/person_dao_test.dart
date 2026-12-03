import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/data/person_dao.dart';
import 'package:giftmind/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('PersonDao', () {
    late DatabaseHelper dbHelper;
    late PersonDao dao;

    setUp(() {
      dbHelper = DatabaseHelper.inMemory(databaseFactoryFfi);
      dao = PersonDao(dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('inserts, reads by id, updates, and deletes person', () async {
      final inserted = await dao.insert(
        const Person(
          name: 'Clara Oswald',
          birthdayMillis: 800000000000,
          relationship: 'Friend',
          notes: 'Likes tea',
          plannedBudget: 75.0,
          createdAtMillis: 1700000000000,
        ),
      );
      expect(inserted.id, isNotNull);

      final fetched = await dao.getById(inserted.id!);
      expect(fetched, equals(inserted));

      final updatedCount = await dao.update(
        inserted.copyWith(name: 'Clara O.', plannedBudget: 90.0),
      );
      expect(updatedCount, 1);
      final refetched = await dao.getById(inserted.id!);
      expect(refetched?.name, 'Clara O.');
      expect(refetched?.plannedBudget, 90.0);

      final deletedCount = await dao.delete(inserted.id!);
      expect(deletedCount, 1);
      expect(await dao.getById(inserted.id!), isNull);
    });

    test('supports search by name and filter by relationship', () async {
      await dao.insert(const Person(
        name: 'Zara',
        birthdayMillis: 1,
        relationship: 'Family',
        createdAtMillis: 1,
      ));
      await dao.insert(const Person(
        name: 'Aaron',
        birthdayMillis: 2,
        relationship: 'Colleague',
        createdAtMillis: 2,
      ));
      await dao.insert(const Person(
        name: 'Amir',
        birthdayMillis: 3,
        relationship: 'Mentor',
        createdAtMillis: 3,
      ));

      final all = await dao.getAll();
      expect(all.map((p) => p.name), ['Aaron', 'Amir', 'Zara']);

      final searched = await dao.getAll(searchQuery: 'am');
      expect(searched.map((p) => p.name), ['Amir']);

      final filtered = await dao.getAll(relationshipFilter: 'mentor');
      expect(filtered.map((p) => p.name), ['Amir']);
    });

    test('throws ArgumentError when updating without id', () async {
      expect(
        () => dao.update(const Person(
          name: 'NoId',
          birthdayMillis: 1,
          relationship: 'Other',
          createdAtMillis: 1,
        )),
        throwsArgumentError,
      );
    });
  });
}
