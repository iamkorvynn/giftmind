import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('DatabaseHelper', () {
    test('creates all required tables empty on startup', () async {
      final helper = DatabaseHelper.inMemory(databaseFactoryFfi);
      final db = await helper.database;

      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'",
      );
      final tableNames = tables.map((r) => r['name'] as String).toSet();
      expect(tableNames, containsAll(['people', 'occasions', 'gift_ideas', 'settings']));

      expect(await db.query('people'), isEmpty);
      expect(await db.query('occasions'), isEmpty);
      expect(await db.query('gift_ideas'), isEmpty);
      expect(await db.query('settings'), isEmpty);

      await helper.close();
    });

    test('enables foreign_keys PRAGMA and cascades person deletion', () async {
      final helper = DatabaseHelper.inMemory(databaseFactoryFfi);
      final db = await helper.database;

      final fk = await db.rawQuery('PRAGMA foreign_keys');
      expect(fk.first.values.first, 1);

      final personId = await db.insert('people', {
        'name': 'Test Person',
        'birthday_millis': 1000,
        'relationship': 'Friend',
        'notes': '',
        'planned_budget': 50.0,
        'created_at_millis': 1000,
      });

      await db.insert('occasions', {
        'person_id': personId,
        'title': 'Birthday',
        'type': 'birthday',
        'date_millis': 1000,
        'planned_budget': 0.0,
        'is_auto_birthday': 1,
        'notes': '',
        'created_at_millis': 1000,
      });

      await db.insert('gift_ideas', {
        'person_id': personId,
        'title': 'Mug',
        'estimated_price': 15.0,
        'status': 'idea',
        'created_at_millis': 1000,
      });

      await db.delete('people', where: 'id = ?', whereArgs: [personId]);

      expect(await db.query('occasions'), isEmpty);
      expect(await db.query('gift_ideas'), isEmpty);

      await helper.close();
    });

    test('clearAllUserData removes people, occasions, and gifts while keeping settings', () async {
      final helper = DatabaseHelper.inMemory(databaseFactoryFfi);
      final db = await helper.database;

      await db.insert('settings', {'key': 'currency_symbol', 'value': '€'});
      final pid = await db.insert('people', {
        'name': 'A',
        'birthday_millis': 1000,
        'relationship': 'Family',
        'created_at_millis': 1000,
      });
      await db.insert('gift_ideas', {
        'person_id': pid,
        'title': 'Gift',
        'created_at_millis': 1000,
      });

      await helper.clearAllUserData();

      expect(await db.query('people'), isEmpty);
      expect(await db.query('gift_ideas'), isEmpty);
      expect(await db.query('occasions'), isEmpty);
      expect(await db.query('settings'), isNotEmpty);

      await helper.close();
    });
  });
}
