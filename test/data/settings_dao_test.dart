import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/data/settings_dao.dart';
import 'package:giftmind/models/app_settings.dart';
import 'package:giftmind/utils/app_constants.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('SettingsDao', () {
    late DatabaseHelper dbHelper;
    late SettingsDao dao;

    setUp(() {
      dbHelper = DatabaseHelper.inMemory(databaseFactoryFfi);
      dao = SettingsDao(dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('loads default settings when table is empty', () async {
      final loaded = await dao.load();
      expect(loaded.remindersEnabled, AppConstants.defaultRemindersEnabled);
      expect(loaded.reminderLeadDays, AppConstants.defaultReminderLeadDays);
      expect(loaded.currencySymbol, AppConstants.defaultCurrencySymbol);
    });

    test('saves and reloads updated settings', () async {
      const custom = AppSettings(
        remindersEnabled: false,
        reminderLeadDays: 14,
        currencySymbol: '£',
      );
      await dao.save(custom);
      final reloaded = await dao.load();
      expect(reloaded, equals(custom));
    });
  });
}
