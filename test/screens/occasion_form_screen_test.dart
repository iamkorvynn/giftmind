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

  group('OccasionFormScreen', () {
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

    testWidgets('validates required title and saves standalone occasion', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: OccasionFormScreen(controller: controller),
        ),
      );
      await tester.pump();

      await tester.ensureVisible(find.byKey(const ValueKey('occasion_save_button')));
      await tester.tap(find.byKey(const ValueKey('occasion_save_button')));
      await tester.pump();
      expect(find.text('Occasion title is required'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('occasion_title_field')),
        'Friendsgiving',
      );
      await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 400));
      await tester.pump();
      await tester.tap(find.text('Custom'));
      await tester.pump();
      await tester.enterText(
        find.byKey(const ValueKey('occasion_budget_field')),
        '80',
      );

      await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -300));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('occasion_save_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.occasions.length, 1);
      final saved = controller.occasions.first;
      expect(saved.title, 'Friendsgiving');
      expect(saved.type, OccasionType.custom);
      expect(saved.isStandalone, isTrue);
      expect(saved.plannedBudget, 80.0);
    });

    testWidgets('allows editing auto-birthday budget while keeping date synced', (tester) async {
      await controller.addPerson(
        name: 'Tessa',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1998, 6, 10)),
        relationship: 'Sister',
      );
      final autoBday = controller.occasions.first;

      await tester.pumpWidget(
        MaterialApp(
          home: OccasionFormScreen(
            controller: controller,
            existingOccasion: autoBday,
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Synced with person birthday'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('occasion_budget_field')),
        '120',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('occasion_save_button')));
      await tester.tap(find.byKey(const ValueKey('occasion_save_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.occasions.first.plannedBudget, 120.0);
    });
  });
}
