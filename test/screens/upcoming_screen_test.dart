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

  group('UpcomingScreen', () {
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

    testWidgets('shows Next 7 Days and Next 30 Days sections and filters by type', (tester) async {
      await controller.addPerson(
        name: 'Liam',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1996, 12, 6)),
        relationship: 'Friend',
      );
      await controller.addOccasion(
        title: 'Work Anniversary',
        type: OccasionType.anniversary,
        dateMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2021, 12, 20)),
      );

      await tester.pumpWidget(
        MaterialApp(home: UpcomingScreen(controller: controller)),
      );
      await tester.pump();

      expect(find.text('Next 7 Days'), findsOneWidget);
      expect(find.text('Next 30 Days'), findsOneWidget);
      expect(find.text("Liam's Birthday"), findsOneWidget);
      expect(find.text('Work Anniversary'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilterChip, 'Anniversary'));
      await tester.pump();
      expect(find.text('Work Anniversary'), findsOneWidget);
      expect(find.text("Liam's Birthday"), findsNothing);
    });

    testWidgets('toggles calendar view on and off', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: UpcomingScreen(controller: controller)),
      );
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('toggle_calendar_button')));
      await tester.pump();

      expect(find.text('No occasions on this date'), findsOneWidget);
    });
  });
}
