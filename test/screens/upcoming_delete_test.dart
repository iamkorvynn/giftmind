import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/screens/upcoming_screen.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('UpcomingScreen deletion', () {
    late DatabaseHelper dbHelper;
    late AppController controller;

    setUp(() async {
      dbHelper = DatabaseHelper.inMemory(databaseFactoryFfiNoIsolate);
      controller = AppController(
        repository: GiftMindRepository.create(dbHelper: dbHelper),
        clock: () => DateTime(2026, 12, 3),
      );
      await controller.initialize();
    });

    tearDown(() async {
      await dbHelper.close();
    });

    testWidgets('allows deleting custom occasion while auto-birthday has no delete icon', (tester) async {
      await controller.addPerson(
        name: 'Tessa',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1995, 12, 5)),
        relationship: 'Friend',
      );
      await controller.addOccasion(
        title: 'Gift Exchange',
        type: OccasionType.custom,
        dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 12, 8)),
      );

      await tester.pumpWidget(
        MaterialApp(home: UpcomingScreen(controller: controller)),
      );
      await tester.pump();

      expect(find.byTooltip('Delete occasion'), findsOneWidget);
      await tester.tap(find.byTooltip('Delete occasion'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.occasions.length, 1);
      expect(controller.occasions.first.isAutoBirthday, isTrue);
    });
  });
}
