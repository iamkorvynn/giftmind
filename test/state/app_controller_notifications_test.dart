import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('AppController listener notifications', () {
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

    test('notifies listeners on search, filter, and mutations', () async {
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.setPeopleSearchQuery('a');
      controller.setPeopleRelationshipFilter('Friend');
      controller.setUpcomingTypeFilter(OccasionType.birthday);
      expect(notifications, 3);

      await controller.addPerson(
        name: 'Aria',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1996, 12, 8)),
        relationship: 'Friend',
      );
      expect(notifications, greaterThan(3));
    });
  });
}
