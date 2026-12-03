import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/screens/person_form_screen.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('PersonFormScreen', () {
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

    testWidgets('validates required name and negative budget even after scrolling', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: PersonFormScreen(controller: controller),
        ),
      );
      await tester.pump();

      await tester.enterText(
        find.byKey(const ValueKey('person_budget_field')),
        '-12',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('person_save_button')));
      await tester.tap(find.byKey(const ValueKey('person_save_button')));
      await tester.pump();

      expect(find.text('Name is required'), findsOneWidget);
      expect(find.text('Planned budget must be 0 or greater'), findsOneWidget);
      expect(controller.people, isEmpty);
    });

    testWidgets('adds person with custom relationship label and budget', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: PersonFormScreen(controller: controller),
        ),
      );
      await tester.pump();

      await tester.enterText(
        find.byKey(const ValueKey('person_name_field')),
        'Elena Rostova',
      );
      await tester.tap(find.byKey(const ValueKey('custom_relationship_chip')));
      await tester.pump();

      await tester.enterText(
        find.byKey(const ValueKey('custom_relationship_field')),
        'Mentor',
      );
      await tester.enterText(
        find.byKey(const ValueKey('person_budget_field')),
        '150',
      );
      await tester.enterText(
        find.byKey(const ValueKey('person_notes_field')),
        'Prefers green tea',
      );

      await tester.ensureVisible(find.byKey(const ValueKey('person_save_button')));
      await tester.tap(find.byKey(const ValueKey('person_save_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.people.length, 1);
      final saved = controller.people.first;
      expect(saved.name, 'Elena Rostova');
      expect(saved.relationship, 'Mentor');
      expect(saved.plannedBudget, 150.0);
      expect(saved.notes, 'Prefers green tea');
      expect(controller.occasions.length, 1);
    });

    testWidgets('edits existing person and updates controller state', (tester) async {
      final person = await controller.addPerson(
        name: 'Sam',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1992, 7, 4)),
        relationship: 'Neighbor',
        plannedBudget: 40,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: PersonFormScreen(
            controller: controller,
            existingPerson: person,
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Edit Person'), findsOneWidget);
      expect(find.text('Neighbor'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('person_name_field')),
        'Samuel',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('person_save_button')));
      await tester.tap(find.byKey(const ValueKey('person_save_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.people.first.name, 'Samuel');
    });
  });
}
