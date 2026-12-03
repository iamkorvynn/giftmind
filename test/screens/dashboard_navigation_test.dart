import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/screens/dashboard_screen.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('DashboardScreen navigation and windows', () {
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

    testWidgets('shows both 7-day and 30-day sections and triggers tab navigation', (tester) async {
      int? navigatedIndex;
      await controller.addPerson(
        name: 'Liam',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1996, 12, 6)),
        relationship: 'Friend',
      );
      await controller.addPerson(
        name: 'Nora',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1994, 12, 20)),
        relationship: 'Family',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: DashboardScreen(
            controller: controller,
            onNavigateTab: (index) => navigatedIndex = index,
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Next 7 Days'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Later in Next 30 Days'), 200);
      expect(find.text('Later in Next 30 Days'), findsOneWidget);
      expect(find.text("Nora's Birthday"), findsOneWidget);

      await tester.tap(find.text('See all'));
      await tester.pump();
      expect(navigatedIndex, 2);
    });
  });
}
