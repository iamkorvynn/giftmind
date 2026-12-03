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

  group('GiftIdeaFormScreen', () {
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
        name: 'Devon',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1994, 4, 15)),
        relationship: 'Friend',
      );
      personId = p.id!;
    });

    tearDown(() async {
      await dbHelper.close();
    });

    testWidgets('validates required title and non-negative price', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: GiftIdeaFormScreen(
            controller: controller,
            personId: personId,
          ),
        ),
      );
      await tester.pump();

      await tester.enterText(
        find.byKey(const ValueKey('gift_price_field')),
        '-5',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('gift_save_button')));
      await tester.tap(find.byKey(const ValueKey('gift_save_button')));
      await tester.pump();

      expect(find.text('Gift title is required'), findsOneWidget);
      expect(find.text('Price must be 0 or greater'), findsOneWidget);
    });

    testWidgets('saves gift with blank price as 0 and records given date when Given', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: GiftIdeaFormScreen(
            controller: controller,
            personId: personId,
          ),
        ),
      );
      await tester.pump();

      await tester.enterText(
        find.byKey(const ValueKey('gift_title_field')),
        'Handmade Card',
      );
      await tester.tap(find.text('Given'));
      await tester.pump();

      expect(find.byKey(const ValueKey('gift_given_date_picker')), findsOneWidget);

      await tester.ensureVisible(find.byKey(const ValueKey('gift_save_button')));
      await tester.tap(find.byKey(const ValueKey('gift_save_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.gifts.length, 1);
      expect(controller.gifts.first.estimatedPrice, 0.0);
      expect(controller.gifts.first.status, GiftStatus.given);
      expect(controller.gifts.first.givenAtMillis, isNotNull);
    });

    testWidgets('edits existing gift idea', (tester) async {
      final gift = await controller.addGiftIdea(
        personId: personId,
        title: 'Mug',
        estimatedPrice: 15.0,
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

      await tester.enterText(
        find.byKey(const ValueKey('gift_title_field')),
        'Ceramic Travel Mug',
      );
      await tester.enterText(
        find.byKey(const ValueKey('gift_price_field')),
        '24.50',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('gift_save_button')));
      await tester.tap(find.byKey(const ValueKey('gift_save_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.gifts.first.title, 'Ceramic Travel Mug');
      expect(controller.gifts.first.estimatedPrice, 24.50);
    });
  });
}
