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

  group('StatsScreen live recomputation', () {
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

    testWidgets('recomputes StatsScreen back to zero when person is deleted', (tester) async {
      final p = await controller.addPerson(
        name: 'Bea',
        birthdayMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(1993, 12, 10)),
        relationship: 'Friend',
      );
      await controller.addGiftIdea(
        personId: p.id!,
        title: 'Scarf',
        estimatedPrice: 55,
        status: GiftStatus.given,
        givenAtMillis: DateTimeUtils.utcMillisFromLocalDate(DateTime(2026, 12, 3)),
      );

      await tester.pumpWidget(
        MaterialApp(home: StatsScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      expect(find.text(r'$55.00'), findsWidgets);

      await controller.deletePerson(p.id!);
      await tester.pumpAndSettle();

      expect(find.text(r'$55.00'), findsNothing);
      await tester.scrollUntilVisible(find.text('No gifts given yet'), 200);
      expect(find.text('No gifts given yet'), findsOneWidget);
    });
  });
}
