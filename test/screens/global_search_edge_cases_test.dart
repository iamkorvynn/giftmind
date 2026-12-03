import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/screens/global_search_screen.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('GlobalSearchScreen edge cases', () {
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

    testWidgets('shows empty state when query matches nothing and searches relationship', (tester) async {
      final p = await controller.addPerson(
        name: 'Elena',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1995, 5, 1)),
        relationship: 'Mentor',
      );
      await controller.addGiftIdea(
        personId: p.id!,
        title: 'Notebook',
        storeOrLink: 'PaperCo',
        status: GiftStatus.given,
      );

      await tester.pumpWidget(
        MaterialApp(home: GlobalSearchScreen(controller: controller)),
      );
      await tester.pump();

      await tester.enterText(
        find.byKey(const ValueKey('global_search_field')),
        'mentor',
      );
      await tester.pump();
      expect(find.text('Elena'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('global_search_field')),
        'zzzzzz',
      );
      await tester.pump();
      expect(find.text('No results found'), findsOneWidget);
    });
  });
}
