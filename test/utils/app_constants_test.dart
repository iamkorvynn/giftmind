import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/utils/app_constants.dart';

void main() {
  group('AppConstants', () {
    test('provides valid default reminder and database settings', () {
      expect(AppConstants.appName, 'GiftMind');
      expect(AppConstants.databaseVersion, greaterThanOrEqualTo(1));
      expect(AppConstants.defaultRemindersEnabled, isTrue);
      expect(AppConstants.defaultReminderLeadDays, 3);
      expect(AppConstants.defaultReminderHour, inInclusiveRange(0, 23));
      expect(AppConstants.defaultCurrencySymbol, r'$');
    });

    test('leadTimeOptionsDays includes standard reminder intervals', () {
      expect(AppConstants.leadTimeOptionsDays, containsAll([0, 1, 3, 7, 14]));
    });

    test('leadTimeLabel formats every supported lead time cleanly', () {
      expect(AppConstants.leadTimeLabel(0), 'On the day');
      expect(AppConstants.leadTimeLabel(1), '1 day before');
      expect(AppConstants.leadTimeLabel(3), '3 days before');
      expect(AppConstants.leadTimeLabel(7), '1 week before');
      expect(AppConstants.leadTimeLabel(14), '2 weeks before');
      expect(AppConstants.leadTimeLabel(5), '5 days before');
    });

    test('supportedCurrencies includes default currency', () {
      expect(
        AppConstants.supportedCurrencies,
        contains(AppConstants.defaultCurrencySymbol),
      );
    });
  });
}
