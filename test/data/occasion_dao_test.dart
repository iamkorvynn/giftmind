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

  group('OccasionDao', () {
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

    test('inserts standalone and person-linked occasions and filters by type', () async {
      final person = await personDao.insert(const Person(
        name: 'Devon',
        birthdayMillis: 1000,
        relationship: 'Partner',
        createdAtMillis: 1000,
      ));

      final autoBday = await occasionDao.insert(Occasion(
        personId: person.id,
        title: 'Birthday',
        type: OccasionType.birthday,
        dateMillis: 1000,
        isAutoBirthday: true,
        createdAtMillis: 1000,
      ));

      final anniv = await occasionDao.insert(const Occasion(
        title: 'First Met Anniversary',
        type: OccasionType.anniversary,
        dateMillis: 2000,
        plannedBudget: 150,
        createdAtMillis: 2000,
      ));

      expect(await occasionDao.getAutoBirthdayForPerson(person.id!), equals(autoBday));
      expect((await occasionDao.getAll()).length, 2);
      expect((await occasionDao.getAll(typeFilter: OccasionType.anniversary)), [anniv]);
      expect((await occasionDao.getForPerson(person.id!)), [autoBday]);
    });

    test('updates and deletes occasions', () async {
      final occ = await occasionDao.insert(const Occasion(
        title: 'Housewarming',
        type: OccasionType.custom,
        dateMillis: 5000,
        plannedBudget: 40,
        createdAtMillis: 5000,
      ));

      await occasionDao.update(occ.copyWith(plannedBudget: 80, title: 'House Party'));
      final updated = await occasionDao.getById(occ.id!);
      expect(updated?.title, 'House Party');
      expect(updated?.plannedBudget, 80);

      await occasionDao.delete(occ.id!);
      expect(await occasionDao.getById(occ.id!), isNull);
    });
  });
}
