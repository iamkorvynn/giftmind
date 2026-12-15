import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/screens/person_detail_screen.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:giftmind/widgets/gift_idea_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('PersonDetailScreen', () {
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
        name: 'Nora Patel',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1996, 12, 10)),
        relationship: 'Sister',
        plannedBudget: 100.0,
        notes: 'Loves ceramics',
      );
      personId = p.id!;
    });

    tearDown(() async {
      await dbHelper.close();
    });

    testWidgets('displays person details, budget, and advances gift status', (tester) async {
      await controller.addGiftIdea(
        personId: personId,
        title: 'Ceramic Mug',
        estimatedPrice: 120.0,
        storeOrLink: 'Etsy',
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

      expect(find.text('Nora Patel'), findsWidgets);
      expect(find.text('Loves ceramics'), findsOneWidget);
      expect(find.text(r'Remaining: $100.00'), findsOneWidget);

      final boughtStep = find.descendant(
        of: find.byType(GiftIdeaCard),
        matching: find.text('Bought'),
      );
      await tester.scrollUntilVisible(
        boughtStep,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(boughtStep);
      await tester.pumpAndSettle();

      expect(controller.gifts.first.status, GiftStatus.bought);
      expect(
        find.descendant(
          of: find.byType(GiftIdeaCard),
          matching: find.text('Given'),
        ),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text(r'Over budget by $20.00'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(r'Over budget by $20.00'), findsOneWidget);
    });

    testWidgets('filters gift ideas by search text and status', (tester) async {
      await controller.addGiftIdea(
        personId: personId,
        title: 'Silk Scarf',
        estimatedPrice: 40.0,
        status: GiftStatus.idea,
      );
      await controller.addGiftIdea(
        personId: personId,
        title: 'Wool Gloves',
        estimatedPrice: 30.0,
        status: GiftStatus.bought,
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

      final searchField = find.byKey(const ValueKey('person_gift_search_field'));
      await tester.scrollUntilVisible(
        searchField,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.enterText(searchField, 'scarf');
      await tester.pump();

      expect(find.text('Silk Scarf'), findsOneWidget);
      expect(find.text('Wool Gloves'), findsNothing);

      await tester.enterText(searchField, '');
      await tester.pump();

      final boughtChip = find.widgetWithText(FilterChip, 'Bought');
      await tester.ensureVisible(boughtChip);
      await tester.pump();
      await tester.tap(boughtChip);
      await tester.pump();
      expect(find.text('Wool Gloves'), findsOneWidget);
      expect(find.text('Silk Scarf'), findsNothing);
    });
  });
}
