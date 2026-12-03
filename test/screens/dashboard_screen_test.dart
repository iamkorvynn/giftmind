import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/screens/dashboard_screen.dart';
import 'package:giftmind/screens/global_search_screen.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('DashboardScreen & GlobalSearchScreen', () {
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

    testWidgets('DashboardScreen displays Who Is Next when people are added', (tester) async {
      await controller.addPerson(
        name: 'Aria',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1996, 12, 6)),
        relationship: 'Friend',
      );

      await tester.pumpWidget(
        MaterialApp(home: DashboardScreen(controller: controller)),
      );
      await tester.pump();

      expect(find.text('WHO IS NEXT'), findsOneWidget);
      expect(find.text("Aria's Birthday"), findsWidgets);
      expect(find.text('In 3 days'), findsWidgets);
    });

    testWidgets('GlobalSearchScreen searches both people and gift ideas with status filter', (tester) async {
      final p = await controller.addPerson(
        name: 'Kira',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1994, 5, 1)),
        relationship: 'Friend',
      );
      await controller.addGiftIdea(
        personId: p.id!,
        title: 'Matcha Bowl',
        estimatedPrice: 30,
        status: GiftStatus.idea,
      );
      await controller.addGiftIdea(
        personId: p.id!,
        title: 'Espresso Cup',
        estimatedPrice: 25,
        status: GiftStatus.bought,
      );

      await tester.pumpWidget(
        MaterialApp(home: GlobalSearchScreen(controller: controller)),
      );
      await tester.pump();

      await tester.enterText(
        find.byKey(const ValueKey('global_search_field')),
        'matcha',
      );
      await tester.pump();
      expect(find.text('Matcha Bowl'), findsOneWidget);
      expect(find.text('Espresso Cup'), findsNothing);

      await tester.enterText(
        find.byKey(const ValueKey('global_search_field')),
        '',
      );
      await tester.pump();
      await tester.tap(find.widgetWithText(FilterChip, 'Bought'));
      await tester.pump();
      expect(find.text('Espresso Cup'), findsOneWidget);
      expect(find.text('Matcha Bowl'), findsNothing);
    });
  });
}
