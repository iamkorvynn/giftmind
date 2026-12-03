import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';
import '../theme/app_colors.dart';
import '../utils/app_constants.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/section_header.dart';

/// App preferences: reminder toggle, lead-time picker, currency, and clear data.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  Future<void> _toggleReminders(bool enabled) async {
    if (enabled) {
      await controller.requestNotificationPermissions();
    }
    await controller.updateSettings(
      controller.settings.copyWith(remindersEnabled: enabled),
    );
  }

  Future<void> _changeLeadDays(int? days) async {
    if (days == null) return;
    await controller.updateSettings(
      controller.settings.copyWith(reminderLeadDays: days),
    );
  }

  Future<void> _changeCurrency(String? symbol) async {
    if (symbol == null) return;
    await controller.updateSettings(
      controller.settings.copyWith(currencySymbol: symbol),
    );
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showConfirmDeleteDialog(
      context,
      title: 'Clear all data?',
      message:
          'This permanently deletes all people, gift ideas, occasions, and scheduled reminders. This cannot be undone.',
      confirmLabel: 'Clear Everything',
    );
    if (!confirmed || !context.mounted) return;
    await controller.clearAllData();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All local data cleared.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final settings = controller.settings;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Settings'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SectionHeader(title: 'Reminders'),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      key: const ValueKey('reminders_enabled_switch'),
                      title: const Text(
                        'Occasion Reminders',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Local notifications at 9:00 AM before birthdays & occasions',
                      ),
                      value: settings.remindersEnabled,
                      onChanged: _toggleReminders,
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: DropdownButtonFormField<int>(
                        key: const ValueKey('lead_time_dropdown'),
                        initialValue: AppConstants.leadTimeOptionsDays
                                .contains(settings.reminderLeadDays)
                            ? settings.reminderLeadDays
                            : AppConstants.defaultReminderLeadDays,
                        decoration: const InputDecoration(
                          labelText: 'Reminder lead time',
                          prefixIcon: Icon(Icons.notifications_active_outlined),
                        ),
                        items: [
                          for (final days in AppConstants.leadTimeOptionsDays)
                            DropdownMenuItem<int>(
                              value: days,
                              child: Text(AppConstants.leadTimeLabel(days)),
                            ),
                        ],
                        onChanged: settings.remindersEnabled
                            ? _changeLeadDays
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Preferences'),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: DropdownButtonFormField<String>(
                    key: const ValueKey('currency_dropdown'),
                    initialValue: AppConstants.supportedCurrencies
                            .contains(settings.currencySymbol)
                        ? settings.currencySymbol
                        : AppConstants.defaultCurrencySymbol,
                    decoration: const InputDecoration(
                      labelText: 'Currency symbol',
                      prefixIcon: Icon(Icons.currency_exchange_outlined),
                    ),
                    items: [
                      for (final symbol in AppConstants.supportedCurrencies)
                        DropdownMenuItem<String>(
                          value: symbol,
                          child: Text(symbol),
                        ),
                    ],
                    onChanged: _changeCurrency,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Data & Storage'),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'All people, gift ideas, occasions, and budgets stay 100% local on your device.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        key: const ValueKey('clear_all_data_button'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.warning,
                          side: const BorderSide(color: AppColors.warning),
                        ),
                        onPressed: () => _confirmClearAll(context),
                        icon: const Icon(Icons.delete_forever_outlined),
                        label: const Text('Clear All Data'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
