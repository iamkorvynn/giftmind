import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/data/person_dao.dart';
import 'package:giftmind/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('DatabaseHelper reopen and lifecycle', () {
    test('closing and reopening creates fresh in-memory database cleanly', () async {
      final helper = DatabaseHelper.inMemory(databaseFactoryFfi);
      final dao = PersonDao(helper);

      await dao.insert(const Person(
        name: 'First',
        birthdayMillis: 100,
        relationship: 'Friend',
        createdAtMillis: 100,
      ));
      expect((await dao.getAll()).length, 1);

      await helper.close();
      expect((await dao.getAll()), isEmpty);
      await helper.close();
    });

    test('database getter returns same open instance across calls', () async {
      final helper = DatabaseHelper.inMemory(databaseFactoryFfi);
      final db1 = await helper.database;
      final db2 = await helper.database;
      expect(identical(db1, db2), isTrue);
      await helper.close();
    });
  });
}
