import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/models/app_settings.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('AppController', () {
    late DatabaseHelper dbHelper;
    late AppController controller;

    setUp(() async {
      dbHelper = DatabaseHelper.inMemory(databaseFactoryFfi);
      final repo = GiftMindRepository.create(dbHelper: dbHelper);
      controller = AppController(
        repository: repo,
        clock: () => DateTime(2026, 12, 3, 10, 0),
      );
      await controller.initialize();
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('starts empty after initialize', () {
      expect(controller.initialized, isTrue);
      expect(controller.people, isEmpty);
      expect(controller.occasions, isEmpty);
      expect(controller.gifts, isEmpty);
      expect(controller.stats.totalPeopleTracked, 0);
    });

    test('filters people by search query and custom relationship', () async {
      await controller.addPerson(
        name: 'Elena',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1995, 12, 7)),
        relationship: 'Neighbor',
      );
      await controller.addPerson(
        name: 'Marco',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1992, 12, 20)),
        relationship: 'Friend',
      );

      expect(controller.availableRelationships, contains('Neighbor'));
      expect(controller.filteredPeople.length, 2);

      controller.setPeopleSearchQuery('el');
      expect(controller.filteredPeople.map((p) => p.name), ['Elena']);

      controller.setPeopleSearchQuery('');
      controller.setPeopleRelationshipFilter('Neighbor');
      expect(controller.filteredPeople.map((p) => p.name), ['Elena']);
    });

    test('filters upcoming occasions by type and 7/30-day windows', () async {
      final p = await controller.addPerson(
        name: 'Devon',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1996, 12, 6)),
        relationship: 'Partner',
      );
      await controller.addOccasion(
        personId: p.id,
        title: 'Anniversary',
        type: OccasionType.anniversary,
        dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2022, 12, 15)),
      );

      expect(controller.upcoming7Days.length, 1);
      expect(controller.upcoming30Days.length, 2);

      controller.setUpcomingTypeFilter(OccasionType.anniversary);
      expect(controller.upcoming7Days, isEmpty);
      expect(controller.upcoming30Days.length, 1);
    });

    test('advancing gift status updates stats and budgets reactively', () async {
      final p = await controller.addPerson(
        name: 'Sora',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1998, 12, 12)),
        relationship: 'Family',
        plannedBudget: 50,
      );
      final gift = await controller.addGiftIdea(
        personId: p.id!,
        title: 'Art Book',
        estimatedPrice: 45,
      );

      expect(controller.budgetForPerson(p).spent, 0);
      await controller.advanceGiftStatus(gift); // Bought
      expect(controller.budgetForPerson(p).spent, 45);
      expect(controller.stats.totalGiftsGiven, 0);

      final boughtGift = controller.gifts.first;
      await controller.advanceGiftStatus(boughtGift); // Given
      expect(controller.gifts.first.status, GiftStatus.given);
      expect(controller.stats.totalGiftsGiven, 1);
      expect(controller.stats.totalSpentGiven, 45);
    });

    test('updateSettings and clearAllData reset filters and records', () async {
      await controller.addPerson(
        name: 'Lee',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1990, 1, 5)),
        relationship: 'Friend',
      );
      controller.setPeopleSearchQuery('lee');
      await controller.updateSettings(
        const AppSettings(remindersEnabled: false, reminderLeadDays: 14, currencySymbol: '£'),
      );
      expect(controller.settings.currencySymbol, '£');

      await controller.clearAllData();
      expect(controller.people, isEmpty);
      expect(controller.peopleSearchQuery, isEmpty);
      expect(controller.settings.currencySymbol, '£');
    });
  });
}
