import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/screens/settings_screen.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('SettingsScreen dropdown persistence', () {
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

    testWidgets('changes reminder lead time via dropdown and persists', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: SettingsScreen(controller: controller)),
      );
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('lead_time_dropdown')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      await tester.tap(find.text('1 week before').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      expect(controller.settings.reminderLeadDays, 7);
    });

    testWidgets('changes currency symbol via dropdown and persists', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: SettingsScreen(controller: controller)),
      );
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('currency_dropdown')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      await tester.tap(find.text('€').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      expect(controller.settings.currencySymbol, '€');
    });
  });
}
