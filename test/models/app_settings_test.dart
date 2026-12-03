import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/app_settings.dart';
import 'package:giftmind/utils/app_constants.dart';

void main() {
  group('AppSettings', () {
    test('defaults match AppConstants', () {
      const settings = AppSettings();
      expect(settings.remindersEnabled, AppConstants.defaultRemindersEnabled);
      expect(settings.reminderLeadDays, AppConstants.defaultReminderLeadDays);
      expect(settings.currencySymbol, AppConstants.defaultCurrencySymbol);
    });

    test('copyWith updates individual fields and preserves equality', () {
      const settings = AppSettings();
      final updated = settings.copyWith(
        remindersEnabled: false,
        reminderLeadDays: 7,
      );
      expect(updated.remindersEnabled, isFalse);
      expect(updated.reminderLeadDays, 7);
      expect(updated.currencySymbol, r'$');
      expect(updated, isNot(equals(settings)));
    });
  });
}
