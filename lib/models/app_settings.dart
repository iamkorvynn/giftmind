import '../utils/app_constants.dart';

/// Persisted local preferences for reminders and currency formatting.
class AppSettings {
  const AppSettings({
    this.remindersEnabled = AppConstants.defaultRemindersEnabled,
    this.reminderLeadDays = AppConstants.defaultReminderLeadDays,
    this.currencySymbol = AppConstants.defaultCurrencySymbol,
  });

  final bool remindersEnabled;
  final int reminderLeadDays;
  final String currencySymbol;

  AppSettings copyWith({
    bool? remindersEnabled,
    int? reminderLeadDays,
    String? currencySymbol,
  }) {
    return AppSettings(
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderLeadDays: reminderLeadDays ?? this.reminderLeadDays,
      currencySymbol: currencySymbol ?? this.currencySymbol,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AppSettings &&
            other.remindersEnabled == remindersEnabled &&
            other.reminderLeadDays == reminderLeadDays &&
            other.currencySymbol == currencySymbol;
  }

  @override
  int get hashCode =>
      Object.hash(remindersEnabled, reminderLeadDays, currencySymbol);
}
