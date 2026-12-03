import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/models/relationship_type.dart';
import 'package:giftmind/screens/person_form_screen.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('PersonFormScreen validation matrix', () {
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

    testWidgets('requires custom relationship label when Custom chip is chosen', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: PersonFormScreen(controller: controller)),
      );
      await tester.pump();

      await tester.enterText(
        find.byKey(const ValueKey('person_name_field')),
        'Devon',
      );
      await tester.tap(find.byKey(const ValueKey('custom_relationship_chip')));
      await tester.pump();

      await tester.ensureVisible(find.byKey(const ValueKey('person_save_button')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('person_save_button')));
      await tester.pump();

      expect(find.text('Custom relationship is required'), findsOneWidget);
      expect(controller.people, isEmpty);
    });

    for (final preset in RelationshipPreset.presetLabels) {
      testWidgets('saves person with preset relationship $preset', (tester) async {
        await tester.pumpWidget(
          MaterialApp(home: PersonFormScreen(controller: controller)),
        );
        await tester.pump();

        await tester.enterText(
          find.byKey(const ValueKey('person_name_field')),
          'Person $preset',
        );
        final chip = find.widgetWithText(ChoiceChip, preset);
        await tester.ensureVisible(chip);
        await tester.pump();
        await tester.tap(chip);
        await tester.pump();

        await tester.ensureVisible(find.byKey(const ValueKey('person_save_button')));
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('person_save_button')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(controller.people.length, 1);
        expect(controller.people.first.relationship, preset);
      });
    }
  });
}
