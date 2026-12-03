import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/data/occasion_dao.dart';
import 'package:giftmind/data/person_dao.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('OccasionDao sorting and retrieval', () {
    late DatabaseHelper dbHelper;
    late PersonDao personDao;
    late OccasionDao occasionDao;

    setUp(() {
      dbHelper = DatabaseHelper.inMemory(databaseFactoryFfi);
      personDao = PersonDao(dbHelper);
      occasionDao = OccasionDao(dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('getForPerson places auto-birthday first then sorts alphabetically', () async {
      final p = await personDao.insert(const Person(
        name: 'Maya',
        birthdayMillis: 1000,
        relationship: 'Partner',
        createdAtMillis: 1000,
      ));
      await occasionDao.insert(Occasion(
        personId: p.id,
        title: 'Zebra Day',
        type: OccasionType.custom,
        dateMillis: 100,
        createdAtMillis: 100,
      ));
      await occasionDao.insert(Occasion(
        personId: p.id,
        title: 'Anniversary',
        type: OccasionType.anniversary,
        dateMillis: 200,
        createdAtMillis: 200,
      ));
      await occasionDao.insert(Occasion(
        personId: p.id,
        title: 'Birthday',
        type: OccasionType.birthday,
        dateMillis: 1000,
        isAutoBirthday: true,
        createdAtMillis: 300,
      ));

      final list = await occasionDao.getForPerson(p.id!);
      expect(list.map((o) => o.title).toList(), [
        'Birthday',
        'Anniversary',
        'Zebra Day',
      ]);
    });
  });
}
