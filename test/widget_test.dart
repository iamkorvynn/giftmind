import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/app.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/services/gift_mind_repository.dart';
import 'package:giftmind/state/app_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  testWidgets('GiftMindApp starts empty with all five navigation tabs', (tester) async {
    final dbHelper = DatabaseHelper.inMemory(databaseFactoryFfiNoIsolate);
    final repo = GiftMindRepository.create(dbHelper: dbHelper);
    final controller = AppController(
      repository: repo,
      clock: () => DateTime(2026, 12, 3, 10, 0),
    );
    await controller.initialize();

    await tester.pumpWidget(GiftMindApp(controller: controller));
    await tester.pump();

    expect(find.text('GiftMind'), findsOneWidget);
    expect(find.text('Your gift planner is empty'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Home'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('People'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Upcoming'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Stats'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
      findsOneWidget,
    );

    await dbHelper.close();
  });
}
