import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/screens/gift_mind_shell.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('GiftMindShell', () {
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

    testWidgets('switches across all five NavigationBar destinations', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: GiftMindShell(controller: controller)),
      );
      await tester.pump();

      expect(find.text('Your gift planner is empty'), findsOneWidget);

      await tester.tap(find.text('People'));
      await tester.pump();
      expect(find.text('No people added yet'), findsOneWidget);

      await tester.tap(find.text('Upcoming'));
      await tester.pump();
      expect(find.text('No upcoming occasions'), findsOneWidget);

      await tester.tap(find.text('Stats'));
      await tester.pump();
      expect(find.text('Total Gifts Given'), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pump();
      expect(find.text('Occasion Reminders'), findsOneWidget);
    });
  });
}
