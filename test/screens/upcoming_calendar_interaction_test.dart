import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/screens/upcoming_screen.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('UpcomingScreen calendar interaction', () {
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

    testWidgets('selecting a date filters calendar agenda and tapping Show month clears it', (tester) async {
      await controller.addPerson(
        name: 'Aria',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1996, 12, 15)),
        relationship: 'Friend',
      );
      await controller.addPerson(
        name: 'Liam',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1995, 12, 22)),
        relationship: 'Friend',
      );

      await tester.pumpWidget(
        MaterialApp(home: UpcomingScreen(controller: controller)),
      );
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('toggle_calendar_button')));
      await tester.pumpAndSettle();

      expect(find.text("Aria's Birthday"), findsOneWidget);
      expect(find.text("Liam's Birthday"), findsOneWidget);

      await tester.tap(find.text('15'));
      await tester.pump();
      expect(find.text("Aria's Birthday"), findsOneWidget);
      expect(find.text("Liam's Birthday"), findsNothing);

      await tester.scrollUntilVisible(
        find.text('Show month'),
        150,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pump();
      await tester.tap(find.text('Show month'));
      await tester.pump();
      expect(find.text("Liam's Birthday"), findsOneWidget);
    });
  });
}
