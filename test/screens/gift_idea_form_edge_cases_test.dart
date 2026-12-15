import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/screens/gift_idea_form_screen.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('GiftIdeaFormScreen edge cases', () {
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
        name: 'Tessa',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1995, 8, 20)),
        relationship: 'Friend',
      );
      personId = p.id!;
    });

    tearDown(() async {
      await dbHelper.close();
    });

    testWidgets('reverting Given gift back to Idea clears givenAtMillis', (tester) async {
      final gift = await controller.addGiftIdea(
        personId: personId,
        title: 'Tea Set',
        estimatedPrice: 35,
        status: GiftStatus.given,
        givenAtMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 12, 1)),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: GiftIdeaFormScreen(
            controller: controller,
            personId: personId,
            existingGift: gift,
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const ValueKey('gift_given_date_picker')), findsOneWidget);
      await tester.ensureVisible(find.text('Idea'));
      await tester.pump();
      await tester.tap(find.text('Idea'));
      await tester.pump();

      expect(find.byKey(const ValueKey('gift_given_date_picker')), findsNothing);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('gift_save_button')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('gift_save_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.gifts.first.status, GiftStatus.idea);
      expect(controller.gifts.first.givenAtMillis, isNull);
    });

    testWidgets('links gift to initialOccasionId when provided', (tester) async {
      final birthdayOcc = controller.occasionsForPerson(personId).first;
      await tester.pumpWidget(
        MaterialApp(
          home: GiftIdeaFormScreen(
            controller: controller,
            personId: personId,
            initialOccasionId: birthdayOcc.id,
          ),
        ),
      );
      await tester.pump();

      await tester.enterText(
        find.byKey(const ValueKey('gift_title_field')),
        'Birthday Cake',
      );
      await tester.enterText(
        find.byKey(const ValueKey('gift_price_field')),
        '40',
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('gift_save_button')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('gift_save_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.gifts.first.occasionId, birthdayOcc.id);
    });
  });
}
