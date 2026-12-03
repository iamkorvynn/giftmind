import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/screens/people_list_screen.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('PeopleListScreen deletion', () {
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

    testWidgets('confirms before deleting person and cascades their occasions', (tester) async {
      await controller.addPerson(
        name: 'Marcus',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1991, 9, 9)),
        relationship: 'Colleague',
      );

      await tester.pumpWidget(
        MaterialApp(home: PeopleListScreen(controller: controller)),
      );
      await tester.pump();

      await tester.tap(find.byTooltip('Delete person'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Delete Marcus?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(controller.people.length, 1);

      await tester.tap(find.byTooltip('Delete person'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.people, isEmpty);
      expect(controller.occasions, isEmpty);
      expect(find.text('No people added yet'), findsOneWidget);
    });
  });
}
