import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/screens/gift_mind_shell.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('GiftMindShell state retention across tabs', () {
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

    testWidgets('reflects newly added person across Home, People, Upcoming, and Stats tabs', (tester) async {
      await controller.addPerson(
        name: 'Elena',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1996, 12, 6)),
        relationship: 'Friend',
      );

      await tester.pumpWidget(
        MaterialApp(home: GiftMindShell(controller: controller)),
      );
      await tester.pump();

      expect(find.text("Elena's Birthday"), findsWidgets);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('People'),
        ),
      );
      await tester.pump();
      expect(find.text('Elena'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Upcoming'),
        ),
      );
      await tester.pump();
      expect(find.text("Elena's Birthday"), findsWidgets);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Stats'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('1'), findsWidgets);
    });
  });
}
