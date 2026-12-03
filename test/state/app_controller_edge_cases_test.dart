import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('AppController edge cases', () {
    late DatabaseHelper dbHelper;
    late AppController controller;

    setUp(() async {
      dbHelper = DatabaseHelper.inMemory(databaseFactoryFfi);
      controller = AppController(
        repository: GiftMindRepository.create(dbHelper: dbHelper),
        clock: () => DateTime(2026, 12, 3),
      );
      await controller.initialize();
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('personById, occasionById, and nextBirthdayForPerson handle null and missing ids', () async {
      expect(controller.personById(null), isNull);
      expect(controller.personById(999), isNull);
      expect(controller.occasionById(null), isNull);
      expect(controller.occasionById(999), isNull);
      expect(controller.nextBirthdayForPerson(999), isNull);
    });

    test('searchAllGifts matches person name, gift title, store, and notes', () async {
      final p = await controller.addPerson(
        name: 'Serena',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1995, 4, 1)),
        relationship: 'Friend',
      );
      await controller.addGiftIdea(
        personId: p.id!,
        title: 'Candle',
        storeOrLink: 'Diptyque',
        notes: 'Fig scent',
        status: GiftStatus.idea,
      );

      expect(controller.searchAllGifts('serena').length, 1);
      expect(controller.searchAllGifts('diptyque').length, 1);
      expect(controller.searchAllGifts('fig').length, 1);
      expect(
        controller.searchAllGifts('candle', statusFilter: GiftStatus.bought),
        isEmpty,
      );
    });

    test('availableRelationships merges custom labels without duplicates', () async {
      await controller.addPerson(
        name: 'A',
        birthdayMillis: 0,
        relationship: 'Mentor',
      );
      await controller.addPerson(
        name: 'B',
        birthdayMillis: 0,
        relationship: 'Mentor',
      );
      final mentorCount =
          controller.availableRelationships.where((r) => r == 'Mentor').length;
      expect(mentorCount, 1);
    });

    test('deletePerson and deleteOccasion refresh all lists and stats', () async {
      final p = await controller.addPerson(
        name: 'Jude',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1992, 12, 10)),
        relationship: 'Family',
      );
      final customOcc = await controller.addOccasion(
        personId: p.id,
        title: 'Dinner',
        type: OccasionType.custom,
        dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 12, 12)),
      );
      await controller.deleteOccasion(customOcc.id!);
      expect(controller.occasions.length, 1);

      await controller.deletePerson(p.id!);
      expect(controller.people, isEmpty);
      expect(controller.occasions, isEmpty);
      expect(controller.stats.totalPeopleTracked, 0);
    });
  });
}
