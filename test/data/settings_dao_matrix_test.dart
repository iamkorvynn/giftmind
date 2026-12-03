import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/data/database_helper.dart';
import 'package:giftmind/data/settings_dao.dart';
import 'package:giftmind/models/app_settings.dart';
import 'package:giftmind/utils/app_constants.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('SettingsDao currency and lead-time matrix', () {
    late DatabaseHelper dbHelper;
    late SettingsDao dao;

    setUp(() {
      dbHelper = DatabaseHelper.inMemory(databaseFactoryFfi);
      dao = SettingsDao(dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    for (final symbol in AppConstants.supportedCurrencies) {
      test('persists and reloads currency symbol $symbol', () async {
        await dao.save(AppSettings(currencySymbol: symbol));
        expect((await dao.load()).currencySymbol, symbol);
      });
    }

    for (final days in AppConstants.leadTimeOptionsDays) {
      test('persists and reloads reminderLeadDays=$days', () async {
        await dao.save(AppSettings(reminderLeadDays: days));
        expect((await dao.load()).reminderLeadDays, days);
      });
    }
  });
}
