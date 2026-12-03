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

  group('OccasionDao edge cases', () {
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

    test('getAutoBirthdayForPerson ignores non-auto birthday occasions', () async {
      final p = await personDao.insert(const Person(
        name: 'Lena',
        birthdayMillis: 1000,
        relationship: 'Friend',
        createdAtMillis: 1000,
      ));
      await occasionDao.insert(Occasion(
        personId: p.id,
        title: 'Half Birthday',
        type: OccasionType.birthday,
        dateMillis: 2000,
        isAutoBirthday: false,
        createdAtMillis: 2000,
      ));
      expect(await occasionDao.getAutoBirthdayForPerson(p.id!), isNull);
    });

    test('deleteForPerson removes only that person occasions and keeps standalone', () async {
      final p = await personDao.insert(const Person(
        name: 'Kip',
        birthdayMillis: 1000,
        relationship: 'Friend',
        createdAtMillis: 1000,
      ));
      await occasionDao.insert(Occasion(
        personId: p.id,
        title: 'Birthday',
        type: OccasionType.birthday,
        dateMillis: 1000,
        isAutoBirthday: true,
        createdAtMillis: 1000,
      ));
      await occasionDao.insert(const Occasion(
        title: 'Secret Santa',
        type: OccasionType.custom,
        dateMillis: 2000,
        createdAtMillis: 2000,
      ));

      await occasionDao.deleteForPerson(p.id!);
      final remaining = await occasionDao.getAll();
      expect(remaining.length, 1);
      expect(remaining.first.title, 'Secret Santa');
    });

    test('throws ArgumentError when updating occasion without id', () async {
      expect(
        () => occasionDao.update(const Occasion(
          title: 'NoId',
          type: OccasionType.custom,
          dateMillis: 1,
          createdAtMillis: 1,
        )),
        throwsArgumentError,
      );
    });
  });
}
