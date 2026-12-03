import 'package:sqflite/sqflite.dart';

import '../models/app_settings.dart';
import '../utils/app_constants.dart';
import 'database_helper.dart';

/// Data access object for persisted key/value [AppSettings] in SQLite.
class SettingsDao {
  SettingsDao(this._dbHelper);

  static const _keyRemindersEnabled = 'reminders_enabled';
  static const _keyReminderLeadDays = 'reminder_lead_days';
  static const _keyCurrencySymbol = 'currency_symbol';

  final DatabaseHelper _dbHelper;

  Future<AppSettings> load() async {
    final db = await _dbHelper.database;
    final rows = await db.query('settings');
    final map = <String, String>{
      for (final row in rows)
        row['key'] as String: row['value'] as String,
    };

    final enabledRaw = map[_keyRemindersEnabled];
    final leadRaw = map[_keyReminderLeadDays];
    final currencyRaw = map[_keyCurrencySymbol];

    final enabled = enabledRaw == null
        ? AppConstants.defaultRemindersEnabled
        : enabledRaw == 'true';
    final leadDays = int.tryParse(leadRaw ?? '') ??
        AppConstants.defaultReminderLeadDays;
    final currency = (currencyRaw != null &&
            AppConstants.supportedCurrencies.contains(currencyRaw))
        ? currencyRaw
        : AppConstants.defaultCurrencySymbol;

    return AppSettings(
      remindersEnabled: enabled,
      reminderLeadDays: leadDays < 0 ? 0 : leadDays,
      currencySymbol: currency,
    );
  }

  Future<void> save(AppSettings settings) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await _put(txn, _keyRemindersEnabled, settings.remindersEnabled.toString());
      await _put(txn, _keyReminderLeadDays, settings.reminderLeadDays.toString());
      await _put(txn, _keyCurrencySymbol, settings.currencySymbol);
    });
  }

  Future<void> _put(Transaction txn, String key, String value) async {
    await txn.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
