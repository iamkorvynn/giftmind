import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/screens/people_list_screen.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('PeopleListScreen', () {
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

    testWidgets('shows empty state when no people exist', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: PeopleListScreen(controller: controller)),
      );
      await tester.pump();

      expect(find.text('No people added yet'), findsOneWidget);
      expect(find.text('Add First Person'), findsOneWidget);
    });

    testWidgets('searches by name and filters by relationship chip', (tester) async {
      await controller.addPerson(
        name: 'Alice Vance',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1995, 12, 10)),
        relationship: 'Friend',
      );
      await controller.addPerson(
        name: 'Marcus Cole',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1990, 5, 2)),
        relationship: 'Mentor',
      );

      await tester.pumpWidget(
        MaterialApp(home: PeopleListScreen(controller: controller)),
      );
      await tester.pump();

      expect(find.text('Alice Vance'), findsOneWidget);
      expect(find.text('Marcus Cole'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('people_search_field')),
        'alice',
      );
      await tester.pump();
      expect(find.text('Alice Vance'), findsOneWidget);
      expect(find.text('Marcus Cole'), findsNothing);

      await tester.enterText(
        find.byKey(const ValueKey('people_search_field')),
        '',
      );
      await tester.pump();

      final mentorChip = find.widgetWithText(FilterChip, 'Mentor');
      await tester.ensureVisible(mentorChip);
      await tester.pump();
      await tester.tap(mentorChip);
      await tester.pump();
      expect(find.text('Marcus Cole'), findsOneWidget);
      expect(find.text('Alice Vance'), findsNothing);
    });
  });
}
