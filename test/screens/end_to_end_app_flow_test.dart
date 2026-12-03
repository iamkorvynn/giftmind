import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/app.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('End-to-end GiftMindApp user journey', () {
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

    testWidgets('adds person from People tab, views in People, and clears in Settings', (tester) async {
      await tester.pumpWidget(GiftMindApp(controller: controller));
      await tester.pump();

      // Switch to People tab
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('People'),
        ),
      );
      await tester.pump();
      expect(find.text('No people added yet'), findsOneWidget);

      // Tap Add Person FAB
      await tester.tap(find.byKey(const ValueKey('add_person_fab')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.enterText(
        find.byKey(const ValueKey('person_name_field')),
        'Maya Lin',
      );
      await tester.enterText(
        find.byKey(const ValueKey('person_budget_field')),
        '100',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('person_save_button')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('person_save_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();

      expect(controller.people.length, 1);
      expect(find.text('Maya Lin'), findsOneWidget);

      // Navigate to Settings and clear all data
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Settings'),
        ),
      );
      await tester.pump();

      await tester.ensureVisible(find.byKey(const ValueKey('clear_all_data_button')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('clear_all_data_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Clear Everything'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.people, isEmpty);
      expect(controller.occasions, isEmpty);
    });
  });
}
