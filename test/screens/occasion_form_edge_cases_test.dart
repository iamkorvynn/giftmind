import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/screens/occasion_form_screen.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('OccasionFormScreen edge cases', () {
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

    testWidgets('links new occasion to initialPersonId and rejects negative budget', (tester) async {
      final p = await controller.addPerson(
        name: 'Kira',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1996, 3, 15)),
        relationship: 'Partner',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: OccasionFormScreen(
            controller: controller,
            initialPersonId: p.id,
          ),
        ),
      );
      await tester.pump();

      await tester.enterText(
        find.byKey(const ValueKey('occasion_title_field')),
        'Anniversary',
      );
      await tester.enterText(
        find.byKey(const ValueKey('occasion_budget_field')),
        '-10',
      );
      await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -300));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('occasion_save_button')));
      await tester.pump();

      expect(find.text('Planned budget must be 0 or greater'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('occasion_budget_field')),
        '200',
      );
      await tester.tap(find.byKey(const ValueKey('occasion_save_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final customOcc = controller.occasions.where((o) => !o.isAutoBirthday).first;
      expect(customOcc.personId, p.id);
      expect(customOcc.type, OccasionType.anniversary);
      expect(customOcc.plannedBudget, 200);
    });
  });
}
