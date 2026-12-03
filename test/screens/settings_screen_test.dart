import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/screens/settings_screen.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('SettingsScreen', () {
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

    testWidgets('toggles reminders on and off', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: SettingsScreen(controller: controller)),
      );
      await tester.pump();

      expect(controller.settings.remindersEnabled, isTrue);
      await tester.tap(find.byKey(const ValueKey('reminders_enabled_switch')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.settings.remindersEnabled, isFalse);
    });

    testWidgets('clear all data requires confirmation dialog before deleting', (tester) async {
      await controller.addPerson(
        name: 'Zoe',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1995, 1, 20)),
        relationship: 'Friend',
      );

      await tester.pumpWidget(
        MaterialApp(home: SettingsScreen(controller: controller)),
      );
      await tester.pump();

      await tester.ensureVisible(
        find.byKey(const ValueKey('clear_all_data_button')),
      );
      await tester.tap(find.byKey(const ValueKey('clear_all_data_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Clear all data?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(controller.people.length, 1);

      await tester.tap(find.byKey(const ValueKey('clear_all_data_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Clear Everything'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(controller.people, isEmpty);
    });
  });
}
