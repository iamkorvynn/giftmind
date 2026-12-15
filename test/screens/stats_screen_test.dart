import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/models/gift_status.dart';
import 'package:giftmind/screens/stats_screen.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:giftmind/utils/date_time_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('StatsScreen', () {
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

    testWidgets('shows zeroed stats and empty monthly breakdown initially', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: StatsScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      expect(find.text('0'), findsWidgets);
      await tester.scrollUntilVisible(find.text('No gifts given yet'), 200);
      expect(find.text('No gifts given yet'), findsOneWidget);
    });

    testWidgets('shows monthly breakdown and excludes zero-price gifts from average', (tester) async {
      final p = await controller.addPerson(
        name: 'Owen',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1992, 12, 12)),
        relationship: 'Colleague',
      );
      await controller.addGiftIdea(
        personId: p.id!,
        title: 'Fountain Pen',
        estimatedPrice: 60,
        status: GiftStatus.given,
        givenAtMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 12, 3)),
      );
      await controller.addGiftIdea(
        personId: p.id!,
        title: 'Free Card',
        estimatedPrice: 0,
        status: GiftStatus.given,
        givenAtMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 12, 3)),
      );

      await tester.pumpWidget(
        MaterialApp(home: StatsScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      expect(find.text('2'), findsWidgets);
      expect(find.text(r'$60.00'), findsWidgets);
      await tester.scrollUntilVisible(find.text('Dec 2026'), 200);
      expect(find.text('Dec 2026'), findsOneWidget);
      expect(find.text('2 gifts given'), findsOneWidget);
    });
  });
}
