import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('GiftMindRepository - People & Auto Birthdays', () {
    late DatabaseHelper dbHelper;
    late GiftMindRepository repo;

    setUp(() {
      dbHelper = DatabaseHelper.inMemory(databaseFactoryFfi);
      repo = GiftMindRepository.create(dbHelper: dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('starts completely empty with no seeded demo data', () async {
      expect(await repo.getPeople(), isEmpty);
      expect(await repo.getOccasions(), isEmpty);
      expect(await repo.getGiftIdeas(), isEmpty);
    });

    test('addPerson automatically creates a linked Birthday occasion', () async {
      final bday = DateTimeUtils.utcMillisFromLocalDate(DateTime(1994, 12, 18));
      final person = await repo.addPerson(
        name: 'Elena Vance',
        birthdayMillis: bday,
        relationship: 'Colleague',
        plannedBudget: 100.0,
        birthdayOccasionBudget: 50.0,
      );

      final occasions = await repo.getOccasions(personId: person.id);
      expect(occasions.length, 1);
      expect(occasions.first.type, OccasionType.birthday);
      expect(occasions.first.isAutoBirthday, isTrue);
      expect(occasions.first.dateMillis, bday);
      expect(occasions.first.plannedBudget, 50.0);
    });

    test('updatePerson syncs auto-birthday occasion date', () async {
      final bday1 = DateTimeUtils.utcMillisFromLocalDate(DateTime(1994, 5, 10));
      final bday2 = DateTimeUtils.utcMillisFromLocalDate(DateTime(1994, 6, 20));
      final person = await repo.addPerson(
        name: 'Marcus',
        birthdayMillis: bday1,
        relationship: 'Mentor',
      );

      await repo.updatePerson(person.copyWith(birthdayMillis: bday2));
      final occasions = await repo.getOccasions(personId: person.id);
      expect(occasions.length, 1);
      expect(occasions.first.dateMillis, bday2);
    });

    test('deletePerson removes their gift ideas and occasions', () async {
      final person = await repo.addPerson(
        name: 'Jude',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1992, 3, 1)),
        relationship: 'Friend',
      );
      await repo.addGiftIdea(personId: person.id!, title: 'Vinyl Record', estimatedPrice: 35);
      await repo.addOccasion(
        personId: person.id,
        title: 'Graduation',
        type: OccasionType.custom,
        dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 6, 1)),
      );

      await repo.deletePerson(person.id!);

      expect(await repo.getPeople(), isEmpty);
      expect(await repo.getOccasions(), isEmpty);
      expect(await repo.getGiftIdeas(), isEmpty);
    });
  });
}
