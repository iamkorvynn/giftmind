/// Application-wide constants and reminder/currency presets.
class AppConstants {
  AppConstants._();

  static const String appName = 'GiftMind';
  static const String databaseName = 'giftmind.db';
  static const int databaseVersion = 1;

  /// Default reminder settings.
  static const bool defaultRemindersEnabled = true;
  static const int defaultReminderLeadDays = 3;
  static const int defaultReminderHour = 9;
  static const int defaultReminderMinute = 0;
  static const String defaultCurrencySymbol = r'$';

  /// Supported lead-time options (in days before occasion).
  static const List<int> leadTimeOptionsDays = [0, 1, 3, 7, 14];

  /// Supported currency symbols for local display formatting.
  static const List<String> supportedCurrencies = [
    r'$',
    '€',
    '£',
    '₹',
    '¥',
  ];

  /// Upcoming window sizes in days.
  static const int shortUpcomingWindowDays = 7;
  static const int mediumUpcomingWindowDays = 30;

  /// Notification channel constants.
  static const String notificationChannelId = 'giftmind_occasion_reminders';
  static const String notificationChannelName = 'Occasion Reminders';
  static const String notificationChannelDescription =
      'Reminders for upcoming birthdays and special occasions';

  /// Human-readable label for a reminder lead time in days.
  static String leadTimeLabel(int days) {
    return switch (days) {
      0 => 'On the day',
      1 => '1 day before',
      7 => '1 week before',
      14 => '2 weeks before',
      _ => '$days days before',
    };
  }
}
