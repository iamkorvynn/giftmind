import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/app.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/screens/dashboard_screen.dart';
import 'package:giftmind/screens/people_list_screen.dart';
import 'package:giftmind/screens/stats_screen.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:giftmind/widgets/app_motion.dart';
import 'package:giftmind/widgets/gift_idea_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('GiftMind v1.1.0 Stitch UI & animations', () {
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

    testWidgets('DashboardScreen displays Ideas to buy with interactive 3-step tracker', (tester) async {
      final p = await controller.addPerson(
        name: 'Aarav',
        birthdayMillis:
            DateTimeUtils.utcMillisFromLocalDate(DateTime(2005, 12, 9)),
        relationship: 'Friend',
      );
      await controller.addGiftIdea(
        personId: p.id!,
        title: 'Mechanical Keyboard',
        estimatedPrice: 99,
        status: GiftStatus.idea,
      );

      await tester.pumpWidget(
        MaterialApp(home: DashboardScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ideas to buy'), findsOneWidget);
      expect(find.text('Mechanical Keyboard'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(GiftIdeaCard),
          matching: find.text('Bought'),
        ),
      );
      await tester.pumpAndSettle();
      expect(controller.gifts.first.status, GiftStatus.bought);
    });

    testWidgets('PeopleListScreen toggles Sort: Upcoming and Sort: Name (A–Z)', (tester) async {
      await controller.addPerson(
        name: 'Zara',
        birthdayMillis:
            DateTimeUtils.utcMillisFromLocalDate(DateTime(1996, 12, 5)),
        relationship: 'Friend',
      );
      await controller.addPerson(
        name: 'Aaron',
        birthdayMillis:
            DateTimeUtils.utcMillisFromLocalDate(DateTime(1996, 12, 20)),
        relationship: 'Family',
      );

      await tester.pumpWidget(
        MaterialApp(home: PeopleListScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sort: Upcoming'), findsOneWidget);
      expect(find.text('2 people'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('people_sort_chip')));
      await tester.pumpAndSettle();
      expect(find.text('Sort: Name (A–Z)'), findsOneWidget);
    });

    testWidgets('StatsScreen renders Ideas by status donut, Spend by person, and Forecast', (tester) async {
      final p = await controller.addPerson(
        name: 'Maya',
        birthdayMillis:
            DateTimeUtils.utcMillisFromLocalDate(DateTime(1997, 12, 10)),
        relationship: 'Sister',
      );
      await controller.addGiftIdea(
        personId: p.id!,
        title: 'Tea Set',
        estimatedPrice: 50,
        status: GiftStatus.bought,
      );

      await tester.pumpWidget(
        MaterialApp(home: StatsScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ideas by status'), findsOneWidget);
      expect(find.byType(AnimatedDonutChart), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Spend by person'), 200);
      expect(find.text('Spend by person'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Upcoming spend forecast'),
        200,
      );
      expect(find.text('Upcoming spend forecast'), findsOneWidget);
    });

    testWidgets('GiftMindShell settles cleanly with animations enabled and disabled', (tester) async {
      await tester.pumpWidget(GiftMindApp(controller: controller));
      await tester.pumpAndSettle();
      expect(find.text('GiftMind'), findsOneWidget);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: GiftMindApp(controller: controller),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('GiftMind'), findsOneWidget);
    });
  });
}
