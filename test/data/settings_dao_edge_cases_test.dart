import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/data/settings_dao.dart';
import 'package:giftmind/models/app_settings.dart';
import 'package:giftmind/utils/app_constants.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('SettingsDao edge cases', () {
    late DatabaseHelper dbHelper;
    late SettingsDao dao;

    setUp(() {
      dbHelper = DatabaseHelper.inMemory(databaseFactoryFfi);
      dao = SettingsDao(dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('falls back safely on corrupted or unsupported database values', () async {
      final db = await dbHelper.database;
      await db.insert('settings', {'key': 'reminders_enabled', 'value': 'invalid'});
      await db.insert('settings', {'key': 'reminder_lead_days', 'value': '-5'});
      await db.insert('settings', {'key': 'currency_symbol', 'value': 'XYZ'});

      final loaded = await dao.load();
      expect(loaded.remindersEnabled, isFalse);
      expect(loaded.reminderLeadDays, 0);
      expect(loaded.currencySymbol, AppConstants.defaultCurrencySymbol);
    });

    test('overwrites existing settings cleanly on repeated save calls', () async {
      await dao.save(const AppSettings(
        remindersEnabled: true,
        reminderLeadDays: 1,
        currencySymbol: '€',
      ));
      await dao.save(const AppSettings(
        remindersEnabled: false,
        reminderLeadDays: 14,
        currencySymbol: '₹',
      ));

      final loaded = await dao.load();
      expect(loaded.remindersEnabled, isFalse);
      expect(loaded.reminderLeadDays, 14);
      expect(loaded.currencySymbol, '₹');
    });
  });
}
