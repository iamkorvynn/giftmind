import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/screens/person_detail_screen.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('PersonDetailScreen navigation and deletions', () {
    late DatabaseHelper dbHelper;
    late AppController controller;
    late int personId;

    setUp(() async {
      dbHelper = DatabaseHelper.inMemory(databaseFactoryFfiNoIsolate);
      controller = AppController(
        repository: GiftMindRepository.create(dbHelper: dbHelper),
        clock: () => DateTime(2026, 12, 3),
      );
      await controller.initialize();
      final p = await controller.addPerson(
        name: 'Kai',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1995, 12, 10)),
        relationship: 'Friend',
      );
      personId = p.id!;
    });

    tearDown(() async {
      await dbHelper.close();
    });

    testWidgets('deletes gift idea from detail after confirmation', (tester) async {
      await controller.addGiftIdea(
        personId: personId,
        title: 'Water Bottle',
        estimatedPrice: 25,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: PersonDetailScreen(
            controller: controller,
            personId: personId,
          ),
        ),
      );
      await tester.pump();

      await tester.scrollUntilVisible(
        find.byTooltip('Delete gift idea'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.tap(find.byTooltip('Delete gift idea'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Delete gift idea?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.gifts, isEmpty);
    });

    testWidgets('deletes person from AppBar and pops detail screen', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PersonDetailScreen(
                        controller: controller,
                        personId: personId,
                      ),
                    ),
                  );
                },
                child: const Text('Open Detail'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Detail'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.byTooltip('Delete person'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(controller.people, isEmpty);
      expect(find.text('Open Detail'), findsOneWidget);
    });
  });
}
